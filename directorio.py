# directorio.py
import time 
from dash import dcc, html, dash_table, no_update, callback_context
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output, State
from dash.exceptions import PreventUpdate
from flask_login import current_user

from app import app
from ui_helper import show_msg, STORE_ID  # <--- IMPORTANTE

from database import (
    get_clients, add_client, update_client, delete_client,
    get_channels, add_channel, update_channel, delete_channel,
    get_suppliers, add_supplier, update_supplier, delete_supplier
)

def get_layout():
    return html.Div([
        # --- STORES DE CONTROL ---
        dcc.Store(id='dir-edit-id'),       
        dcc.Store(id='dir-delete-id'),     
        dcc.Store(id='dir-current-entity'),
        
        # Store para señal de éxito (timestamp).
        dcc.Store(id='operation-success-signal'), 

        # --- MODAL INFO (SOLO LECTURA) ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Información Detallada")),
            dbc.ModalBody(id="info-modal-body"),
            dbc.ModalFooter(
                dbc.Button("Cerrar", id="info-close", className="ms-auto", n_clicks=0)
            )
        ], id="modal-info", is_open=False),

        # --- MODAL CLIENTE ---
        dbc.Modal([
            dbc.ModalHeader("Gestionar Cliente"),
            dbc.ModalBody([
                dbc.Label("Nombre / Apodo *:", className="small fw-bold"),
                dbc.Input(id="client-name", className="mb-2", size="sm", placeholder="Ej: Juan Pérez"),
                dbc.Row([
                    dbc.Col([dbc.Label("Teléfono:", className="small fw-bold"), dbc.Input(id="client-phone", size="sm", placeholder="Sin guiones")], width=6),
                    dbc.Col([dbc.Label("Instagram:", className="small fw-bold"), dbc.Input(id="client-ig", size="sm", placeholder="@usuario")], width=6),
                ], className="mb-2"),
                dbc.Label("Email:", className="small fw-bold"),
                dbc.Input(id="client-email", type="email", className="mb-2", size="sm", placeholder="correo@ejemplo.com"),
                dbc.Label("Notas:", className="small fw-bold"),
                dbc.Textarea(id="client-notes", size="sm", rows=3, placeholder="Preferencias...")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="client-cancel", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar", id="client-save", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-client", is_open=False),

        # --- MODAL CANAL ---
        dbc.Modal([
            dbc.ModalHeader("Gestionar Canal o Punto de Venta"),
            dbc.ModalBody([
                dbc.Label("Nombre *:", className="small fw-bold"),
                dbc.Input(id="channel-name", className="mb-3", size="sm", placeholder="Ej: Tienda Orgánica o Instagram"),
                
                dbc.Row([
                    dbc.Col([
                        dbc.Label("Comisión (%)", className="small fw-bold"),
                        dbc.Input(id="channel-pct", type="number", min=0, step=0.01, size="sm", placeholder="0")
                    ]),
                    dbc.Col([
                        dbc.Label("Costo Fijo ($)", className="small fw-bold"),
                        dbc.Input(id="channel-fixed", type="number", min=0, step=0.01, size="sm", placeholder="0")
                    ]),
                ], className="mb-3"),

                html.Div([
                    dbc.Checklist(
                        options=[{"label": "Es un punto de Consignación (maneja stock físico)", "value": 1}],
                        value=[],
                        id="channel-is-phys-check",
                        switch=True,
                        className="small fw-bold text-primary"
                    ),
                ], className="bg-light p-2 rounded border")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="channel-cancel", size="sm", color="secondary"),
                dbc.Button("Guardar", id="channel-save", size="sm", color="primary")
            ])
        ], id="modal-channel", is_open=False),

        # --- MODAL PROVEEDOR ---
        dbc.Modal([
            dbc.ModalHeader("Gestionar Proveedor"),
            dbc.ModalBody([
                dbc.Label("Empresa / Nombre *:", className="small fw-bold"),
                dbc.Input(id="supp-name", className="mb-2", size="sm", placeholder="Ej: Empaques SA"),
                dbc.Row([
                    dbc.Col([dbc.Label("Contacto:", className="small fw-bold"), dbc.Input(id="supp-contact", size="sm", placeholder="Vendedor")], width=6),
                    dbc.Col([dbc.Label("Teléfono:", className="small fw-bold"), dbc.Input(id="supp-phone", size="sm", placeholder="Teléfono")], width=6),
                ], className="mb-2"),
                dbc.Label("Notas:", className="small fw-bold"),
                dbc.Textarea(id="supp-notes", size="sm", rows=3, placeholder="Detalles...")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="supp-cancel", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar", id="supp-save", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-supplier", is_open=False),

        # --- MODAL BORRAR ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Seguro que deseas eliminar este registro?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="del-cancel", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="del-confirm", size="sm", color="danger"),
                    type="circle"
                )
            ])
        ], id="modal-delete", is_open=False),

        # --- CONTENIDO PRINCIPAL ---
        html.Div(className="p-2 p-md-4", children=[
            html.H3("Directorio", className="mb-4"),
            
            dbc.Tabs(id="dir-tabs", active_tab="tab-clients", children=[
                # 1. TAB CLIENTES
                dbc.Tab(label="Clientes", tab_id="tab-clients", children=[
                    html.Div(className="p-3 bg-white pos-card mt-3", children=[
                        dbc.Row([
                            dbc.Col(dbc.InputGroup([
                                dbc.InputGroupText(html.I(className="fas fa-search"), className="bg-transparent border-end-0"),
                                dbc.Input(id="search-client", placeholder="Buscar cliente...", size="sm", className="modern-input border-start-0 ps-0")
                            ]), xs=12, md=4, className="mb-2 mb-md-0"),
                            dbc.Col(dbc.Button([html.I(className="fas fa-plus me-2"), "Nuevo Cliente"], id="btn-new-client", className="btn-glow-success fw-bold ms-auto"), width="auto")
                        ], className="mb-3"),
                        dash_table.DataTable(
                            id="table-clients",
                            columns=[
                                {"name": "Nombre", "id": "name"},
                                {"name": "Info", "id": "info"},
                                {"name": "Editar", "id": "edit"},
                                {"name": "Borrar", "id": "delete"}
                            ],
                            style_table={'overflowX': 'auto'},
                            style_cell={'textAlign': 'left', 'fontSize': '0.9rem', 'padding': '12px', 'borderBottom': '1px solid #f0f0f0'},
                            style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa', 'borderBottom': '2px solid #eaeaea', 'color': '#555'},
                            style_as_list_view=True,
                            page_size=10
                        )
                    ])
                ]),
                # 2. TAB PROVEEDORES
                dbc.Tab(label="Proveedores", tab_id="tab-suppliers", children=[
                    html.Div(className="p-3 bg-white pos-card mt-3", children=[
                        dbc.Row([
                            dbc.Col(dbc.InputGroup([
                                dbc.InputGroupText(html.I(className="fas fa-search"), className="bg-transparent border-end-0"),
                                dbc.Input(id="search-supp", placeholder="Buscar proveedor...", size="sm", className="modern-input border-start-0 ps-0")
                            ]), xs=12, md=4, className="mb-2 mb-md-0"),
                            dbc.Col(dbc.Button([html.I(className="fas fa-plus me-2"), "Nuevo Proveedor"], id="btn-new-supp", className="btn-glow-success fw-bold ms-auto"), width="auto")
                        ], className="mb-3"),
                        dash_table.DataTable(
                            id="table-suppliers",
                            columns=[
                                {"name": "Empresa", "id": "name"},
                                {"name": "Info", "id": "info"},
                                {"name": "Editar", "id": "edit"},
                                {"name": "Borrar", "id": "delete"}
                            ],
                            style_cell={'textAlign': 'left', 'fontSize': '0.9rem', 'padding': '12px', 'borderBottom': '1px solid #f0f0f0'},
                            style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa', 'borderBottom': '2px solid #eaeaea', 'color': '#555'},
                            style_as_list_view=True,
                            page_size=10
                        )
                    ])
                ]),
                # 3. TAB CANALES
                dbc.Tab(label="Canales y Puntos", tab_id="tab-channels", children=[
                    html.Div(className="p-3 bg-white pos-card mt-3", children=[
                        dbc.Row([
                            dbc.Col([
                                html.H6("Configuración de Venta y Consignación", className="fw-bold mb-0"),
                                html.P("Define tus canales digitales y tiendas físicas.", className="text-muted small")
                            ], width=True),
                            dbc.Col(dbc.Button([html.I(className="fas fa-plus me-2"), "Nuevo Canal/Tienda"], id="btn-new-channel", className="btn-glow-success fw-bold"), width="auto")
                        ], className="mb-3 align-items-center"),
                        
                        dash_table.DataTable(
                            id="table-channels",
                            columns=[
                                {"name": "Nombre", "id": "name"},
                                {"name": "Tipo", "id": "tipo_display"}, # Nueva columna visual
                                {"name": "Comisión %", "id": "commission_percent"},
                                {"name": "Editar", "id": "edit"},
                                {"name": "Borrar", "id": "delete"}
                            ],
                            style_cell={'textAlign': 'left', 'fontSize': '0.9rem', 'padding': '12px', 'borderBottom': '1px solid #f0f0f0'},
                            style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa', 'borderBottom': '2px solid #eaeaea', 'color': '#555'},
                            style_as_list_view=True,
                            data=[],
                            page_size=10
                        )
                    ])
                ]),
            ])
        ])
    ])

def register_callbacks(app):
    
    # ---------------------------------------------------------
    # 1. EJECUTAR OPERACIÓN (GUARDAR/BORRAR) -> ENVÍA SEÑAL Y TOAST
    # ---------------------------------------------------------
    @app.callback(
        Output("operation-success-signal", "data"), # Señal para actualizar tablas y cerrar modales
        Output(STORE_ID, "data"),                   # Toast Global
        
        # Desbloquear botones (Loading)
        Output("client-save", "disabled"),
        Output("channel-save", "disabled"),
        Output("supp-save", "disabled"),
        Output("del-confirm", "disabled"),

        [Input("client-save", "n_clicks"), Input("channel-save", "n_clicks"), Input("supp-save", "n_clicks"), Input("del-confirm", "n_clicks")],
        
        [State("dir-edit-id", "data"), State("dir-delete-id", "data"), State("dir-current-entity", "data"),
         State("client-name", "value"), State("client-phone", "value"), State("client-ig", "value"), State("client-email", "value"), State("client-notes", "value"),
         State("channel-name", "value"), State("channel-pct", "value"),
         State("supp-name", "value"), State("supp-contact", "value"), State("supp-phone", "value"), State("supp-notes", "value")],
        prevent_initial_call=True
    )
    def execute_operation(n_c, n_ch, n_s, n_d, edit_id, del_id, entity, 
                          c_nm, c_ph, c_ig, c_em, c_nt, 
                          ch_nm, ch_pc, 
                          s_nm, s_cn, s_ph, s_nt):
        
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        
        ts = time.time()
        msg = ""
        success = False

        try:
            # --- BORRAR ---
            if "del-confirm" in trig and del_id:
                if entity == "client": delete_client(del_id, uid)
                elif entity == "channel": delete_channel(del_id, uid)
                elif entity == "supplier": delete_supplier(del_id, uid)
                
                # Éxito Borrado: Signal, Toast, False, False, False, False
                return {"ts": ts}, show_msg("Registro eliminado correctamente.", "success"), False, False, False, False

            # --- GUARDAR ---
            c_nm = c_nm.strip() if c_nm else ""
            ch_nm = ch_nm.strip() if ch_nm else ""
            s_nm = s_nm.strip() if s_nm else ""

            if entity == "client":
                if not c_nm: raise ValueError("Nombre requerido")
                data = {"name": c_nm, "phone": c_ph, "email": c_em, "instagram_user": c_ig, "notes": c_nt}
                if edit_id: update_client(edit_id, data, uid); msg="Cliente actualizado."
                else: add_client(data, uid); msg="Cliente guardado exitosamente."
                success = True
            
            elif entity == "channel":
                if not ch_nm: raise ValueError("Nombre del canal requerido")
                comm_pct = float(ch_pc) if ch_pc else 0.0
                data = {"name": ch_nm, "commission_percent": comm_pct, "commission_fixed": 0.0}
                if edit_id: update_channel(edit_id, data, uid); msg="Canal actualizado."
                else: add_channel(data, uid); msg="Canal creado exitosamente."
                success = True
                
            elif entity == "supplier":
                if not s_nm: raise ValueError("Nombre empresa requerido")
                data = {"nm": s_nm, "cn": s_cn, "ph": s_ph, "nt": s_nt}
                if edit_id: update_supplier(edit_id, data, uid); msg="Proveedor actualizado."
                else: add_supplier(data, uid); msg="Proveedor guardado exitosamente."
                success = True

            if success:
                # Éxito Guardado: Signal, Toast, False, False, False, False
                return {"ts": ts}, show_msg(msg, "success"), False, False, False, False
        
        except Exception as e:
            # Error: No signal, Toast Error, False, False, False, False (Desbloquear botones)
            return no_update, show_msg(f"Error: {e}", "error"), False, False, False, False
        
        return no_update, no_update, False, False, False, False


    # ---------------------------------------------------------
    # 2. ACTUALIZAR TABLAS (SOLO DATOS)
    # ---------------------------------------------------------
    # directorio.py - Callback handle_refresh actualizado

    @app.callback(
        Output("table-clients", "data"),
        Output("table-channels", "data"),
        Output("table-suppliers", "data"),
        [Input("operation-success-signal", "data"), 
        Input("dir-tabs", "active_tab"), 
        Input("search-client", "value"), 
        Input("search-supp", "value")]
    )
    def handle_refresh(signal, tab, q_cli, q_supp):
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        
        # --- 1. CARGA DE CLIENTES ---
        df_c = get_clients(uid)
        if q_cli and not df_c.empty:
            df_c = df_c[df_c['name'].str.contains(q_cli, case=False, na=False)]
        # Añadimos marcadores visuales
        df_c['info'] = "ℹ️"; df_c['edit'] = "✏️"; df_c['delete'] = "🗑️"; df_c['id'] = df_c['client_id']
        
        # --- 2. CARGA DE CANALES Y PUNTOS (LÓGICA DE STOCK) ---
        df_ch = get_channels(uid)
        if not df_ch.empty:
            # Solo mostrar los que no has borrado (activos)
            df_ch = df_ch[df_ch['is_active'] == True].copy()
            
            # CLASIFICACIÓN LOGICA PARA LA COLUMNA "TIPO"
            # Si is_physical es True -> Es una tienda que tiene tus productos (Consignación).
            # Si is_physical es False/None -> Es un medio de venta (Instagram, Farmers Market, etc).
            if 'is_physical' in df_ch.columns:
                df_ch['tipo_display'] = df_ch['is_physical'].apply(
                    lambda x: "Punto de Consignación" if x == True 
                    else "Canal de Venta"
                )
            else:
                # Por si la columna no existe en el DataFrame por algún error de carga
                df_ch['tipo_display'] = "Canal de Venta"

            df_ch['edit'] = "✏️"; df_ch['delete'] = "❌"; df_ch['id'] = df_ch['channel_id']
        
        # --- 3. CARGA DE PROVEEDORES ---
        df_s = get_suppliers(uid)
        if q_supp and not df_s.empty:
            df_s = df_s[df_s['name'].str.contains(q_supp, case=False, na=False)]
        df_s['info'] = "ℹ️"; df_s['edit'] = "✏️"; df_s['delete'] = "🗑️"; df_s['id'] = df_s['supplier_id']

        # Retornamos los diccionarios para las 3 tablas
        return df_c.to_dict('records'), df_ch.to_dict('records'), df_s.to_dict('records')


    # ---------------------------------------------------------
    # 3. GESTIÓN DE MODALES (APERTURA, CIERRE, LIMPIEZA)
    # ---------------------------------------------------------
    @app.callback(
        Output("modal-client", "is_open"), Output("client-name", "value"), Output("client-phone", "value"), Output("client-ig", "value"), Output("client-email", "value"), Output("client-notes", "value"),
        Output("modal-channel", "is_open"), Output("channel-name", "value"), Output("channel-pct", "value"), 
        Output("modal-supplier", "is_open"), Output("supp-name", "value"), Output("supp-contact", "value"), Output("supp-phone", "value"), Output("supp-notes", "value"),
        Output("modal-info", "is_open"), Output("info-modal-body", "children"),
        Output("modal-delete", "is_open"), 
        Output("dir-delete-id", "data"), Output("dir-edit-id", "data"), Output("dir-current-entity", "data"),
        
        [Input("btn-new-client", "n_clicks"), Input("btn-new-channel", "n_clicks"), Input("btn-new-supp", "n_clicks"),
         Input("table-clients", "active_cell"), Input("table-channels", "active_cell"), Input("table-suppliers", "active_cell"),
         Input("client-cancel", "n_clicks"), Input("channel-cancel", "n_clicks"), Input("supp-cancel", "n_clicks"), Input("del-cancel", "n_clicks"), Input("info-close", "n_clicks"),
         Input("operation-success-signal", "data")], 
        
        [State("table-clients", "derived_virtual_data"), State("table-channels", "derived_virtual_data"), State("table-suppliers", "derived_virtual_data")]
    )
    def manage_modals(n1, n2, n3, ac_cli, ac_ch, ac_supp, c1, c2, c3, c4, c5, sig, d_cli, d_ch, d_supp):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id'].split('.')[0]

        # Helper para cerrar todo (usado en cancelar, success y cerrar info)
        def close_all():
            return (
                False, "", "", "", "", "", # Cliente
                False, "", "",             # Canal
                False, "", "", "", "",     # Proveedor
                False, "",                 # Info
                False,                     # Delete
                None, None, None           # Stores
            )

        # Si se recibió señal de éxito (guardado exitoso) -> CERRAR TODO
        if trig == "operation-success-signal":
            return close_all()

        # Cancelar
        if "cancel" in trig or "close" in trig:
            return close_all()

        # NUEVOS (PLACEHOLDERS VACÍOS)
        if trig == "btn-new-client":
            return (True, "", "", "", "", "", False, "", "", False, "", "", "", "", False, "", False, None, None, "client")
        if trig == "btn-new-channel":
            return (False, "", "", "", "", "", True, "", "", False, "", "", "", "", False, "", False, None, None, "channel")
        if trig == "btn-new-supp":
            return (False, "", "", "", "", "", False, "", "", True, "", "", "", "", False, "", False, None, None, "supplier")

        # CLICKS EN TABLA
        if "table" in trig:
            if trig == "table-clients": cell, data, entity = ac_cli, d_cli, "client"
            elif trig == "table-channels": cell, data, entity = ac_ch, d_ch, "channel"
            else: cell, data, entity = ac_supp, d_supp, "supplier"
            
            if not cell: raise PreventUpdate
            row_id = cell['row_id']
            col_id = cell['column_id']
            row = next((r for r in data if r['id'] == row_id), None)
            
            # EDITAR (Pre-llenar datos)
            if col_id == "edit":
                if entity == "client":
                    return (True, row['name'], row['phone'], row['instagram_user'], row['email'], row['notes'], 
                            False, "", "", False, "", "", "", "", False, "", False, None, row_id, entity)
                if entity == "channel":
                    return (False, "", "", "", "", "", 
                            True, row['name'], row['commission_percent'], 
                            False, "", "", "", "", False, "", False, None, row_id, entity)
                if entity == "supplier":
                    return (False, "", "", "", "", "", False, "", "", 
                            True, row['name'], row['contact_name'], row['phone'], row['notes'], 
                            False, "", False, None, row_id, entity)

            # INFO (Solo lectura)
            elif col_id == "info":
                content = []
                if entity == "client":
                    content = [
                        html.H4(row['name'], className="text-primary"), html.Hr(),
                        html.P([html.Strong("Tel: "), row.get('phone') or "-"]),
                        html.P([html.Strong("IG: "), row.get('instagram_user') or "-"]),
                        html.P([html.Strong("Email: "), row.get('email') or "-"]),
                        html.Div([html.Strong("Notas:"), html.P(row.get('notes') or "-", className="text-muted small")], className="bg-light p-2 mt-2 rounded")
                    ]
                elif entity == "supplier":
                    content = [
                        html.H4(row['name'], className="text-success"), html.Hr(),
                        html.P([html.Strong("Contacto: "), row.get('contact_name') or "-"]),
                        html.P([html.Strong("Tel: "), row.get('phone') or "-"]),
                        html.Div([html.Strong("Notas:"), html.P(row.get('notes') or "-", className="text-muted small")], className="bg-light p-2 mt-2 rounded")
                    ]
                return (False, "", "", "", "", "", False, "", "", False, "", "", "", "", True, content, False, None, None, entity)

            # BORRAR
            elif col_id == "delete":
                return (False, "", "", "", "", "", False, "", "", False, "", "", "", "", False, "", True, row_id, None, entity)

        raise PreventUpdate