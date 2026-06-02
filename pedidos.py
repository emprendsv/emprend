# pedidos.py
from dash import dcc, html, callback_context, no_update, dash_table
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output, State, ALL
from dash.exceptions import PreventUpdate
from dash.dash_table.Format import Format, Scheme
import pandas as pd
from flask_login import current_user
from datetime import date, datetime
import time

from app import app
from ui_helper import show_msg, STORE_ID 

from database import (
    get_orders, add_order, update_order, delete_order, convert_order_to_sale,
    get_all_product_options_for_orders, delete_orders_bulk,
    get_clients, add_client, get_product_stock_level# <--- NUEVOS IMPORTS
)

def get_layout():
    today_date = date.today()

    return html.Div([
        dcc.Store(id='store-order-id-to-edit'),
        dcc.Store(id='store-order-id-to-delete'),
        dcc.Store(id='order-product-prices-store'),
        dcc.Download(id="download-orders-excel"), 
        
        # --- MODAL: CLIENTE RÁPIDO (NUEVO) ---
        dbc.Modal([
            dbc.ModalHeader("Nuevo Cliente Rápido"),
            dbc.ModalBody([
                dbc.Label("Nombre *"),
                dbc.Input(id="quick-order-client-name", placeholder="Nombre del cliente", className="mb-2"),
                # Eliminamos el input de teléfono y ponemos el texto
                html.Span("Información extra del cliente se agrega en Directorio", className="small text-muted")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-quick-order-client", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar y Usar", id="btn-save-quick-order-client", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-quick-order-client", is_open=False, centered=True, zIndex=1060),

        # --- MODAL CREAR/EDITAR PEDIDO ---
        dbc.Modal([
        dbc.ModalHeader(dbc.ModalTitle(id="order-modal-title", className="fs-5 fw-bold"), className="py-2 bg-light"),
        dbc.ModalBody([
            html.Div(id="order-alert"),
            
            # FILA 1: Cliente y Estado (Se mantiene igual)
            dbc.Row([
                dbc.Col([
                    dbc.Label("Cliente:", className="small mb-0 fw-bold"),
                    dbc.InputGroup([
                        dcc.Dropdown(id='order-customer-dropdown', options=[], placeholder="Seleccionar...", style={'flex': 1, 'fontSize': '0.85rem'}),
                        dbc.Button("+", id="btn-open-quick-order-client", color="outline-primary", size="sm"),
                    ], size="sm")
                ], width=6),
                dbc.Col([
                    dbc.Label("Canal de Venta:", className="fw-bold"),
                    dcc.Dropdown(
                        id="payment-channel-dropdown", 
                        options=[], # Se llenará vía callback
                        placeholder="Selecciona el canal (Instagram, Bazar, etc.)",
                        className="mb-3"
                    ),
                ],width =3),
                dbc.Col([
                    dbc.Label("Estado:", className="small mb-0 fw-bold"),
                    dbc.Select(id="order-status-select", options=[
                        {"label": "⏳ Pendiente", "value": "Pendiente"},
                        {"label": "⚙️ En Proceso", "value": "En Proceso"},
                        {"label": "✅ Listo", "value": "Listo"}
                    ], value="Pendiente", size="sm")
                ], width=3),
            ], className="g-2 mb-2"),

            # FILA 2: Producto, Cantidad y Cargo Extra (Se mantiene igual)
            dbc.Row([
                dbc.Col([
                    dbc.Label("Producto:", className="small mb-0 fw-bold"),
                    dcc.Dropdown(id='order-product-dropdown', placeholder="Buscar...", style={'fontSize': '0.85rem'})
                ], width=6),
                dbc.Col([
                    dbc.Label("Cant.:", className="small mb-0 fw-bold"),
                    dbc.Input(id="order-qty-input", type="number", min=1, placeholder=1, size="sm")
                ], width=3),
                dbc.Col([
                    dbc.Label("Cargo Extra ($):", className="small mb-0 fw-bold"),
                    dbc.Input(id="order-extra-input", type="number", min=0, placeholder="0.00", size="sm")
                ], width=3),
            ], className="g-2 mb-2"),

            # FILA 3: Fecha y Notas
            dbc.Row([
                dbc.Col([
                    dbc.Label("Fecha de Entrega:", className="small mb-0 fw-bold"),
                    dcc.DatePickerSingle(id="order-date-picker", display_format="DD/MM/YYYY", className="d-block")
                ], width=4),
                dbc.Col([
                    dbc.Label("Notas / Observaciones:", className="small mb-0 fw-bold"),
                    dbc.Textarea(id="order-notes-input", rows=2, placeholder="Detalles específicos...", size="sm", className="mb-2"),
                ], width=8)
            ], className="g-2 mb-2"),

            # --- SE HA ELIMINADO LA SECCIÓN DE MÉTODO DE PAGO AQUÍ ---

            # FILA FINAL: Solo el Total (Sin cambio ni efectivo recibido)
            dbc.Row([
                dbc.Col([
                    html.Div([
                        html.Small("TOTAL DEL PEDIDO:", className="text-muted fw-bold"),
                        html.H4("$ 0.00", id="lbl-order-total-calc", className="fw-bold m-0 text-primary"),
                    ], className="text-end")
                ], width=12),
            ], className="g-2 mt-3"),

        ], className="py-2 px-3"),
        dbc.ModalFooter([
            dbc.Button("Eliminar", id="btn-delete-order", color="danger", size="sm", className="me-auto", style={"display": "none"}),
            # --- NUEVO BOTÓN FINALIZAR ---
            dbc.Button([html.I(className="fas fa-check-circle me-2"), "Finalizar y Cobrar"], 
                    id="btn-open-payment-modal", color="success", size="sm", style={"display": "none"}),
            
            dbc.Button("Cancelar", id="btn-cancel-order", color="secondary", size="sm", outline=True),
            dcc.Loading(
                dbc.Button("Guardar Cambios", id="btn-save-order", color="primary", size="sm"),
                type="circle"
            )
        ], className="py-2")
        ], id="order-modal", is_open=False, size="lg"),

        # --- pedidos.py: MODAL DE PAGO ACTUALIZADO ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Finalizar Pedido: Procesar Pago", className="text-success")),
            dbc.ModalBody([
                html.Div(id="payment-feedback-order"),
                
                # Resumen Visual
                html.Div([
                    html.Small("Total del Pedido:", className="text-muted fw-bold"),
                    html.H2("$ 0.00", id="payment-total-display", className="text-primary fw-bold"),
                    html.Div(id="order-channel-fee-info", className="small text-muted fst-italic"),
                ], className="text-center mb-3 p-2 bg-light rounded border"),

                dbc.Row([
                    # Columna Izquierda: Ajustes Financieros
                    dbc.Col([
                        dbc.Label("Descuento:", style={"fontSize": "0.75rem"}, className="mb-0"),
                        dbc.InputGroup([
                            dbc.Input(id='order-final-discount', type='number', min=0, value=0, size="sm"),
                            dbc.Select(
                                id="order-final-discount-type",
                                options=[{"label": "$", "value": "fixed"}, {"label": "%", "value": "percent"}],
                                value="fixed", size="sm", style={"maxWidth": "60px"}
                            ),
                        ], size="sm", className="mb-2"),

                        dbc.Label("Recargo Pago (%):", style={"fontSize": "0.75rem"}, className="mb-0"),
                        dbc.Input(id='order-final-surcharge', type='number', min=0, value=0, size="sm", className="mb-1"),
                        dbc.Switch(id="order-final-absorb", label="Asumir recargo", value=False, style={"fontSize": "0.7rem"}, className="fw-bold mb-2"),
                    ], width=6, className="pe-2 border-end"),

                    # Columna Derecha: Método y Efectivo
                    dbc.Col([
                        dbc.Label("Método de Pago:", style={"fontSize": "0.75rem"}, className="mb-0"),
                        dbc.Select(
                            id="payment-method-final",
                            options=[
                                {"label": "💵 Efectivo", "value": "Efectivo"},
                                {"label": "💳 Tarjeta", "value": "Tarjeta"},
                                {"label": "🏦 Transferencia", "value": "Transferencia"},
                                {"label": "🔗 Link de Pago", "value": "Link de Pago"},
                            ], value="Efectivo", size="sm", className="mb-2"
                        ),
                        dbc.Collapse([
                            dbc.Label("Recibido:", style={"fontSize": "0.75rem"}, className="mb-0"),
                            dbc.Input(id="payment-cash-received", type="number", placeholder="0.00", size="sm"),
                            html.Div([
                                html.Small("Cambio: ", className="text-muted"),
                                html.Span("$ 0.00", id="payment-change-display", className="fw-bold text-danger")
                            ], className="mt-1")
                        ], id="payment-collapse-cash", is_open=True),
                    ], width=6),
                ]),
                
                dbc.Label("Notas Finales:", style={"fontSize": "0.75rem"}, className="mt-2 mb-0"),
                dbc.Textarea(id="payment-notes-extra", placeholder="Notas de la venta...", rows=1, className="small")
            ]),
            dbc.ModalFooter([
                dbc.Button("Atrás", id="btn-back-to-order", color="secondary", outline=True, size="sm"),
                dcc.Loading(
                    dbc.Button("CONFIRMAR Y REGISTRAR VENTA", id="btn-confirm-final-sale", color="success", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-payment-process", is_open=False, centered=True),

        # --- MODAL CONFIRMAR BORRADO ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Eliminar este pedido permanentemente?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-del-order", color="secondary"),
                # LOADING EN BOTÓN ELIMINAR
                dcc.Loading(
                    dbc.Button("Eliminar", id="btn-confirm-del-order", color="danger"),
                    type="circle"
                )
            ])
        ], id="order-delete-modal", is_open=False),

        # --- PESTAÑAS PRINCIPALES ---
        dbc.Tabs(id="orders-sub-tabs", active_tab="sub-tab-board", children=[
            
            # TAB 1: TABLERO (Cards)
            dbc.Tab(label="Tablero (Activos)", tab_id="sub-tab-board", children=[
                html.Div(className="p-2 p-md-4", children=[
                    # KPIs
                    dbc.Row([
                        dbc.Col(dbc.Card([dbc.CardBody([html.H3(id="count-pendiente", children="0", className="text-warning fw-bold mb-0 mt-1"), html.Small("Pendientes", className="text-muted fw-bold text-uppercase mb-1")], className="text-center p-2")], className="pos-card h-100 border-warning"), xs=6, md=3, className="mb-3"),
                        dbc.Col(dbc.Card([dbc.CardBody([html.H3(id="count-proceso", children="0", className="text-info fw-bold mb-0 mt-1"), html.Small("En Proceso", className="text-muted fw-bold text-uppercase mb-1")], className="text-center p-2")], className="pos-card h-100 border-info"), xs=6, md=3, className="mb-3"),
                        dbc.Col(dbc.Card([dbc.CardBody([html.H3(id="count-listo", children="0", className="text-primary fw-bold mb-0 mt-1"), html.Small("Listos", className="text-muted fw-bold text-uppercase mb-1")], className="text-center p-2")], className="pos-card h-100 border-primary"), xs=6, md=3, className="mb-3"),
                        dbc.Col(dbc.Card([dbc.CardBody([html.H3(id="count-entregado", children="0", className="text-success fw-bold mb-0 mt-1"), html.Small("Finalizados", className="text-muted fw-bold text-uppercase mb-1")], className="text-center p-2")], className="pos-card h-100 border-success"), xs=6, md=3, className="mb-3"),
                    ], className="mb-4"),

                    # Controles Tablero
                    dbc.Row([
                        dbc.Col(html.H3("Pedidos en Curso"), width="auto", className="align-self-center"),
                        dbc.Col(
                            dbc.Select(
                                id="orders-sort-select",
                                options=[{"label": "📅 Más Antiguos (Urgentes)", "value": "asc"}, {"label": "📅 Más Recientes", "value": "desc"}],
                                value="asc", size="sm", className="fw-bold modern-input"
                            ), xs=12, sm=4, md=3, className="ms-auto mb-2 mb-sm-0"
                        ),
                        dbc.Col(dbc.Button([html.I(className="fas fa-plus me-2"), "Nuevo Pedido"], id="btn-new-order", className="btn-glow-success fw-bold"), width="auto")
                    ], className="mb-4 align-items-center"),

                    html.Div(id="orders-grid-container")
                ])
            ]),

            # TAB 2: HISTORIAL (Tabla)
            dbc.Tab(label="Historial Completo", tab_id="sub-tab-history", children=[
                html.Div(className="p-2 p-md-4", children=[
                    dbc.Row([
                        dbc.Col(html.H3("Historial de Todos los Pedidos"), width="auto"),
                        dbc.Col([
                            # LOADING EN DESCARGAR
                            dcc.Loading(
                                dbc.Button("Descargar Excel", id="btn-download-orders-excel", color="success", size="sm", className="me-2"),
                                type="circle"
                            )
                        ], width="auto", className="ms-auto"),
                        dbc.Col([
                            # LOADING EN BORRAR MASIVO
                            dcc.Loading(
                                dbc.Button("Borrar Seleccionados", id="btn-bulk-delete-orders", color="danger", size="sm"),
                                type="circle"
                            )
                        ], width="auto")
                    ], className="mb-3 align-items-center"),
                    
                    html.Div(id="bulk-delete-orders-output"),

                    dash_table.DataTable(
                        id='orders-history-table',
                        columns=[
                            {"name": "ID", "id": "order_id"},
                            {"name": "Fecha", "id": "fecha_fmt"},
                            {"name": "Cliente", "id": "customer_name"},
                            {"name": "Producto", "id": "product_name"},
                            {"name": "Cant.", "id": "quantity"},
                            {"name": "Extra ($)", "id": "extra_charge", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed)},
                            {"name": "Estado", "id": "status"},
                            {"name": "Notas", "id": "notes"},
                            {"name": "Editar", "id": "editar"},
                            {"name": "Eliminar", "id": "eliminar"}
                        ],
                        data=[],
                        page_size=15,
                        sort_action='native',
                        filter_action='native',
                        row_selectable='multi',
                        selected_rows=[],
                        style_table={'overflowX': 'auto'},
                        style_cell={'textAlign': 'left', 'minWidth': '80px'},
                        style_data_conditional=[
                            {'if': {'filter_query': '{status} = "Pendiente"', 'column_id': 'status'}, 'color': '#ffc107', 'fontWeight': 'bold'},
                            {'if': {'filter_query': '{status} = "Entregado" || {status} = "Finalizado"', 'column_id': 'status'}, 'color': 'green', 'fontWeight': 'bold'},
                        ],
                        style_cell_conditional=[
                            {'if': {'column_id': 'editar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '60px'},
                            {'if': {'column_id': 'eliminar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '60px'}
                        ]
                    )
                ])
            ])
        ])
    ])

def register_callbacks(app):
    # --- En pedidos.py -> register_callbacks() ---

    @app.callback(
        Output("lbl-order-total-calc", "children"),
        [Input("order-product-dropdown", "value"),
        Input("order-qty-input", "value"),
        Input("order-extra-input", "value")],
        State("order-product-prices-store", "data"), # <--- USAR EL STORE EN LUGAR DE OPTIONS
        prevent_initial_call=True
    )
    def update_order_math(prod_id, qty, extra, price_map):
        if not prod_id or not price_map:
            return "$ 0.00"
        
        # Obtenemos el precio del mapa usando el ID como string
        price = price_map.get(str(prod_id), 0.0)
        
        try:
            # Cálculo: (Precio * Cantidad) + Cargo Extra
            subtotal = price * int(qty or 0)
            total = subtotal + float(extra or 0)
            return f"$ {total:,.2f}"
        except Exception as e:
            print(f"Error cálculo total: {e}")
            return "$ 0.00"
    

    # 1. CARGAR DATOS (TABLERO E HISTORIAL)
    @app.callback(
        [Output("orders-grid-container", "children"),
        Output("orders-history-table", "data"),
        Output("order-product-dropdown", "options"),
        Output("order-product-prices-store", "data"),
        Output("payment-channel-dropdown", "options"),  # <--- Salida para el Canal en el Modal de Pago
        Output("count-pendiente", "children"),
        Output("count-proceso", "children"),
        Output("count-listo", "children"),
        Output("count-entregado", "children")],
        [Input("orders-sub-tabs", "active_tab"),
        Input("store-data-signal", "data"),
        Input("orders-sort-select", "value")]
    )
    def refresh_all_orders(tab, signal, sort_order):
        if not current_user.is_authenticated: 
            raise PreventUpdate
        
        user_id = int(current_user.id)
        
        # 1. CARGA DE DATOS DESDE DATABASE.PY
        orders_df = get_orders(user_id)
        raw_prod_data = get_all_product_options_for_orders(user_id)
        
        # Carga de Canales para el dropdown de "Finalizar Pedido"
        from database import get_channels
        df_chan = get_channels(user_id)
        chan_opts = [{'label': r['name'], 'value': r['channel_id']} for _, r in df_chan.iterrows() if r['is_active']]

        # 2. PROCESAMIENTO DE PRODUCTOS
        # Limpiamos opciones para el Dropdown (solo label y value)
        prod_opts = [{'label': d['label'], 'value': d['value']} for d in raw_prod_data]
        # Mapa de precios para el Store {id: precio}
        price_map = {str(d['value']): d['price'] for d in raw_prod_data}

        # 3. CÁLCULO DE KPIs
        c_pend = c_proc = c_list = c_entr = 0
        if not orders_df.empty:
            counts = orders_df['status'].value_counts()
            c_pend = counts.get("Pendiente", 0)
            c_proc = counts.get("En Proceso", 0)
            c_list = counts.get("Listo", 0)
            c_entr = counts.get("Entregado", 0) + counts.get("Finalizado", 0)

        # 4. LÓGICA DEL TABLERO (CARDS)
        cards_layout = no_update
        if tab == "sub-tab-board":
            # Filtramos para no mostrar los ya finalizados en el tablero de trabajo
            board_df = orders_df[orders_df['status'] != 'Finalizado'].copy()
            is_asc = True if sort_order == "asc" else False
            board_df = board_df.sort_values(by="order_date", ascending=is_asc)
            
            cards = []
            status_colors = {"Pendiente": "warning", "En Proceso": "info", "Listo": "primary"}

            for _, row in board_df.iterrows():
                color = status_colors.get(row['status'], "secondary")
                date_str = row['order_date'].strftime('%Y-%m-%d') if pd.notna(row['order_date']) else "-"
                
                cards.append(dbc.Col(
                    html.Div([
                        dbc.Card([
                            dbc.CardBody([
                                dbc.Badge(row['status'], color=color, className="mb-2 float-end"),
                                html.H5(row['customer_name'], className="card-title fw-bold text-truncate"),
                                html.H6(row['product_name'], className="card-subtitle mb-3 text-muted text-truncate"),
                                html.Small([html.I(className="fas fa-calendar-alt me-2"), date_str], className="d-block mb-1"),
                                html.Small([html.I(className="fas fa-box me-2"), f"Cant: {row['quantity']}"], className="d-block")
                            ], className="p-3")
                        ], class_name="h-100 pos-card border-light hover-lift")
                    ], id={'type': 'order-card', 'index': int(row['order_id'])}, n_clicks=0, style={"cursor": "pointer"}),
                    xs=12, sm=6, md=4, lg=3, className="mb-4"
                ))
            cards_layout = dbc.Row(cards) if cards else html.Div("No hay pedidos activos.", className="text-center text-muted mt-5")

        # 5. LÓGICA DEL HISTORIAL (TABLA)
        table_data = []
        if tab == "sub-tab-history" and not orders_df.empty:
            df_hist = orders_df.copy()
            df_hist['fecha_fmt'] = df_hist['order_date'].dt.strftime('%Y-%m-%d')
            df_hist['editar'] = "✏️"
            df_hist['eliminar'] = "🗑️"
            df_hist['id'] = df_hist['order_id']
            table_data = df_hist.to_dict('records')

        # RETORNO DE LOS 9 VALORES
        return (
            cards_layout,    # 1. orders-grid-container
            table_data,      # 2. orders-history-table
            prod_opts,       # 3. order-product-dropdown
            price_map,       # 4. order-product-prices-store
            chan_opts,       # 5. payment-channel-dropdown
            str(c_pend),     # 6. count-pendiente
            str(c_proc),     # 7. count-proceso
            str(c_list),     # 8. count-listo
            str(c_entr)      # 9. count-entregado
        )

    
    
    # 2. ABRIR MODAL PEDIDO (DESDE CARDS, TABLA O NUEVO)
    @app.callback(
        Output("order-modal", "is_open"),
        Output("order-modal-title", "children"),
        Output("store-order-id-to-edit", "data"),
        # CAMBIO: Output al dropdown de clientes y sus opciones
        Output("order-customer-dropdown", "value"),
        Output("order-customer-dropdown", "options"),
        
        Output("order-product-dropdown", "value"),
        Output("order-qty-input", "value"),
        Output("order-date-picker", "date"),
        Output("order-status-select", "value"),
        Output("order-extra-input", "value"),
        Output("order-notes-input", "value"),
        Output("btn-delete-order", "style"),
        Output("btn-open-payment-modal", "style"),
        Output("order-delete-modal", "is_open"), # Para abrir el de borrar desde tabla
        Output("store-order-id-to-delete", "data"),
        Output("orders-history-table", "active_cell"),

        [Input("btn-new-order", "n_clicks"),
         Input({'type': 'order-card', 'index': ALL}, 'n_clicks'),
         Input("orders-history-table", "active_cell"), # Click en tabla
         Input("btn-cancel-order", "n_clicks"),
         Input("btn-cancel-del-order", "n_clicks")],
        [State("orders-history-table", "derived_virtual_data"),
         State("store-order-id-to-edit", "data")], 
        prevent_initial_call=True
    )
    def toggle_modals(n_new, n_card, active_cell, n_cancel_edit, n_cancel_del, table_data, current_edit_id):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig_id = ctx.triggered[0]['prop_id'].split('.')[0]
        uid = int(current_user.id)
        
        df_cli = get_clients(uid)
        client_opts = [{'label': r['name'], 'value': r['name']} for _, r in df_cli.iterrows()]

        # AHORA SON 16 VALORES (Se agregó active_cell como None al final)
        defaults = (False, "", None, "", client_opts, None, 1, date.today(), "Pendiente", 0, "", {}, {}, False, None, None)

        if trig_id == "btn-cancel-order" or trig_id == "btn-cancel-del-order":
            return defaults

        if trig_id == "btn-new-order":
            # 16 valores
            return (True, "Nuevo Pedido", None, None, client_opts, None, 1, date.today(), "Pendiente", 0, "", {"display": "none"}, {"display": "none"}, False, None, None)

        if "order-card" in trig_id:
            if not ctx.triggered[0]['value']: raise PreventUpdate
            import json
            oid = json.loads(trig_id)['index']
            df = get_orders(uid)
            row = df[df['order_id'] == oid].iloc[0]
            d_val = row['order_date'].date() if pd.notna(row['order_date']) else date.today()
            
            # 16 valores
            return (True, f"Editar Pedido", oid, row['customer_name'], client_opts, int(row['product_id']), row['quantity'], d_val, 
                row['status'], row['extra_charge'], row['notes'], {"display": "block"}, {"display": "block"}, False, None, None)

        if trig_id == "orders-history-table" and active_cell:
            col_id = active_cell['column_id']
            row_id = active_cell['row_id']
            row = next((r for r in table_data if r['id'] == row_id), None)
            if not row: raise PreventUpdate

            if col_id == "editar":
                try: d_val = datetime.strptime(row['fecha_fmt'], '%Y-%m-%d').date()
                except: d_val = date.today()

                # 16 valores
                return (True, f"Editar Pedido #{row_id}", row_id, row['customer_name'], client_opts, int(row['product_id']), row['quantity'], d_val,
                        row['status'], row['extra_charge'], row['notes'], {"display": "block"}, {"display": "block"}, False, None, None)
            
            elif col_id == "eliminar":
                # 16 valores
                return (False, no_update, no_update, no_update, client_opts, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, True, row_id, None)

        raise PreventUpdate

    # 3. GUARDAR PEDIDO
# --- En pedidos.py -> register_callbacks() ---

# --- En pedidos.py -> register_callbacks() ---

# --- EN pedidos.py -> register_callbacks() ---

    @app.callback(
        [Output("order-modal", "is_open", allow_duplicate=True),
        Output("order-alert", "children"),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("btn-save-order", "disabled")],
        Input("btn-save-order", "n_clicks"),
        [State("order-customer-dropdown", "value"),
        State("order-product-dropdown", "value"),
        State("order-qty-input", "value"),
        State("order-date-picker", "date"),
        State("order-status-select", "value"),
        State("order-extra-input", "value"),
        State("order-notes-input", "value"),
        State("store-order-id-to-edit", "data")],
        prevent_initial_call=True
    )
    def save_order(n, cust, pid, qty, date_val, status, extra, notes, order_id):
        if not n: 
            raise PreventUpdate
        
        # Validaciones básicas de campos vacíos
        if not cust or not pid or not qty or not date_val:
            return True, dbc.Alert("Faltan campos obligatorios", color="danger"), no_update, no_update, False

        uid = int(current_user.id)
        
        # 1. CONSULTAR STOCK ACTUAL
        stock_actual = get_product_stock_level(pid)
        sin_stock = (stock_actual < int(qty))

        # 2. VALIDACIÓN SEGÚN ESTADO
        if status == "Listo" and sin_stock:
            # BLOQUEO: No puede estar listo si no hay producto físico
            mensaje = f"No puedes marcar como 'Listo' sin stock suficiente. (Disponible: {stock_actual})"
            return True, dbc.Alert(mensaje, color="danger", className="fw-bold"), no_update, no_update, False

        # 3. PREPARAR GUARDADO
        final_datetime = f"{date_val} 00:00:00"
        data = {
            "customer_name": cust, "product_id": pid, "quantity": int(qty),
            "order_date": final_datetime, "status": status,
            "extra_charge": float(extra or 0), "notes": notes
        }

        try:
            if order_id:
                success, msg = update_order(order_id, data, uid)
            else:
                success, msg = add_order(data, uid)

            if success:
                # Si se guardó pero no hay stock, preparamos un aviso visual
                aviso_visual = None
                if sin_stock:
                    aviso_texto = f"⚠️ Pedido guardado, pero recuerda: ¡No tienes stock suficiente de este producto! (Disponibles: {stock_actual})"
                    aviso_visual = show_msg(aviso_texto, "warning")
                else:
                    aviso_visual = show_msg(msg, "success")

                return False, None, {'type': 'orders_update', 'ts': time.time()}, aviso_visual, False
            else:
                return True, dbc.Alert(msg, color="danger"), no_update, no_update, False

        except Exception as e:
            return True, dbc.Alert(f"Error: {e}", color="danger"), no_update, no_update, False
    # --- CALLBACK: GESTIÓN DE CLIENTE RÁPIDO ---
    # --- CALLBACK: GESTIÓN DE CLIENTE RÁPIDO (MODIFICADO) ---
    @app.callback(
        Output("modal-quick-order-client", "is_open"),
        Output("order-customer-dropdown", "options", allow_duplicate=True),
        Output("order-customer-dropdown", "value", allow_duplicate=True),
        Output("quick-order-client-name", "value"),
        # ELIMINADO: Output("quick-order-client-phone", "value"), 
        Output("btn-save-quick-order-client", "disabled"), 
        
        [Input("btn-open-quick-order-client", "n_clicks"),
         Input("btn-cancel-quick-order-client", "n_clicks"),
         Input("btn-save-quick-order-client", "n_clicks")],
         
        [State("modal-quick-order-client", "is_open"),
         State("quick-order-client-name", "value")],
         # ELIMINADO: State("quick-order-client-phone", "value")
         
        prevent_initial_call=True
    )
    def manage_quick_order_client(n_open, n_canc, n_save, is_open, name): # Eliminado argumento 'phone'
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)
        
        # Abrir
        if "btn-open-quick-order-client" in trig:
            # Return: Open=True, Opts=NoUpd, Val=NoUpd, Name="", Btn=False
            return True, no_update, no_update, "", False
            
        # Cancelar
        if "btn-cancel-quick-order-client" in trig:
            # Return: Open=False, Opts=NoUpd, Val=NoUpd, Name="", Btn=False
            return False, no_update, no_update, "", False
            
        # Guardar
        if "btn-save-quick-order-client" in trig and name:
            # Pasamos teléfono vacío porque ya no lo pedimos
            data = {"name": name, "phone": "", "notes": "Creado desde Pedidos"}
            add_client(data, uid)
            
            # Recargar y seleccionar
            df_cli = get_clients(uid)
            new_opts = [{'label': r['name'], 'value': r['name']} for _, r in df_cli.iterrows()]
            
            # Devolvemos: Cerrar modal, Nuevas opciones, Valor seleccionado, Limpiar input nombre, Botón enabled
            return False, new_opts, name, "", False
            
        # Si guardó sin nombre
        return True, no_update, no_update, no_update, False
    # 4. BORRAR UNICO Y BORRAR MASIVO
    
    # 4.1 Preparar borrado desde editar
    @app.callback(
        Output("order-delete-modal", "is_open", allow_duplicate=True),
        Output("store-order-id-to-delete", "data", allow_duplicate=True),
        Input("btn-delete-order", "n_clicks"), 
        State("store-order-id-to-edit", "data"),
        prevent_initial_call=True
    )
    def open_del_from_edit(n, oid):
        if n: return True, oid
        raise PreventUpdate

    # 4.2 Confirmar Borrado Único
    @app.callback(
        Output("order-modal", "is_open", allow_duplicate=True),
        Output("order-delete-modal", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True), # Toast
        Output("btn-confirm-del-order", "disabled"),    # Loading
        
        Input("btn-confirm-del-order", "n_clicks"),
        State("store-order-id-to-delete", "data"),
        prevent_initial_call=True
    )
    def confirm_del(n, oid):
        if n and oid:
            try:
                delete_order(oid, int(current_user.id))
                new_sig = {'type': 'orders_update', 'ts': time.time()}
                return False, False, new_sig, show_msg("Pedido eliminado.", "success"), False
            except Exception as e:
                return no_update, True, no_update, show_msg(f"Error: {e}", "error"), False
        
        raise PreventUpdate

    # 4.3 Borrar Masivo
    @app.callback(
        Output('bulk-delete-orders-output', 'children'),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True), # Toast
        Output("btn-bulk-delete-orders", "disabled"),   # Loading
        
        Input('btn-bulk-delete-orders', 'n_clicks'),
        [State('orders-history-table', 'selected_row_ids'), State('store-data-signal', 'data')],
        prevent_initial_call=True
    )
    def bulk_del_orders(n, ids, sig):
        if not n: raise PreventUpdate
        
        if not ids: 
            return no_update, no_update, show_msg("Selecciona pedidos primero.", "warning"), False
            
        success, msg = delete_orders_bulk(ids, current_user.id)
        
        if success:
            new_sig = {'type': 'orders_update', 'ts': time.time()}
            return None, new_sig, show_msg(msg, "success"), False
        else:
            return dbc.Alert(msg, color="danger"), no_update, no_update, False

    # 5. DESCARGAR EXCEL
    @app.callback(
        Output("download-orders-excel", "data"),
        Output("btn-download-orders-excel", "disabled"), # Loading
        Input("btn-download-orders-excel", "n_clicks"),
        prevent_initial_call=True
    )
    def download_orders(n):
        if not n: raise PreventUpdate
        
        try:
            df = get_orders(current_user.id)
            if df.empty: 
                return no_update, False 
            
            df_out = df[['order_id', 'order_date', 'customer_name', 'product_name', 'quantity', 'extra_charge', 'status', 'notes']]
            df_out.columns = ['ID', 'Fecha', 'Cliente', 'Producto', 'Cantidad', 'Extra ($)', 'Estado', 'Notas']
            
            return dcc.send_data_frame(df_out.to_excel, "historial_pedidos.xlsx", index=False), False
            
        except Exception as e:
            print(f"Error excel: {e}")
            return no_update, False
    
    # 1. ABRIR MODAL DE PAGO DESDE EL DE EDICIÓN
    @app.callback(
        [Output("modal-payment-process", "is_open"),
        Output("order-modal", "is_open", allow_duplicate=True),
        Output("order-alert", "children", allow_duplicate=True)],
        [Input("btn-open-payment-modal", "n_clicks"),
        Input("btn-back-to-order", "n_clicks")],
        [State("order-product-dropdown", "value"),
         State("order-qty-input", "value")],
        prevent_initial_call=True
    )
    def switch_to_payment(n_open, n_back, pid, qty):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        
        if "btn-open-payment-modal" in trig:
            if not pid:
                return False, True, dbc.Alert("Selecciona un producto primero.", color="warning")
            
            stock_actual = get_product_stock_level(pid)
            if stock_actual < int(qty or 0):
                mensaje_bloqueo = f"❌ No se puede finalizar: Stock insuficiente (Disponible: {stock_actual})"
                return False, True, dbc.Alert(mensaje_bloqueo, color="danger", className="fw-bold")
            
            return True, False, None # Abre pago, cierra edición
        
        return False, True, None
    

    # --- CALLBACK ACTUALIZADO: ENVIAR DATOS FINANCIEROS COMPLETOS A BD ---
    @app.callback(
        [Output("modal-payment-process", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("btn-confirm-final-sale", "disabled")], # Loading
        Input("btn-confirm-final-sale", "n_clicks"),
        [State("store-order-id-to-edit", "data"),
        State("payment-channel-dropdown", "value"),
        State("order-final-discount", "value"),
        State("order-final-discount-type", "value"),
        State("order-final-surcharge", "value"),
        State("order-final-absorb", "value"),
        State("payment-method-final", "value"),
        State("payment-cash-received", "value"),
        State("payment-notes-extra", "value"),
        State("lbl-order-total-calc", "children")], # Subtotal base
        prevent_initial_call=True
    )
    def confirm_order_completion(n, order_id, channel_id, disc, d_type, surch, absorb, method, cash, notes, subtotal_str):
        if not n or not order_id: raise PreventUpdate
        
        if not channel_id:
            return no_update, no_update, show_msg("Selecciona un Canal de Venta", "warning"), False
        
        uid = int(current_user.id)
        
        try:
            # Cálculo del descuento exacto para enviar a la función de BD
            subtotal = float(subtotal_str.replace("$", "").replace(",", "").strip())
            disc_val = float(disc or 0)
            final_discount_amt = (subtotal * (disc_val / 100)) if d_type == 'percent' else disc_val

            # Preparamos el payload con la nueva lógica financiera
            payment_payload = {
                "channel_id": channel_id,
                "discount_amount": final_discount_amt,
                "surcharge_pct": float(surch or 0),
                "absorb_fees": absorb,
                "payment_method": method,
                "cash_received": float(cash or 0),
                "notes": notes
            }
            
            # Ejecutar la conversión en database.py
            success, msg = convert_order_to_sale(order_id, uid, payment_data=payment_payload)
            
            if success:
                new_sig = {'type': 'order_finalized', 'ts': time.time()}
                return False, new_sig, show_msg(msg, "success"), False
            else:
                return no_update, no_update, show_msg(msg, "error"), False
                
        except Exception as e:
            return no_update, no_update, show_msg(f"Error: {str(e)}", "danger"), False
        

    # --- NUEVO CALLBACK: CÁLCULOS MATEMÁTICOS EN EL PAGO DEL PEDIDO ---
    @app.callback(
        [Output("payment-total-display", "children"),
         Output("payment-change-display", "children"),
         Output("payment-collapse-cash", "is_open"),
         Output("order-channel-fee-info", "children")],
        [Input("modal-payment-process", "is_open"),
         Input("order-final-discount", "value"),
         Input("order-final-discount-type", "value"),
         Input("order-final-surcharge", "value"),
         Input("order-final-absorb", "value"),
         Input("payment-method-final", "value"),
         Input("payment-cash-received", "value")],
        [State("lbl-order-total-calc", "children"),
         State("payment-channel-dropdown", "value")]
    )
    def update_order_checkout_math(is_open, disc, d_type, surch, absorb, method, cash, subtotal_str, chan_id):
        if not is_open: raise PreventUpdate
        try:
            # Subtotal Base
            subtotal = float(subtotal_str.replace("$", "").replace(",", "").strip())
            
            # Descuento
            disc_val = float(disc or 0)
            disc_amt = (subtotal * (disc_val / 100)) if d_type == 'percent' else disc_val
            base_after_disc = max(0, subtotal - disc_amt)
            
            # Recargo de Pago (%)
            surch_pct = float(surch or 0) / 100
            surch_amt = base_after_disc * surch_pct
            
            # Total que paga el cliente
            total_final = base_after_disc if absorb else (base_after_disc + surch_amt)
            
            # Cambio
            is_cash = (method == "Efectivo")
            change = max(0, float(cash or 0) - total_final) if is_cash else 0
            
            # Info de visibilidad
            status_txt = "Absorbido (Gasto)" if absorb else "Cobrado al cliente"
            chan_msg = f"Base: ${base_after_disc:,.2f} | Dcto: -${disc_amt:,.2f}"
            if surch_amt > 0:
                chan_msg += f" | Recargo: ${surch_amt:,.2f} [{status_txt}]"

            return f"$ {total_final:,.2f}", f"$ {change:,.2f}", is_cash, chan_msg
        except:
            return "$ 0.00", "$ 0.00", True, ""