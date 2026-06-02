# consignment.py
import dash_bootstrap_components as dbc
from dash import dcc, html, dash_table, no_update, callback_context, ALL
from dash.dependencies import Input, Output, State
from dash.exceptions import PreventUpdate
from flask_login import current_user
import time
import pandas as pd
import json

from ui_helper import show_msg, STORE_ID
from database import (
    get_inventory_by_product_detailed, load_products, 
    get_channels, transfer_stock_to_consignment,
    get_consignment_stock_overview, add_channel_consignment, 
    delete_channel, engine 
)
from sqlalchemy import text

# --- FUNCIONES DE BASE DE DATOS INTERNAS ---

def delete_consignment_location_safe(channel_id, user_id):
    try:
        cid, uid = int(channel_id), int(user_id)
        with engine.connect() as conn:
            check_stock = conn.execute(text("""
                SELECT SUM(quantity) FROM consignment_stock 
                WHERE channel_id = :cid AND user_id = :uid
            """), {"cid": cid, "uid": uid}).scalar() or 0
            
            if check_stock > 0:
                return False, f"Error: El punto aún tiene {int(check_stock)} unidades. Realiza una devolución primero."
            
            conn.execute(text("DELETE FROM channels WHERE channel_id = :cid AND user_id = :uid"), 
                         {"cid": cid, "uid": uid})
            conn.commit()
            return True, "Punto de consignación eliminado."
    except Exception as e:
        return False, f"Error DB: {str(e)}"

def transfer_back_to_main(product_id, channel_id, qty, user_id):
    try:
        pid, cid, q, uid = int(product_id), int(channel_id), int(qty), int(user_id)
        with engine.connect() as conn:
            with conn.begin():
                current = conn.execute(text("""
                    SELECT quantity FROM consignment_stock 
                    WHERE product_id = :pid AND channel_id = :cid AND user_id = :uid
                """), {"pid": pid, "cid": cid, "uid": uid}).scalar() or 0
                
                if current < q:
                    return False, "Stock insuficiente en el punto de venta."

                conn.execute(text("UPDATE consignment_stock SET quantity = quantity - :q WHERE product_id = :pid AND channel_id = :cid AND user_id = :uid"), {"q": q, "pid": pid, "cid": cid, "uid": uid})
                conn.execute(text("UPDATE products SET stock = stock + :q WHERE product_id = :pid AND user_id = :uid"), {"q": q, "pid": pid, "uid": uid})
                return True, f"Se devolvieron {q} unidades a la bodega principal."
    except Exception as e:
        return False, str(e)

# --- LAYOUT ---

def get_layout():
    return html.Div(className="p-2 p-md-3", children=[
        
        dcc.Store(id='store-loc-id-edit'),
        dcc.Store(id='store-loc-id-delete'),
        dcc.Store(id='active-consignment-tab', data=None),
        
        # --- MODAL: CONFIRMACIÓN BORRADO ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación", className="bg-danger text-white"),
            dbc.ModalBody("¿Estás seguro de eliminar esta tienda? No debe tener stock para proceder."),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-del-loc", color="secondary"),
                dcc.Loading(
                    dbc.Button("SÍ, ELIMINAR", id="btn-confirm-del-loc", color="danger", className="fw-bold"),
                    type="circle", color="danger"
                )
            ])
        ], id="modal-confirm-delete-loc", is_open=False, centered=True),

        # --- MODAL: GESTIÓN TIENDA (AÑADIR/EDITAR) ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Datos de la Tienda")),
            dbc.ModalBody([
                dbc.Label("Nombre de la Tienda / Aliado:"),
                dbc.Input(id="new-loc-name", type="text", placeholder="Ej: Tienda Orgánica"),
                dbc.Row([
                    dbc.Col([dbc.Label("Comisión Venta %:"), dbc.Input(id="new-loc-pct", type="number", value=0)]),
                    dbc.Col([dbc.Label("Costo Fijo Stand $:"), dbc.Input(id="new-loc-fixed", type="number", value=0)])
                ], className="mt-3"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-loc", color="light"),
                dcc.Loading(
                    dbc.Button("GUARDAR CAMBIOS", id="btn-save-loc", color="primary", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-new-loc", is_open=False, centered=True),

        # --- MODAL: DEVOLUCIÓN A BODEGA ---
        dbc.Modal([
            dbc.ModalHeader("Regresar Mercancía a Bodega Principal", className="bg-warning text-dark"),
            dbc.ModalBody([
                dbc.Label("Punto de Origen:"), 
                dcc.Dropdown(id="ret-channel-dd", placeholder="Selecciona ubicación..."),
                dbc.Label("Producto:", className="mt-3"), 
                dcc.Dropdown(id="ret-prod-dd", placeholder="Primero selecciona una tienda..."),
                dbc.Label("Cantidad a Devolver:", className="mt-3"), 
                dbc.Input(id="ret-qty", type="number", min=1, placeholder="0"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cerrar", id="btn-close-ret", color="light"),
                dcc.Loading(
                    dbc.Button("CONFIRMAR DEVOLUCIÓN", id="btn-confirm-ret", color="warning", className="fw-bold"),
                    type="circle", color="warning"
                )
            ])
        ], id="modal-return-stock", is_open=False, centered=True),

        # --- MODAL: TRANSFERENCIA (ENVÍO) ---
        dbc.Modal([
            dbc.ModalHeader("Enviar Stock a Consignación", className="bg-success text-white"),
            dbc.ModalBody([
                dbc.Label("Producto en Bodega:"), 
                dcc.Dropdown(id="trans-prod-dd", placeholder="¿Qué vas a enviar?"),
                dbc.Label("Destino:"), 
                dcc.Dropdown(id="trans-channel-dd", placeholder="¿A dónde llega?"),
                dbc.Label("Cantidad:"), 
                dbc.Input(id="trans-qty", type="number", min=1, placeholder="0"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cerrar", id="btn-close-trans", color="light"),
                dcc.Loading(
                    dbc.Button("CONFIRMAR ENVÍO", id="btn-confirm-trans", color="success", className="fw-bold"),
                    type="circle", color="success"
                )
            ])
        ], id="modal-transfer", is_open=False, centered=True),

        # --- INTERFAZ PRINCIPAL ---
        dbc.Row([
            dbc.Col(html.H4("Gestión de Consignaciones", className="fw-bold"), width=True),
            dbc.Col([
                dbc.Button("Nueva Tienda", id="btn-add-loc", color="dark", size="sm", className="me-2 fw-bold"),
                dbc.Button("Enviar Stock", id="btn-open-trans", color="primary", size="sm", className="me-2 fw-bold"),
                dbc.Button("Devolución", id="btn-open-return", color="warning", size="sm", className="fw-bold")
            ], width="auto")
        ], className="mb-4 align-items-center"),

        html.Div(id="consignment-tabs-container", className="mb-4"),
        dbc.Card(dbc.CardBody(id="selected-store-inventory"), className="shadow-sm border-0")
    ])

def register_consignment_callbacks(app):

    # 1. RENDERIZAR TABS (TIENDAS)
    @app.callback(
        [Output("consignment-tabs-container", "children"), Output("active-consignment-tab", "data")],
        [Input("store-data-signal", "data"), Input({'type': 'store-tab-btn', 'index': ALL}, 'n_clicks')],
        State("active-consignment-tab", "data")
    )
    def update_tabs(sig, n_clicks_list, current_active):
        uid = int(current_user.id)
        df_chans = get_channels(uid)
        physical = df_chans[df_chans['is_physical'] == True] if not df_chans.empty else pd.DataFrame()
        if physical.empty: return dbc.Alert("No hay tiendas físicas registradas.", color="info", className="text-center"), None

        active_id = current_active
        if active_id is None or int(active_id) not in physical['channel_id'].values:
            active_id = physical.iloc[0]['channel_id']

        ctx = callback_context
        if ctx.triggered and 'store-tab-btn' in ctx.triggered[0]['prop_id']:
            active_id = json.loads(ctx.triggered[0]['prop_id'].split('.')[0])['index']

        tabs = [dbc.Button(row['name'], id={'type': 'store-tab-btn', 'index': int(row['channel_id'])},
                color="primary" if int(row['channel_id']) == int(active_id) else "light", className="me-2 mb-2 shadow-sm") 
                for _, row in physical.iterrows()]
        return html.Div(tabs, className="d-flex flex-wrap"), int(active_id)

    # 2. MOSTRAR INVENTARIO (CON SEGURIDAD)
    @app.callback(
        Output("selected-store-inventory", "children"),
        Input("active-consignment-tab", "data")
    )
    def show_store_details(active_id):
        if active_id is None: return no_update
        uid = int(current_user.id)
        df_chans = get_channels(uid)
        store_filter = df_chans[df_chans['channel_id'] == int(active_id)]
        if store_filter.empty: return html.Div("La tienda seleccionada ya no existe.", className="text-muted italic")
            
        store_row = store_filter.iloc[0]
        stock_map = get_inventory_by_product_detailed(uid)
        target_place = f"📍 {store_row['name']}"
        rows = []
        for p in stock_map:
            match = next((loc for loc in p['breakdown'] if loc['place'] == target_place), None)
            if match and match['qty'] > 0:
                rows.append(html.Tr([html.Td(p['name'], className="fw-bold"), html.Td(f"{match['qty']} u.", className="text-end")]))

        return html.Div([
            dbc.Row([
                dbc.Col(html.H5(f"Stock en {store_row['name']}", className="text-primary m-0"), width=True),
                dbc.Col([
                    # ÍCONOS CORREGIDOS A FONT AWESOME
                    dbc.Button(html.I(className="fas fa-edit"), id={'type': 'edit-loc', 'index': int(active_id)}, color="info", size="sm", outline=True, className="me-2"),
                    dbc.Button(html.I(className="fas fa-trash-alt"), id={'type': 'del-loc', 'index': int(active_id)}, color="danger", size="sm", outline=True),
                ], width="auto")
            ], className="mb-3 align-items-center border-bottom pb-2"),
            html.Table([html.Tbody(rows if rows else [html.Tr(html.Td("Sin existencias en este punto.", className="text-muted italic"))])], className="table table-hover")
        ])

    # 3. FILTRADO DINÁMICO DE PRODUCTOS PARA DEVOLUCIÓN
    @app.callback(
        [Output("ret-prod-dd", "options"), Output("ret-prod-dd", "value")],
        Input("ret-channel-dd", "value"),
        prevent_initial_call=True
    )
    def filter_return_products(channel_id):
        if not channel_id: return [], None
        uid = int(current_user.id)
        df_chans = get_channels(uid)
        target_store = df_chans[df_chans['channel_id'] == int(channel_id)]
        if target_store.empty: return [], None
        
        store_name = target_store.iloc[0]['name']
        target_place = f"📍 {store_name}"
        stock_map = get_inventory_by_product_detailed(uid)
        prods_db = load_products(uid)
        
        filtered = []
        for p in stock_map:
            match = next((loc for loc in p['breakdown'] if loc['place'] == target_place), None)
            if match and match['qty'] > 0:
                prod_match = prods_db[prods_db['name'] == p['name']]
                if not prod_match.empty:
                    pid = prod_match.iloc[0]['product_id']
                    filtered.append({'label': f"{p['name']} (Hay {match['qty']} u.)", 'value': int(pid)})
        return filtered, None

    # 4. CONTROL DE MODALES (CORRECCIÓN APERTURA AUTOMÁTICA)
    @app.callback(
        [Output("modal-new-loc", "is_open"), Output("new-loc-name", "value"), 
         Output("new-loc-pct", "value"), Output("new-loc-fixed", "value"), Output("store-loc-id-edit", "data")],
        [Input("btn-add-loc", "n_clicks"), Input("btn-cancel-loc", "n_clicks"), Input({'type': 'edit-loc', 'index': ALL}, 'n_clicks')],
        prevent_initial_call=True
    )
    def manage_add_edit_modal(n_add, n_can, n_edit):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        
        # Validación de clics reales
        trig_val = ctx.triggered[0]['value']
        if trig_val is None or trig_val == 0: raise PreventUpdate

        trig_id = ctx.triggered_id
        if isinstance(trig_id, dict) and trig_id['type'] == 'edit-loc':
            cid = trig_id['index']
            chans = get_channels(current_user.id)
            row = chans[chans['channel_id'] == int(cid)].iloc[0]
            return True, row['name'], row['commission_percent'], row['commission_fixed'], int(cid)
        
        if trig_id == "btn-add-loc": return True, "", 0, 0, None
        return False, "", 0, 0, None

    @app.callback(
        [Output("modal-confirm-delete-loc", "is_open"), Output("store-loc-id-delete", "data")],
        [Input({'type': 'del-loc', 'index': ALL}, 'n_clicks'), Input("btn-cancel-del-loc", "n_clicks")],
        prevent_initial_call=True
    )
    def manage_delete_modal(n_del, n_can):
        ctx = callback_context
        if not ctx.triggered or ctx.triggered[0]['value'] in [None, 0]: raise PreventUpdate
        
        trig_id = ctx.triggered_id
        if isinstance(trig_id, dict) and trig_id['type'] == 'del-loc':
            return True, int(trig_id['index'])
        return False, None

    @app.callback(
        [Output("modal-transfer", "is_open"), 
        Output("trans-prod-dd", "options"), 
        Output("trans-channel-dd", "options"),
        Output("trans-channel-dd", "value"), # NUEVO: Asigna valor automático
        Output("modal-return-stock", "is_open"), 
        Output("ret-channel-dd", "options"),
        Output("ret-channel-dd", "value")],   # NUEVO: Asigna valor automático
        [Input("btn-open-trans", "n_clicks"), 
        Input("btn-open-return", "n_clicks"), 
        Input("btn-close-trans", "n_clicks"), 
        Input("btn-close-ret", "n_clicks")],
        [State("active-consignment-tab", "data")], # Recibe la tienda seleccionada
        prevent_initial_call=True
    )
    def manage_transfer_return_modals(n_t, n_r, c_t, c_r, active_id):
        ctx = callback_context
        if not ctx.triggered or ctx.triggered[0]['value'] in [None, 0]: 
            return False, [], [], None, False, [], None
        
        trig_id = ctx.triggered_id
        if "btn-close" in str(trig_id): 
            return False, [], [], None, False, [], None
        
        uid = int(current_user.id)
        chans = get_channels(uid)
        phys = chans[chans['is_physical'] == True] if not chans.empty else pd.DataFrame()
        c_opts = [{'label': r['name'], 'value': int(r['channel_id'])} for _, r in phys.iterrows()]

        # Si hay una tienda seleccionada en los tabs, pre-seleccionarla
        pre_selected_value = int(active_id) if active_id else None

        if trig_id == "btn-open-trans":
            prods = load_products(uid)
            p_opts = [{'label': f"{r['name']} (Stock: {int(r['stock'])})", 'value': int(r['product_id'])} for _, r in prods[prods['stock']>0].iterrows()]
            # Retorna: TransIsOpen, ProdOpts, ChanOpts, SELECTED_CHAN, RetIsOpen, RetChanOpts, RetSELECTED_CHAN
            return True, p_opts, c_opts, pre_selected_value, False, [], None
            
        if trig_id == "btn-open-return":
            # Al abrir devolución, se activará el filtrado de productos automáticamente al asignar el ret-channel-dd.value
            return False, [], [], None, True, c_opts, pre_selected_value
            
        return False, [], [], None, False, [], None
    # 5. EJECUCIÓN (COMMITS CON LOADING AUTOMÁTICO)
    @app.callback(
        [Output("modal-new-loc", "is_open", allow_duplicate=True), Output("store-data-signal", "data", allow_duplicate=True), 
         Output(STORE_ID, "data", allow_duplicate=True), Output("btn-save-loc", "disabled")],
        Input("btn-save-loc", "n_clicks"),
        [State("new-loc-name", "value"), State("new-loc-pct", "value"), State("new-loc-fixed", "value"), State("store-loc-id-edit", "data")],
        prevent_initial_call=True
    )
    def commit_store(n, name, pct, fixed, edit_id):
        if not n or not name: raise PreventUpdate
        uid = int(current_user.id)
        try:
            with engine.connect() as conn:
                with conn.begin():
                    if edit_id:
                        conn.execute(text("UPDATE channels SET name=:nm, commission_percent=:pct, commission_fixed=:fix WHERE channel_id=:cid AND user_id=:uid"), {"nm": name, "pct": pct, "fix": fixed, "cid": int(edit_id), "uid": uid})
                    else:
                        add_channel_consignment({"name": name, "commission_percent": pct, "commission_fixed": fixed}, uid)
            return False, {'type': 'directory_update', 'ts': time.time()}, show_msg("Guardado exitoso.", "success"), False
        except Exception as e:
            return no_update, no_update, show_msg(str(e), "danger"), False

    @app.callback(
        [Output("modal-confirm-delete-loc", "is_open", allow_duplicate=True), Output("store-data-signal", "data", allow_duplicate=True), 
         Output(STORE_ID, "data", allow_duplicate=True), Output("btn-confirm-del-loc", "disabled")],
        Input("btn-confirm-del-loc", "n_clicks"),
        State("store-loc-id-delete", "data"),
        prevent_initial_call=True
    )
    def commit_delete(n, cid):
        if not n or cid is None: raise PreventUpdate
        ok, msg = delete_consignment_location_safe(cid, current_user.id)
        return False, ({'type': 'directory_update', 'ts': time.time()} if ok else no_update), show_msg(msg, "success" if ok else "danger"), False

    @app.callback(
        [Output("modal-transfer", "is_open", allow_duplicate=True), Output("modal-return-stock", "is_open", allow_duplicate=True), 
         Output("store-data-signal", "data", allow_duplicate=True), Output(STORE_ID, "data", allow_duplicate=True),
         Output("btn-confirm-trans", "disabled"), Output("btn-confirm-ret", "disabled")],
        [Input("btn-confirm-trans", "n_clicks"), Input("btn-confirm-ret", "n_clicks")],
        [State("trans-prod-dd", "value"), State("trans-channel-dd", "value"), State("trans-qty", "value"),
         State("ret-prod-dd", "value"), State("ret-channel-dd", "value"), State("ret-qty", "value")],
        prevent_initial_call=True
    )
    def commit_transfer_actions(n_t, n_r, tp, tc, tq, rp, rc, rq):
        ctx = callback_context
        uid = int(current_user.id)
        if ctx.triggered_id == "btn-confirm-trans" and n_t:
            if not all([tp, tc, tq]): return True, False, no_update, show_msg("Faltan datos", "warning"), False, False
            ok, msg = transfer_stock_to_consignment(int(tp), int(tc), int(tq), uid)
            return not ok, False, ({'type': 'inventory_update', 'ts': time.time()} if ok else no_update), show_msg(msg, "success" if ok else "danger"), False, False
        if ctx.triggered_id == "btn-confirm-ret" and n_r:
            if not all([rp, rc, rq]): return False, True, no_update, show_msg("Faltan datos", "warning"), False, False
            ok, msg = transfer_back_to_main(int(rp), int(rc), int(rq), uid)
            return False, not ok, ({'type': 'inventory_update', 'ts': time.time()} if ok else no_update), show_msg(msg, "success" if ok else "danger"), False, False
        raise PreventUpdate