# materia_prima.py
from dash import dcc, html, callback_context, no_update
import dash_bootstrap_components as dbc
import dash
from dash.dependencies import Input, Output, State, ALL
from dash.exceptions import PreventUpdate
import pandas as pd
from flask_login import current_user
import plotly.graph_objects as go
import time

from app import app
from ui_helper import show_msg, STORE_ID  # <--- IMPORTANTE

from database import (
    load_raw_materials, add_raw_material, add_material_purchase,
    get_supplier_options, delete_raw_material, update_raw_material, add_supplier
)

def get_layout():
    # 1. Primero calculamos las opciones (fuera del layout)
    try:
        user_id = int(current_user.id) if current_user.is_authenticated else None
        supplier_opts = get_supplier_options(user_id) if user_id else []
    except Exception as e:
        print(f"Error cargando opciones MP: {e}")
        supplier_opts = []

    # 2. El return debe contener TODOS los componentes en una sola estructura
    return dbc.Container([
        # --- NUEVOS COMPONENTES DE CONTROL (Movidos aquí adentro) ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Insumo Gratuito", className="bg-info text-white"),
            dbc.ModalBody([
                html.P("Has ingresado un costo total de $0.00.", className="fw-bold"),
                html.P("¿Confirmas que este insumo es un regalo o no tuvo costo de adquisición?"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Corregir", id="btn-cancel-zero-cost", color="secondary", size="sm"),
                dcc.Loading(
                    dbc.Button("Sí, es Gratis", id="btn-confirm-zero-cost", color="info", size="sm", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-confirm-zero-cost", centered=True, is_open=False), # Importante inicializar is_open=False
        
        dcc.Store(id='store-temp-material-data'),
        dcc.Store(id='store-zero-cost-type'),

        # --- TUS STORES DE CONTROL ORIGINALES ---
        dcc.Store(id='store-material-id-detail'),   
        dcc.Store(id='store-material-id-edit'),     
        dcc.Store(id='store-material-id-purchase'), 
        dcc.Store(id='store-material-snapshot'),

        # ==============================================================================
        # SECCIÓN 1: DASHBOARD DE INVERSIÓN
        # ==============================================================================
        dbc.Row([
            # KPI: Total Invertido
            dbc.Col(dbc.Card([
                dbc.CardHeader("Capital en Materia Prima", className="fw-bold text-center small pos-card-header-dark"), 
                dbc.CardBody([
                    html.H2(id="kpi-total-inv-mp", className="text-center text-success fw-bold display-6 mb-0 mt-2"),
                    html.Small("Valoración total de insumos", className="text-muted text-center d-block mb-2")
                ], className="d-flex flex-column justify-content-center h-100")
            ], className="pos-card h-100"), xs=12, lg=4, className="mb-3 mb-lg-0"),
            
            # GRÁFICA: Inversión por Insumo
            dbc.Col(dbc.Card([
                dbc.CardBody(
                    dcc.Graph(
                        id="chart-inv-mp", 
                        config={'displayModeBar': False, 'responsive': True},
                        style={"height": "100%", "minHeight": "250px"}
                    ), 
                    className="p-2 h-100"
                )
            ], className="pos-card h-100"), xs=12, lg=8),
        ], className="mb-4"),

        # ==============================================================================
        # SECCIÓN 2: BARRA DE HERRAMIENTAS
        # ==============================================================================
        dbc.Row([
            dbc.Col(html.H4("Inventario de Insumos", className="m-0 text-secondary"), width="auto"),
            dbc.Col(dbc.Button(
                [html.I(className="fas fa-plus me-2"), "Nuevo Insumo"], 
                id="open-add-material-modal", className="btn-glow-success fw-bold"
            ), width="auto", className="ms-auto"),
        ], className="align-items-center mb-3"),
        
        # ==============================================================================
        # SECCIÓN 3: GRID Y FILTROS
        # ==============================================================================
        dbc.Card([
            dbc.CardBody([
                dbc.Row([
                    dbc.Col(dbc.InputGroup([
                        dbc.InputGroupText(html.I(className="fas fa-search"), className="bg-transparent border-end-0"), 
                        dbc.Input(id="material-search-input", placeholder="Buscar insumo...", type="text", className="modern-input border-start-0 ps-0")
                    ]), xs=12, md=4, className="mb-2 mb-md-0"),
                    
                    dbc.Col(dbc.Select(
                        id="material-sort-select", 
                        options=[
                            {"label": "Nombre (A-Z)", "value": "name_asc"},
                            {"label": "Stock (Bajo-Alto)", "value": "stock_asc"},
                            {"label": "Costo (Alto-Bajo)", "value": "cost_desc"}
                        ], value="name_asc", className="modern-input"
                    ), xs=12, md=3),
                ], className="g-2 mb-3"),

                html.Div(id="material-alert"),
                
                dcc.Loading(
                    html.Div(id='materials-grid-container', className="row g-3"),
                    type="dot", color="#0d6efd"
                )
            ])
        ], className="pos-card mb-5"),


        # ==============================================================================
        # MODALES
        # ==============================================================================

        # --- MODAL: PROVEEDOR RÁPIDO ---
        dbc.Modal([
            dbc.ModalHeader("Nuevo Proveedor Rápido"),
            dbc.ModalBody([
                dbc.Label("Nombre Empresa/Proveedor *"),
                dbc.Input(id="quick-supp-name", placeholder="Ej: Distribuidora X", className="mb-2"),
                dbc.Label("Contacto (Opcional)"),
                dbc.Input(id="quick-supp-contact", placeholder="Nombre del vendedor", className="mb-2"),
                dbc.Label("Teléfono (Opcional)"),
                dbc.Input(id="quick-supp-phone", placeholder="Teléfono"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-quick-supp", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar y Usar", id="btn-save-quick-supp", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-quick-supplier", is_open=False, centered=True, zIndex=1060),

        # --- MODAL 1: CREAR NUEVO INSUMO ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Nuevo Insumo", className="fs-5"), close_button=True, className="py-2"),
            dbc.ModalBody([
                html.Div(id="add-material-alert"),
                
                dbc.Row([
                    dbc.Col([
                        dbc.Label("Nombre Insumo", className="small mb-0 fw-bold"),
                        dbc.Input(id="new-material-name", size="sm")
                    ], width=8),
                    dbc.Col([
                        dbc.Label("Unidad", className="small mb-0"),
                        dbc.Select(id="new-material-unit", options=[
                            {'label': 'Unidades (u)', 'value': 'u'},
                            {'label': 'Gramos (g)', 'value': 'g'},
                            {'label': 'Kilos (kg)', 'value': 'kg'},
                            {'label': 'Litros (L)', 'value': 'L'},
                            {'label': 'Mililitros (ml)', 'value': 'ml'},
                            {'label': 'Libras (lb)', 'value': 'lb'},
                            {'label': 'Onzas (oz)', 'value': 'oz'},
                        ], value='u', size="sm")
                    ], width=4),
                ], className="mb-2 g-2"),

                dbc.Row([
                    dbc.Col([
                        dbc.Label("Stock Inicial", className="small mb-0"),
                        dbc.Input(id="new-material-stock", type="number", min=0, placeholder=0, size="sm")
                    ], width=4),
                    dbc.Col([
                        dbc.Label("Costo Total de Compra", className="small mb-0 fw-bold text-success"),
                        dbc.Input(id="new-material-total-cost", type="number", min=0, step=0.01, placeholder="0.00", size="sm"),
                        dbc.FormText("El sistema calculará el promedio.", className="small fst-italic", style={"fontSize": "0.7rem"})
                    ], width=4),
                    dbc.Col([
                        dbc.Label("Alerta Mínima", className="small mb-0"),
                        dbc.Input(id="new-material-alert", type="number", min=0, placeholder=10, size="sm")
                    ], width=4),
                ], className="mb-2 g-2"),

                # --- SECCIÓN PROVEEDOR CON BOTÓN '+' ---
                dbc.Label("Proveedor Principal", className="small mb-0"),
                dbc.Row([
                    dbc.Col(dcc.Dropdown(id="new-material-supplier", options=supplier_opts, placeholder="Seleccionar...", style={'fontSize': '0.9rem'}), className="pe-1"),
                    dbc.Col(dbc.Button("+", id="btn-open-quick-supplier", color="outline-primary", size="sm", className="fw-bold d-flex align-items-center justify-content-center", style={"height": "36px", "width": "40px", "fontSize": "1.5rem", "paddingBottom": "5px"}), width="auto", className="ps-0")
                ], className="g-0 align-items-center"),

            ], className="py-2"),
            dbc.ModalFooter([
                dcc.Loading(
                    dbc.Button("Guardar", id="btn-save-new-material", color="primary", size="sm"),
                    type="circle"
                )
            ], className="py-1 bg-light")
        ], id="add-material-modal", size="lg", centered=True, backdrop="static"),

        # ==============================================================================
        # MODAL 2: DETALLE + REGISTRAR COMPRA (Añadir Stock)
        # ==============================================================================
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle(id="detail-mat-title", className="fs-5"), close_button=True, className="py-2"),
            
            dbc.ModalBody(id="detail-mat-body", style={"maxHeight": "60vh", "overflowY": "auto"}, children=[
                # 1. INFORMACIÓN ESTÁTICA
                dbc.Row([
                    dbc.Col([
                        html.Small("Proveedor Actual", className="text-muted"), 
                        html.H6(id="detail-mat-supplier", className="fw-bold")
                    ], xs=6, md=3),
                    dbc.Col([
                        html.Small("Total Invertido", className="text-muted"), 
                        html.H4(id="detail-mat-total-inv", className="text-success fw-bold")
                    ], xs=6, md=3),
                    dbc.Col([
                        html.Small("Stock Actual", className="text-muted"), 
                        html.H4(id="detail-mat-stock", className="text-primary fw-bold")
                    ], xs=6, md=3),
                    dbc.Col([
                        html.Small("Unidad Medida", className="text-muted"), 
                        html.H6(id="detail-mat-unit", className="fw-bold")
                    ], xs=6, md=3),
                ], className="mb-3"),

                dbc.Row([
                    dbc.Col([
                        html.Small("Costo Promedio", className="text-muted"), 
                        html.H6(id="detail-mat-cost", className="text-dark fw-bold")
                    ], xs=6, md=3),
                    dbc.Col([
                        html.Small("Alerta Stock Bajo", className="text-muted text-danger"), 
                        html.H6(id="detail-mat-threshold", className="fw-bold text-danger")
                    ], xs=6, md=3),
                ], className="mb-3"),

                html.Hr(),

                # 2. FORMULARIO DE COMPRA (Añadir Stock)
                html.H6("📈 Registrar Nueva Compra (Añadir Stock)", className="mb-3"),
                
                dbc.Alert(id="detail-purchase-alert", is_open=False, duration=4000, className="mb-3"),

                dbc.Row(className="g-3 mb-3", children=[
                    dbc.Col(
                        dbc.InputGroup([
                            dbc.InputGroupText("Cantidad"),
                            dbc.Input(id="detail-buy-qty", type="number", min=0.000001, step="any", placeholder="Ej: 10.5")
                        ]), xs=12, md=6
                    ),
                    dbc.Col(
                        dbc.InputGroup([
                            dbc.InputGroupText("Costo Total ($)"),
                            dbc.Input(id="detail-buy-cost", type="number", min=0.01, step="0.01", placeholder="Ej: 50.00")
                        ]), xs=12, md=6
                    ),
                ]),
                
                dbc.Label("Proveedor (Opcional)"),
                dcc.Dropdown(
                    id="detail-buy-supplier", 
                    options=supplier_opts, 
                    placeholder="Seleccionar proveedor de la compra..."
                ),

                dbc.Label("Notas de la Compra (Opcional)", className="mt-3"),
                dbc.Textarea(id="detail-buy-notes", placeholder="Ej: Factura #1234, recibida por Juan..."),

                dcc.Loading(
                    dbc.Button(
                        "Confirmar Compra y Añadir Stock", 
                        id="btn-confirm-purchase-detail", 
                        color="primary", 
                        className="w-100 mt-3"
                    ),
                    type="circle"
                )
            ]), 
            
            # --- FOOTER DEL MODAL ---
            dbc.ModalFooter([
                # Botones de Acción
                dbc.Button("Editar", id={"type": "open-edit-mat-btn-dynamic", "index": "detail"}, color="warning", className="me-auto"), 
                
                # Botones de Mantenimiento (Merma) y Eliminación
                dbc.Button("Reportar Merma", id="open-waste-mat-btn", color="dark", size="sm", className="me-2", outline=True),
                dbc.Button("Eliminar", id={"type": "open-delete-mat-btn-dynamic", "index": "detail"}, color="danger"), 
                
                # Botón de Cierre
                dbc.Button("Cerrar", id="close-detail-mat", color="secondary", className="ms-auto")
            ])
        ], id="material-detail-modal", is_open=False, size="lg", centered=True),

        # --- MODAL MERMA / DESCARTE (Para Insumos) ---
        dbc.Modal([
            dbc.ModalHeader("Reportar Merma / Descarte de Insumo", className="bg-danger text-white"),
            dbc.ModalBody([
                html.P("Esta acción restará el stock del insumo y registrará su costo como pérdida.", className="fw-bold small"),
                
                dbc.Label("Cantidad a Descartar"),
                dbc.Input(id="mat-waste-qty-input", type="number", min=0.000001, step="any", className="mb-2"), 
                
                dbc.Label("Razón / Motivo"),
                dbc.InputGroup([
                    dcc.Dropdown(id="mat-waste-reason-dropdown", placeholder="Seleccionar razón...", style={'flex': 1}),
                    dbc.Button(html.I(className="fas fa-plus"), id="mat-open-add-waste-reason", color="secondary", outline=True)
                ], className="mb-2"),

                dbc.Label("Notas Adicionales (Opcional)"),
                dbc.Textarea(id="mat-waste-notes-input", placeholder="Ej: Vencimiento en bodega...", size="sm"),
                
                html.Div(id="mat-waste-alert", className="mt-2")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="mat-close-waste-modal", color="secondary"),
                dcc.Loading(
                    dbc.Button("Confirmar Pérdida", id="mat-confirm-waste-button", color="danger"),
                    type="circle"
                )
            ])
        ], id="mat-waste-modal", centered=True),

        # --- MODAL NUEVA RAZÓN DE MERMA (Para Insumos) ---
        dbc.Modal([
            dbc.ModalHeader("Nueva Razón de Merma", close_button=True),
            dbc.ModalBody([
                dbc.Input(id="mat-new-waste-reason-name", placeholder="Ej: Robo, Degustación..."),
                html.Div(id="mat-new-waste-reason-alert", className="mt-2")
            ]),
            dbc.ModalFooter(
                dcc.Loading(
                    dbc.Button("Guardar", id="mat-save-new-waste-reason", color="dark", size="sm"),
                    type="circle"
                )
            )
        ], id="mat-add-waste-reason-modal", size="sm", centered=True, zIndex=1090),

        # --- MODAL 3: EDITAR INSUMO (CORRECCIÓN MANUAL) ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Editar / Corregir Insumo", className="fs-5"), close_button=True, className="py-2 bg-warning text-dark"),
            dbc.ModalBody([
                html.Div(id="edit-material-alert"),
                html.P("⚠️ Utiliza esto solo para corregir errores de dedo. Para añadir mercancía real, usa 'Registrar Compra'.", className="small text-muted mb-3 bg-light p-2 rounded border"),
                
                dbc.Row([
                    dbc.Col([
                        dbc.Label("Nombre Insumo", className="small mb-0 fw-bold"),
                        dbc.Input(id="edit-material-name", size="sm")
                    ], width=8),
                    dbc.Col([
                        dbc.Label("Unidad", className="small mb-0"),
                        dbc.Select(id="edit-material-unit", options=[
                            {'label': 'Unidades (u)', 'value': 'u'},
                            {'label': 'Gramos (g)', 'value': 'g'},
                            {'label': 'Kilos (kg)', 'value': 'kg'},
                            {'label': 'Litros (L)', 'value': 'L'},
                            {'label': 'Libras (lb)', 'value': 'lb'},
                            {'label': 'Onzas (oz)', 'value': 'oz'},
                        ], size="sm")
                    ], width=4),
                ], className="mb-2 g-2"),

                dbc.Row([
                    dbc.Col([
                        dbc.Label("Stock Actual (Corrección)", className="small mb-0"),
                        dbc.Input(id="edit-material-stock", type="number", min=0, step=0.01, size="sm")
                    ], width=4),
                    dbc.Col([
                        dbc.Label("Costo Promedio (Corrección)", className="small mb-0"),
                        dbc.Input(id="edit-material-cost", type="number", min=0, step=0.01, size="sm")
                    ], width=4),
                    dbc.Col([
                        dbc.Label("Alerta Mínima", className="small mb-0"),
                        dbc.Input(id="edit-material-alert", type="number", min=0, size="sm")
                    ], width=4),
                ], className="mb-2 g-2"),

                dbc.Label("Proveedor Principal", className="small mb-0"),
                dcc.Dropdown(id="edit-material-supplier", options=supplier_opts, style={'fontSize': '0.9rem'}),

            ], className="py-2"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-material", color="secondary", size="sm", className="me-auto"),
                dcc.Loading(
                    dbc.Button("Guardar Cambios", id="btn-save-edit-material", color="primary", size="sm"),
                    type="circle"
                )
            ], className="py-1 bg-light")
        ], id="edit-material-modal", size="lg", centered=True, backdrop="static"),


        # --- MODAL 4: CONFIRMAR BORRADO ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación", className="py-2"),
            dbc.ModalBody("¿Seguro que deseas eliminar este insumo?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-delete-mat", color="secondary", size="sm"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-delete-mat", color="danger", size="sm"),
                    type="circle"
                )
            ], className="py-1")
        ], id="material-delete-confirm-modal", centered=True, size="sm"),

    ], fluid=True, className="py-3 bg-light", style={"minHeight": "100vh"})


def register_callbacks(app):
    
    # 1. CARGA INICIAL GRID y DASHBOARD
    @app.callback(
        Output('store-material-snapshot', 'data'),
        Output('new-material-supplier', 'options'),
        Output('detail-buy-supplier', 'options'),
        Output('edit-material-supplier', 'options'),
        Output('kpi-total-inv-mp', 'children'),
        Output('chart-inv-mp', 'figure'),
        Input('store-data-signal', 'data')
    )
    def update_material_snapshot_and_kpis(signal):
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        
        df = load_raw_materials(uid)
        supp_opts = get_supplier_options(uid)
        
        snapshot_data = []
        total_investment = 0
        fig = go.Figure()

        if not df.empty:
            df['invested_amount'] = df['current_stock'] * df['average_cost']
            snapshot_data = df.to_dict('records')
            total_investment = df['invested_amount'].sum()
            
            df_chart = df.sort_values('invested_amount', ascending=False)
            
            fig.add_trace(go.Bar(
                x=df_chart['name'],
                y=df_chart['invested_amount'],
                marker_color='#0d6efd',
                opacity=0.8,
                name='Inversión ($)'
            ))
            
            fig.update_layout(
                title=dict(text="Top Inversión por Insumo", font=dict(size=14)),
                margin=dict(l=20, r=20, t=30, b=20),
                paper_bgcolor='rgba(0,0,0,0)',
                plot_bgcolor='rgba(0,0,0,0)',
                xaxis=dict(title="Monto ($)", gridcolor='#eee'),
                yaxis=dict(title=None),
                font=dict(size=11)
            )
        else:
            fig.update_layout(title="Sin datos", margin=dict(t=30, b=30))

        return snapshot_data, supp_opts, supp_opts, supp_opts, f"${total_investment:,.2f}", fig

    # 2. GRID FILTROS
    @app.callback(
        Output('materials-grid-container', 'children'),
        Input('store-material-snapshot', 'data'), 
        Input('material-search-input', 'value'), 
        Input('material-sort-select', 'value')
    )
    def update_material_grid_only(data, search, sort_val):
        if data is None: return []
        
        df = pd.DataFrame(data)
        if df.empty:
            return html.Div("No hay insumos registrados.", className="text-center text-muted mt-4 w-100")

        if search: 
            df = df[df['name'].str.contains(search, case=False, na=False)]
        
        if sort_val == 'stock_asc': 
            df = df.sort_values('current_stock')
        elif sort_val == 'cost_desc': 
            df = df.sort_values('average_cost', ascending=False)
        else: 
            df = df.sort_values('name')

        cards = []
        for _, r in df.iterrows():
            mid = int(r['material_id'])
            stock = float(r['current_stock'])
            alert = float(r['alert_threshold'])
            supplier = r['supplier_name'] if pd.notna(r['supplier_name']) else "Sin Prov."
            inv_total = float(r['invested_amount'])
            border_class = "danger" if stock <= alert else "light"
            
            card = dbc.Col(
                html.Div([
                    dbc.Card([
                        dbc.CardBody([
                            html.Div([
                                html.H6(r['name'], className="fw-bold mb-0 text-truncate"),
                                html.Small(supplier, className="text-muted small text-truncate")
                            ], className="mb-2"),
                            html.Div([
                                html.Span(f"{stock:g} {r['unit_measure']}", className=f"badge bg-{ 'danger' if stock<=alert else 'success' } me-2"),
                                html.Span(f"${r['average_cost']:,.2f}", className="badge bg-light text-dark border")
                            ]),
                            html.Div([
                                html.Small("Inv. Total: ", className="text-muted me-1", style={"fontSize": "0.75rem"}),
                                html.Strong(f"${inv_total:,.2f}", className="text-secondary", style={"fontSize": "0.85rem"})
                            ], className="border-top pt-2 mt-1")
                        ], className="p-3")
                    ], className=f"h-100 pos-card border-{border_class} product-card-hover hover-lift")
                ], id={'type': 'material-card', 'index': mid}, n_clicks=0, style={"cursor": "pointer", "transition": "0.4s"}, className="h-100"), 
                xs=12, sm=6, md=4, lg=3
            )
            cards.append(card)

        if not cards:
            return html.Div("No hay insumos que coincidan.", className="text-center text-muted mt-4 w-100")

        return cards
    
    # 3. TOGGLE MODAL NUEVO (Abrir y Resetear)
    @app.callback(
        Output("add-material-modal", "is_open"),
        Output("new-material-name", "value"),
        Output("new-material-unit", "value"),
        Output("new-material-stock", "value"),
        Output("new-material-total-cost", "value"),
        Output("new-material-alert", "value"),
        Output("new-material-supplier", "value"),
        Output("add-material-alert", "children", allow_duplicate=True),
        Input("open-add-material-modal", "n_clicks"),
        State("add-material-modal", "is_open"),
        prevent_initial_call=True
    )
    def toggle_add_modal(n_open, is_open):
        ctx = callback_context
        trig_id = ctx.triggered[0]['prop_id']
        
        if "open-add-material-modal" in trig_id:
            return True, "", "u", None, None, None, None, None
        raise PreventUpdate
    
    # 4. GUARDAR NUEVO INSUMO
    # --- En materia_prima.py -> register_callbacks() ---

# 1. Callback de "Pre-Guardado" (Valida si es 0)
# --- En materia_prima.py ---

    @app.callback(
        Output("modal-confirm-zero-cost", "is_open"),
        Output("store-temp-material-data", "data"),
        Output("store-zero-cost-type", "data"),  # <--- AGREGAR ESTE OUTPUT
        Output("add-material-alert", "children", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output("add-material-modal", "is_open", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("btn-save-new-material", "disabled"),
        Input("btn-save-new-material", "n_clicks"),
        [State("new-material-name", "value"), 
        State("new-material-unit", "value"),
        State("new-material-stock", "value"), 
        State("new-material-total-cost", "value"),
        State("new-material-alert", "value"), 
        State("new-material-supplier", "value")],
        prevent_initial_call=True
    )
    def pre_save_material(n, name, unit, stock, total_cost, alert, supplier):
        if not n: raise PreventUpdate
        if not name: 
            return False, no_update, no_update, dbc.Alert("Nombre requerido", color="danger", className="py-1 small"), no_update, True, no_update, False
        
        stock_val = float(stock or 0)
        total_val = float(total_cost or 0)
        
        data = {
            "name": name, "unit_measure": unit, 
            "current_stock": stock_val, "total_cost": total_val, 
            "alert_threshold": alert or 0, "supplier_id": supplier
        }

        # Si el costo es cero, abrimos modal y enviamos 'new' al Store
        if total_val == 0:
            # El orden del return debe coincidir con los Outputs:
            # 1:is_open, 2:temp_data, 3:op_type, 4:alert, 5:signal, 6:modal_add, 7:toast, 8:disabled
            return True, data, 'new', no_update, no_update, True, no_update, False

        # Si el costo es > 0, guardamos directo
        avg_cost = (total_val / stock_val) if stock_val > 0 else 0
        db_data = {**data, "average_cost": avg_cost}
        del db_data["total_cost"] 
        
        success, msg = add_raw_material(db_data, current_user.id)
        if success:
            return False, None, None, None, {'type': 'inventory_update', 'ts': time.time()}, False, show_msg(f"Insumo '{name}' guardado.", "success"), False
        
        return False, None, None, dbc.Alert(msg, color="danger", className="py-1 small"), no_update, True, no_update, False

    # 2. Callback de "Confirmación Final" (Desde el modal de costo 0)
    # --- En materia_prima.py -> register_callbacks() ---

    @app.callback(
        Output("modal-confirm-zero-cost", "is_open", allow_duplicate=True),
        Output("add-material-modal", "is_open", allow_duplicate=True),
        Output("material-detail-modal", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("btn-confirm-zero-cost", "disabled"),
        Input("btn-confirm-zero-cost", "n_clicks"),
        [State("store-temp-material-data", "data"),
        State("store-zero-cost-type", "data")],
        prevent_initial_call=True
    )
    def confirm_zero_cost_final(n, data, op_type):
        if not n or not data: raise PreventUpdate
        
        success = False
        msg = ""
        
        # IMPORTANTE: Si es 'new', usamos add_raw_material (no requiere material_id)
        if op_type == 'new':
            db_data = {**data, "average_cost": 0}
            if "total_cost" in db_data: del db_data["total_cost"]
            success, msg = add_raw_material(db_data, current_user.id)
        else:
            # Si es 'purchase', usamos add_material_purchase (requiere material_id)
            success, msg = add_material_purchase(data, current_user.id)

        if success:
            new_sig = {'type': 'inventory_update', 'ts': time.time()}
            return False, False, False, new_sig, show_msg("Operación exitosa (Costo $0)", "success"), False
        
        return True, True, True, no_update, show_msg(f"Error: {msg}", "error"), False

    # 3. Callback para cerrar el modal de confirmación si quiere corregir
    @app.callback(
        Output("modal-confirm-zero-cost", "is_open", allow_duplicate=True),
        Input("btn-cancel-zero-cost", "n_clicks"),
        prevent_initial_call=True
    )
    def cancel_zero_cost(n):
        return False
    
    # 5. ABRIR DETALLE
    @app.callback(
        Output("material-detail-modal", "is_open"),
        Output("detail-mat-title", "children"),
        Output("store-material-id-detail", "data"),
        Output("detail-mat-supplier", "children"),
        Output("detail-mat-stock", "children"),
        Output("detail-mat-cost", "children"),
        Output("detail-mat-unit", "children"),
        Output("detail-mat-total-inv", "children"),
        Output("detail-buy-qty", "value"),
        Output("detail-buy-cost", "value"),
        Output("detail-buy-notes", "value"),
        Output("detail-purchase-alert", "children"),
        [Input({'type': 'material-card', 'index': ALL}, 'n_clicks'),
         Input("close-detail-mat", "n_clicks")],
        prevent_initial_call=True
    )
    def open_material_detail(n_cards, n_close):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        
        if "close-detail" in trig: 
            return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, ""

        if "material-card" in trig:
            if not ctx.triggered[0]['value']: raise PreventUpdate
            import json
            mid = json.loads(trig.split('.')[0])['index']
            uid = int(current_user.id)
            
            df = load_raw_materials(uid)
            row = df[df['material_id'] == mid].iloc[0]
            
            supp = row['supplier_name'] if pd.notna(row['supplier_name']) else "No asignado"
            curr = float(row['current_stock'])
            avg = float(row['average_cost'])
            total_inv = curr * avg

            return (True, row['name'], mid, supp, f"{curr:g}", f"${avg:,.2f}", row['unit_measure'], f"${total_inv:,.2f}", None, None, "", "")
        
        raise PreventUpdate

    # 6. REGISTRAR COMPRA (Añadir Stock)
    # --- En materia_prima.py -> register_callbacks() ---

    @app.callback(
        Output("modal-confirm-zero-cost", "is_open", allow_duplicate=True),
        Output("store-temp-material-data", "data", allow_duplicate=True),
        Output("store-zero-cost-type", "data", allow_duplicate=True), 
        Output("detail-purchase-alert", "children", allow_duplicate=True),
        Output("btn-confirm-purchase-detail", "disabled"),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("material-detail-modal", "is_open", allow_duplicate=True),
        Input("btn-confirm-purchase-detail", "n_clicks"),
        [State("store-material-id-detail", "data"),
        State("detail-buy-qty", "value"),
        State("detail-buy-cost", "value"),
        State("detail-buy-supplier", "value"),
        State("detail-buy-notes", "value")],
        prevent_initial_call=True
    )
    def pre_save_purchase_existing(n, mid, qty, total_cost, supp_id, notes):
        if not n: raise PreventUpdate
        
        # Validaciones básicas
        if not qty or float(qty) <= 0: 
            return False, no_update, no_update, dbc.Alert("Cantidad inválida", color="warning", className="py-1 small"), False, no_update, no_update, no_update
        
        cost_val = float(total_cost or 0)
        data = {
            "material_id": mid, "quantity_purchased": qty, "total_cost": cost_val,
            "supplier_id": supp_id, "notes": notes, "purchase_date": pd.Timestamp.now().isoformat()
        }

        # Si el costo es cero, abrimos el modal de confirmación
        if cost_val == 0:
            return True, data, 'purchase', no_update, False, no_update, no_update, no_update

        # Si el costo es mayor a cero, ejecutamos la compra directamente
        success, msg = add_material_purchase(data, current_user.id)
        if success:
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return False, None, None, None, False, new_signal, show_msg("Compra registrada con éxito.", "success"), False
        else:
            return False, None, None, dbc.Alert(msg, color="danger", className="py-1 small"), False, no_update, no_update, no_update
    
    # 7. ABRIR EDICIÓN
    @app.callback(
        Output("edit-material-modal", "is_open"),
        Output("store-material-id-edit", "data"),
        Output("edit-material-name", "value"),
        Output("edit-material-unit", "value"),
        Output("edit-material-stock", "value"),
        Output("edit-material-cost", "value"),
        Output("edit-material-alert", "value"),
        Output("edit-material-supplier", "value"),
        Output("material-detail-modal", "is_open", allow_duplicate=True),
        Input({"type": "open-edit-mat-btn-dynamic", "index": ALL}, "n_clicks"),
        Input("cancel-edit-material", "n_clicks"),
        State("store-material-id-detail", "data"),
        prevent_initial_call=True
    )
    def toggle_edit_material(n_open_list, n_cancel, mid):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        
        if "cancel" in trig: return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update
        
        if "open-edit-mat-btn-dynamic" in trig and mid:
            uid = int(current_user.id)
            df = load_raw_materials(uid)
            row = df[df['material_id'] == mid].iloc[0]
            return True, mid, row['name'], row['unit_measure'], float(row['current_stock']), float(row['average_cost']), float(row['alert_threshold']), row['supplier_id'], False
        
        raise PreventUpdate

    # 8. GUARDAR EDICIÓN MANUAL
    @app.callback(
        Output("edit-material-alert", "children"),
        Output("edit-material-modal", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True), # <--- Toast
        Output("btn-save-edit-material", "disabled"),   # <--- Loading
        
        Input("btn-save-edit-material", "n_clicks"),
        [State("store-material-id-edit", "data"),
         State("edit-material-name", "value"),
         State("edit-material-unit", "value"),
         State("edit-material-stock", "value"),
         State("edit-material-cost", "value"),
         State("edit-material-alert", "value"),
         State("edit-material-supplier", "value")],
        prevent_initial_call=True
    )
    def save_edit_material_manual(n, mid, name, unit, stock, cost, alert, supp):
        if not n: raise PreventUpdate
        
        try:
            data = {
                "name": name, "unit_measure": unit, 
                "current_stock": float(stock or 0), 
                "average_cost": float(cost or 0), 
                "alert_threshold": float(alert or 0), 
                "supplier_id": supp
            }
        except ValueError:
            return dbc.Alert("Error: Valores numéricos inválidos.", color="danger", className="py-1 small"), True, no_update, no_update, False
        
        try:
            update_raw_material(mid, data, current_user.id)
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            # Exito
            return None, False, new_signal, show_msg(f"Insumo '{name}' actualizado.", "success"), False
        except Exception as e:
            # Error
            return dbc.Alert(f"Error: {e}", color="danger", className="py-1 small"), True, no_update, no_update, False

    # 9. BORRADO
    @app.callback(
        Output("material-delete-confirm-modal", "is_open"), 
        Output("material-detail-modal", "is_open", allow_duplicate=True), 
        Input({"type": "open-delete-mat-btn-dynamic", "index": ALL}, "n_clicks"), 
        Input("cancel-delete-mat", "n_clicks"), 
        State("store-material-id-detail", "data"), 
        prevent_initial_call=True
    )
    def toggle_delete_confirm(n_open_list, n_cancel, mid):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        
        if "cancel-delete-mat" in trig: return False, no_update 
        if "open-delete-mat-btn-dynamic" in trig and mid: 
            if ctx.triggered[0]['value'] > 0: return True, False 
        raise PreventUpdate

    @app.callback(
        Output("material-delete-confirm-modal", "is_open", allow_duplicate=True),
        Output("material-detail-modal", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True), # <--- Toast
        Output("confirm-delete-mat", "disabled"),       # <--- Loading
        
        Input("confirm-delete-mat", "n_clicks"),
        State("store-material-id-detail", "data"),
        prevent_initial_call=True
    )
    def confirm_delete_material(n, mid):
        if n and mid:
            uid = int(current_user.id)
            try:
                delete_raw_material(mid, uid)
                new_signal = {'type': 'inventory_update', 'ts': time.time()}
                # Exito
                return False, False, new_signal, show_msg("Insumo eliminado.", "success"), False
            except Exception as e:
                # Error (Enviamos Toast de error porque los modales se cierran o quedan raros)
                return True, False, no_update, show_msg(f"Error al eliminar: {e}", "error"), False
        raise PreventUpdate

    # 10. MERMA
    @app.callback(
        Output('mat-waste-modal', 'is_open'),
        Output('mat-waste-qty-input', 'value'),
        Output('mat-waste-notes-input', 'value'),
        Output('mat-waste-alert', 'children'),
        Output('mat-waste-reason-dropdown', 'options'),
        Input('open-waste-mat-btn', 'n_clicks'),
        Input('mat-close-waste-modal', 'n_clicks'),
        prevent_initial_call=True
    )
    def toggle_mat_waste_modal(n_open, n_close):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id'].split('.')[0]
        
        if trig == 'open-waste-mat-btn':
            from database import get_loss_reasons, seed_default_loss_reasons
            uid = int(current_user.id)
            seed_default_loss_reasons(uid)
            opts = get_loss_reasons(uid)
            return True, None, "", None, opts
            
        if trig == 'mat-close-waste-modal': 
            return False, no_update, no_update, no_update, no_update
            
        raise PreventUpdate

    @app.callback(
        Output('mat-waste-modal', 'is_open', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('mat-waste-alert', 'children', allow_duplicate=True), 
        Output('detail-mat-body', 'children', allow_duplicate=True),
        Output('mat-waste-qty-input', 'value', allow_duplicate=True),
        Output('mat-waste-reason-dropdown', 'value', allow_duplicate=True),
        Output('mat-waste-notes-input', 'value', allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True), # <--- Toast
        Output("mat-confirm-waste-button", "disabled"), # <--- Loading
        
        Input('mat-confirm-waste-button', 'n_clicks'),
        State('store-material-id-detail', 'data'),
        State('mat-waste-qty-input', 'value'),
        State('mat-waste-reason-dropdown', 'value'),
        State('mat-waste-notes-input', 'value'),
        prevent_initial_call=True
    )
    def confirm_mat_waste(n, mid, qty, reason_id, notes):
        if not n: raise PreventUpdate
        
        if not qty or float(qty) <= 0:
            return True, no_update, dbc.Alert("Cantidad inválida", color="warning"), no_update, no_update, no_update, no_update, no_update, False
        if not reason_id:
            return True, no_update, dbc.Alert("Selecciona una razón", color="warning"), no_update, no_update, no_update, no_update, no_update, False
        
        try:
            from database import register_inventory_loss
            success, msg = register_inventory_loss(current_user.id, 'material', mid, float(qty), reason_id, notes)
            
            if success:
                # Recargar datos para actualizar el modal de detalle
                df = load_raw_materials(int(current_user.id))
                row = df[df['material_id'] == mid].iloc[0]
                new_stock = float(row['current_stock'])
                new_cost = float(row['average_cost'])
                new_total = new_stock * new_cost
                supp_name = row['supplier_name'] if pd.notna(row.get('supplier_name')) else "No asignado"
                
                # RECONSTRUCCIÓN BODY (Importante: Botón con Loading)
                supplier_opts = get_supplier_options(int(current_user.id))
                new_body = html.Div([
                    dbc.Alert(f"✅ {msg} Stock actualizado: {new_stock:.2f}", color="success", className="mb-3"),
                    dbc.Row([
                        dbc.Col([html.Small("Proveedor Actual", className="text-muted"), html.H6(supp_name, id="detail-mat-supplier", className="fw-bold")], xs=6, md=3),
                        dbc.Col([html.Small("Total Invertido", className="text-muted"), html.H4(f"${new_total:,.2f}", id="detail-mat-total-inv", className="text-success fw-bold")], xs=6, md=3),
                        dbc.Col([html.Small("Stock Actual", className="text-muted"), html.H4(f"{new_stock:g}", id="detail-mat-stock", className="text-primary fw-bold")], xs=6, md=3),
                        dbc.Col([html.Small("Unidad Medida", className="text-muted"), html.H6(row['unit_measure'], id="detail-mat-unit", className="fw-bold")], xs=6, md=3),
                    ], className="mb-3"),
                    dbc.Row([
                        dbc.Col([html.Small("Costo Promedio", className="text-muted"), html.H6(f"${new_cost:,.2f}", id="detail-mat-cost", className="text-dark fw-bold")], xs=6, md=3),
                        dbc.Col([html.Small("Alerta Stock Bajo", className="text-muted text-danger"), html.H6(f"{float(row['alert_threshold']):.2f}", id="detail-mat-threshold", className="fw-bold text-danger")], xs=6, md=3),
                    ], className="mb-3"),
                    html.Hr(),
                    html.H6("📈 Registrar Nueva Compra (Añadir Stock)", className="mb-3"),
                    dbc.Alert(id="detail-purchase-alert", is_open=False, duration=4000, className="mb-3"),
                    dbc.Row(className="g-3 mb-3", children=[
                        dbc.Col(dbc.InputGroup([dbc.InputGroupText("Cantidad"), dbc.Input(id="detail-buy-qty", type="number", min=0.000001, step="any", placeholder="Ej: 10.5")]), xs=12, md=6),
                        dbc.Col(dbc.InputGroup([dbc.InputGroupText("Costo Total ($)"), dbc.Input(id="detail-buy-cost", type="number", min=0.01, step="0.01", placeholder="Ej: 50.00")]), xs=12, md=6),
                    ]),
                    dbc.Label("Proveedor (Opcional)"),
                    dcc.Dropdown(id="detail-buy-supplier", options=supplier_opts, placeholder="Seleccionar..."),
                    dbc.Label("Notas de la Compra (Opcional)", className="mt-3"),
                    dbc.Textarea(id="detail-buy-notes", placeholder="Ej: Factura #1234..."),
                    # BOTON CON LOADING REGENERADO
                    dcc.Loading(dbc.Button("Confirmar Compra y Añadir Stock", id="btn-confirm-purchase-detail", color="primary", className="w-100 mt-3"), type="circle")
                ])
                
                new_signal = {'type': 'inventory_update', 'ts': time.time()}
                # Exito
                return False, new_signal, None, new_body, None, None, None, show_msg(f"Merma registrada: {msg}", "success"), False
            else:
                return True, no_update, dbc.Alert(f"Error: {msg}", color="danger"), no_update, no_update, no_update, no_update, no_update, False
        except Exception as e:
            return True, no_update, dbc.Alert(f"Error: {e}", color="danger"), no_update, no_update, no_update, no_update, no_update, False

    # 11. RAZONES MERMA
    @app.callback(
        Output("mat-add-waste-reason-modal", "is_open"),
        Input("mat-open-add-waste-reason", "n_clicks"), 
        Input("mat-save-new-waste-reason", "n_clicks"),
        State("mat-add-waste-reason-modal", "is_open"), 
        prevent_initial_call=True
    )
    def toggle_mat_reason_modal(n_open, n_save, is_open):
        if n_open: return True
        return is_open

    @app.callback(
        Output("mat-add-waste-reason-modal", "is_open", allow_duplicate=True),
        Output("mat-waste-reason-dropdown", "options", allow_duplicate=True),
        Output("mat-new-waste-reason-alert", "children"),
        Output(STORE_ID, "data", allow_duplicate=True), # <--- Toast
        Output("mat-save-new-waste-reason", "disabled"), # <--- Loading
        
        Input("mat-save-new-waste-reason", "n_clicks"),
        State("mat-new-waste-reason-name", "value"),
        prevent_initial_call=True
    )
    def save_new_mat_reason(n, name):
        if not n: raise PreventUpdate
        if not name: return True, no_update, dbc.Alert("Nombre vacío", color="warning", className="py-1 small"), no_update, False
        
        from database import add_loss_reason_strict, get_loss_reasons
        uid = int(current_user.id)
        success, msg = add_loss_reason_strict(name, uid)
        
        if success:
            opts = get_loss_reasons(uid)
            # Exito
            return False, opts, None, show_msg("Razón creada.", "success"), False
        else:
            return True, no_update, dbc.Alert(msg, color="danger", className="py-1 small"), no_update, False

    # 12. PROVEEDOR RÁPIDO
    @app.callback(
        Output("modal-quick-supplier", "is_open"),
        Output("new-material-supplier", "options", allow_duplicate=True),
        Output("new-material-supplier", "value", allow_duplicate=True),
        Output("detail-buy-supplier", "options", allow_duplicate=True), 
        Output("edit-material-supplier", "options", allow_duplicate=True),
        Output("quick-supp-name", "value"),
        Output("quick-supp-contact", "value"),
        Output("quick-supp-phone", "value"),
        Output("btn-save-quick-supp", "disabled"), # <--- Loading
        
        [Input("btn-open-quick-supplier", "n_clicks"),
         Input("btn-cancel-quick-supp", "n_clicks"),
         Input("btn-save-quick-supp", "n_clicks")],
         
        [State("modal-quick-supplier", "is_open"),
         State("quick-supp-name", "value"), 
         State("quick-supp-contact", "value"), 
         State("quick-supp-phone", "value")],
         
        prevent_initial_call=True
    )
    def manage_quick_supplier(n_open, n_canc, n_save, is_open, name, contact, phone):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)
        
        if "btn-open-quick-supplier" in trig:
            return True, no_update, no_update, no_update, no_update, "", "", "", False
            
        if "btn-cancel-quick-supp" in trig:
            return False, no_update, no_update, no_update, no_update, "", "", "", False
            
        if "btn-save-quick-supp" in trig and name:
            data = {"nm": name, "cn": contact, "ph": phone, "nt": "Creado desde Materia Prima"}
            add_supplier(data, uid)
            new_opts = get_supplier_options(uid)
            new_id = next((item['value'] for item in new_opts if item['label'] == name), None)
            
            return False, new_opts, new_id, new_opts, new_opts, "", "", "", False
            
        # Si se hace clic en guardar sin nombre, no cerramos, pero habilitamos el botón de nuevo
        return True, no_update, no_update, no_update, no_update, no_update, no_update, no_update, False