# products.py
from dash import dcc, html, callback_context, dash_table, no_update
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output, State, ALL
from dash.exceptions import PreventUpdate
import pandas as pd
from flask_login import current_user
from sqlalchemy import text
import plotly.graph_objects as go
import time
from app import app, cache
from ui_helper import show_msg, STORE_ID
from consignment import get_layout as get_consignment_layout, register_consignment_callbacks
from database import (
    get_inventory_by_product_detailed # <--- Asegúrate de que esté este
)

from database import (
    load_products, load_categories, get_category_options,
    update_product, delete_product, update_category, delete_category,
    get_raw_material_options, get_linked_material_quantities,
    save_product_materials, get_material_costs_map, engine,
    add_product_category_strict, validate_and_deduct_materials,
    restore_materials_for_product, delete_product_with_restore,
    register_inventory_loss,
    get_loss_reasons,
    add_loss_reason_strict,
    seed_default_loss_reasons,
    load_raw_materials,
    load_services, load_service_cost_items,
    save_service, update_service, delete_service, ensure_services_table,
)
def get_overview_layout():
    """Genera la vista de resumen de stock repartido en todas las ubicaciones."""
    if not current_user.is_authenticated: return html.Div()
    
    # Obtenemos la data estructurada desde database.py
    inventory_data = get_inventory_by_product_detailed(current_user.id)
    
    if not inventory_data:
        return html.Div("No hay productos con stock actualmente.", className="text-center p-5 text-muted")

    cards = []
    for item in inventory_data:
        # Creamos una lista de las ubicaciones para cada producto
        loc_items = []
        for loc in item['breakdown']:
            loc_items.append(html.Div([
                html.Small(loc['place'], className="text-muted"),
                html.Span(f"{loc['qty']} u.", className="fw-bold float-end")
            ], className="border-bottom py-1"))

        card = dbc.Col(dbc.Card([
            dbc.CardHeader([
                html.H6(item['name'], className="mb-0 fw-bold text-white"),
                dbc.Badge(f"Total: {item['total_qty']} u.", color="light", text_color="dark", pill=True, className="mt-1 shadow-sm")
            ], className="pos-card-header-dark pt-3"),
            dbc.CardBody([
                html.Div(loc_items, style={"maxHeight": "150px", "overflowY": "auto"}),
                html.Div([
                    html.Small("Valoración Total:", className="text-muted small"),
                    html.Div(f"${item['total_val']:,.2f}", className="fw-bold text-success")
                ], className="mt-2 pt-2 border-top text-end")
            ])
        ], className="pos-card h-100"), xs=12, sm=6, md=4, lg=3)
        cards.append(card)

    return dbc.Row(cards, className="g-3")

def get_layout():
    try:
        user_id = int(current_user.id) if current_user.is_authenticated else None
        category_opts = get_category_options(user_id) if user_id else []
        material_opts = get_raw_material_options(user_id) if user_id else []
    except Exception as e:
        print(f"Error cargando opciones iniciales: {e}")
        category_opts, material_opts = [], []

    return dbc.Container([
        # --- STORES DE CONTROL ---
        dcc.Store(id='store-product-id-to-edit'),
        dcc.Store(id='store-product-id-to-edit'),
        dcc.Store(id='store-product-id-to-delete'),
        dcc.Store(id='store-category-id-to-delete'), 
        dcc.Store(id='current-detail-product-id'),
        dcc.Store(id='store-bom-row-to-delete'),    
        dcc.Store(id='store-is-editing-bom'),
        
        dcc.Store(id='store-material-unit-costs', storage_type='memory'),
        dcc.Store(id='store-current-total-cost', storage_type='memory'), 
        dcc.Store(id='store-bom-cart', data=[]),      
        dcc.Store(id='store-edit-bom-cart', data=[]), 
        dcc.Store(id='store-inventory-snapshot'),


        # html.H3("Gestión de Inventario", className="mb-4 text-primary fw-bold"),

        dbc.Tabs(id="product-tabs", active_tab="tab-bodega", children=[
            
            # TAB 1: RESUMEN GLOBAL (NUEVO)
            dbc.Tab(label="Resumen Global", tab_id="tab-overview", children=[
                html.Div(className="p-4 bg-white border-start border-end border-bottom", children=[
                    get_overview_layout()
                ])
            ]),

            dbc.Tab(label="Bodega Principal", tab_id="tab-bodega", children=[
                html.Div(className="p-3 border-start border-end border-bottom", children=[
                # SECCIÓN 1: DASHBOARD
                dbc.Row([
                    dbc.Col([
                        # Fila 1: Inversión Total
                        dbc.Card([
                            dbc.CardHeader("Capital Invertido (Costo)", className="fw-bold text-center small pos-card-header-dark"), 
                            dbc.CardBody([
                                html.H3(id="kpi-total-investment", className="text-center text-success fw-bold mb-0 mt-2"),
                                html.Small("Valoración total a precio de costo", className="text-muted text-center d-block small mb-2")
                            ], className="p-2")
                        ], className="pos-card mb-3 flex-grow-1"), # mb-3 para dar espacio abajo

                        dbc.Card([
                            dbc.CardHeader("Valor de Venta del Inventario", className="fw-bold text-center small pos-card-header-dark"), 
                            dbc.CardBody([
                                html.H3(id="kpi-total-potential", className="text-center text-primary fw-bold mb-0 mt-2"),
                                html.Small("Ingresos potenciales (estimados)", className="text-muted text-center d-block small mb-2")
                            ], className="p-2")
                        ], className="pos-card"),
                    ], xs=12, lg=4, className="mb-3 mb-lg-0 d-flex flex-column"),
                    
                    dbc.Col(dbc.Card([
                        dbc.CardBody(
                            dcc.Graph(
                                id="stock-by-category-chart", 
                                config={'displayModeBar': False, 'responsive': True},
                                style={"height": "100%", "minHeight": "250px"}
                            ), 
                            className="p-2 h-100"
                        )
                    ], className="pos-card h-100"), xs=12, lg=8),
                ], className="mb-4"),

                # SECCIÓN 2: HERRAMIENTAS Y GRID
                dbc.Row([
                    dbc.Col(html.H4("Inventario de Productos", className="m-0 text-primary"), width="auto"),
                    dbc.Col(dbc.Button(
                        [html.I(className="fas fa-plus me-2"), "Nuevo Producto"], 
                        id="open-add-product-modal", className="btn-glow-success fw-bold"
                    ), width="auto", className="ms-auto"),
                ], className="align-items-center mb-3"),
                
                dbc.Card([
                    dbc.CardBody([
                        dbc.Row([
                            dbc.Col(dbc.InputGroup([
                                dbc.InputGroupText(html.I(className="fas fa-search"), className="bg-transparent border-end-0"), 
                                dbc.Input(id="product-search-input", placeholder="Buscar por nombre...", type="text", className="modern-input border-start-0 ps-0")
                            ]), xs=12, md=4, className="mb-2 mb-md-0"),
                            
                            dbc.Col(dcc.Dropdown(
                                id="product-category-filter", options=category_opts, 
                                placeholder="Filtrar Categoría", clearable=True, className="modern-input"
                            ), xs=12, md=3, className="mb-2 mb-md-0"),
                            
                            dbc.Col(dbc.Select(
                                id="product-sort-select", 
                                options=[
                                    {"label": "Nombre (A-Z)", "value": "name_asc"},
                                    {"label": "Stock (Bajo-Alto)", "value": "stock_asc"},
                                    {"label": "Precio (Alto-Bajo)", "value": "price_desc"}
                                ], value="name_asc", className="modern-input"
                            ), xs=12, md=3),
                        ], className="g-2 mb-3"),

                        html.Div(id="inventory-alert"),
                        
                        dcc.Loading(
                            html.Div(id='products-grid-container', className="row g-3"),
                            type="dot", color="#0d6efd"
                        )
                    ])
                ], className="pos-card mb-5"),
                dcc.Loading(html.Div(id='products-grid-container', className="row g-3"))
                ])
            ]),

            # TAB 3: CONSIGNACIONES
            dbc.Tab(label="Consignaciones", tab_id="tab-consignments", children=[
                html.Div(className="p-4 bg-white border-start border-end border-bottom", children=[
                    get_consignment_layout()
                ])
            ]),

            # TAB 4: SERVICIOS
            dbc.Tab(label="Servicios", tab_id="tab-services", children=[
                html.Div(className="p-3 border-start border-end border-bottom bg-white", children=[
                    dbc.Row([
                        dbc.Col(html.H4("Catálogo de Servicios", className="m-0 text-primary"), width="auto"),
                        dbc.Col(dbc.Button(
                            [html.I(className="fas fa-plus me-2"), "Nuevo Servicio"],
                            id="open-add-service-modal", className="btn-glow-success fw-bold"
                        ), width="auto", className="ms-auto"),
                    ], className="align-items-center mb-3"),
                    dcc.Loading(
                        html.Div(id="services-grid-container", className="row g-3"),
                        type="dot", color="#0d6efd"
                    )
                ])
            ]),
        ]),


        # ==============================================================================
        # MODALES
        # ==============================================================================
        
        # Modal Confirmar Borrado Fila BOM
        dbc.Modal([
            dbc.ModalHeader("Confirmar"),
            dbc.ModalBody("¿Eliminar este insumo de la lista?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-delete-bom-row", color="secondary", size="sm"),
                dbc.Button("Eliminar", id="confirm-delete-bom-row", color="danger", size="sm"),
            ])
        ], id="bom-delete-confirm-modal", centered=True, size="sm", zIndex=1080),

        # Modal Merma
        dbc.Modal([
            dbc.ModalHeader("Reportar Merma / Descarte", className="bg-danger text-white"),
            dbc.ModalBody([
                html.P("Esta acción restará stock y registrará el costo como pérdida.", className="fw-bold small"),
                
                dbc.Label("Cantidad a Descartar"),
                dbc.Input(id="waste-qty-input", type="number", min=1, className="mb-2"),
                
                dbc.Label("Razón / Motivo"),
                dbc.InputGroup([
                    dcc.Dropdown(id="waste-reason-dropdown", placeholder="Seleccionar razón...", style={'flex': 1}),
                    dbc.Button(html.I(className="fas fa-plus"), id="open-add-waste-reason", color="secondary", outline=True)
                ], className="mb-2"),

                dbc.Label("Notas Adicionales (Opcional)"),
                dbc.Textarea(id="waste-notes-input", placeholder="Ej: Se cayó la caja...", size="sm"),
                
                html.Div(id="waste-alert", className="mt-2")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="close-waste-modal", color="secondary"),
                dcc.Loading(
                    dbc.Button("Confirmar Pérdida", id="confirm-waste-button", color="danger"),
                    type="circle"
                )
            ])
        ], id="waste-product-modal", centered=True),

        # Modal Nueva Razón Merma (CORREGIDO: FALTABA EL LOADING)
        dbc.Modal([
            dbc.ModalHeader("Nueva Razón de Merma", close_button=True),
            dbc.ModalBody([
                dbc.Input(id="new-waste-reason-name", placeholder="Ej: Robo, Degustación..."),
                html.Div(id="new-waste-reason-alert", className="mt-2")
            ]),
            dbc.ModalFooter(
                dcc.Loading(
                    dbc.Button("Guardar", id="save-new-waste-reason", color="dark", size="sm"),
                    type="circle"
                )
            )
        ], id="add-waste-reason-modal", size="sm", centered=True, zIndex=1090),

        # Modal Nuevo Producto
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Nuevo Producto", className="fs-5"), close_button=True, className="py-2"),
            dbc.ModalBody([
                html.Div(id="add-product-alert"),
                dbc.Row([
                    dbc.Col([dbc.Label("SKU / Código", className="small mb-0 fw-bold"), dbc.Input(id="product-sku-input", size="sm", placeholder="Ej: ART-001")], width=3),
                    dbc.Col([dbc.Label("Nombre", className="small mb-0 fw-bold"), dbc.Input(id="product-name-input", size="sm")], width=5), # Bajamos ancho de 3 a 5
                    dbc.Col([
                        dbc.Label("Categoría", className="small mb-0 fw-bold"),
                        dbc.InputGroup([
                            dcc.Dropdown(id="product-category-dropdown", options=category_opts, placeholder="...", style={'flex': 1, 'fontSize': '0.85rem'}),
                            dbc.Button(html.I(className="fas fa-plus"), id="open-add-category-small", color="secondary", outline=True, size="sm")
                        ], size="sm")
                    ], width=4),
                    dbc.Col([dbc.Label("Descripción", className="small mb-0"), dbc.Textarea(id="product-desc-input", rows=1, size="sm", style={"resize": "none", "overflow": "hidden"})], width=5),
                ], className="g-2 mb-2"),

                html.Hr(className="my-1"),

                dbc.Row([
                    dbc.Col([
                        html.Div([dbc.Label("Costo Extra", className="small mb-0 fw-bold me-1", id="lbl-cost-extra"), html.I(className="bi bi-info-circle-fill text-info", id="tt-cost-help", style={"cursor": "pointer", "fontSize": "0.8rem"})], className="d-flex align-items-center"),
                        dbc.Tooltip("Solo incluye costos NO listados en insumos...", target="tt-cost-help", placement="top", style={"fontSize": "0.85rem"}),
                        dbc.Input(id="product-cost-input", type="number", min=0, step=0.01, placeholder="0.00 (Opcional)", size="sm")
                    ], width=3),
                    dbc.Col([dbc.Label("Agregar Insumo", className="small mb-0"), dcc.Dropdown(id='add-bom-material-dropdown', options=material_opts, placeholder="Buscar...", style={'fontSize': '0.85rem'})], width=5),
                    dbc.Col([dbc.Label("Cant.", className="small mb-0"), dbc.Input(id='add-bom-quantity-input', type='number', placeholder="0", size="sm")], width=2),
                    dbc.Col([dbc.Label("Acción", className="small mb-0 invisible"), dbc.Button("Add", id='btn-add-bom', color="dark", size="sm", className="w-100")], width=2),
                ], className="g-1 mb-1 align-items-end"),

                html.Div(id='add-bom-feedback-msg'),

                dash_table.DataTable(
                    id='add-bom-table', 
                    columns=[{'name': 'Insumo', 'id': 'name'}, {'name': 'Cant.', 'id': 'quantity'}, {'name': 'Total', 'id': 'total_display'}, {'name': '', 'id': 'delete', 'presentation': 'markdown'}], 
                    data=[], style_as_list_view=True, page_size=3, style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa', 'padding': '2px', 'fontSize': '0.8rem'}, style_cell={'fontSize': '0.8rem', 'padding': '2px'},
                    style_data_conditional=[{'if': {'column_id': 'delete'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '40px'}, {'if': {'column_id': 'total_display'}, 'textAlign': 'right', 'fontWeight': 'bold'}]
                ),
                
                html.Div([html.Span("Costo Total Producción: ", className="small text-muted me-2"), html.Span(id='lbl-total-cost-create', children='$0.00', className='text-success fw-bold')], className="text-end mb-2"),
                html.Hr(className="my-1"),

                dbc.Row([
                    dbc.Col([dbc.Label("Precio Venta", className="small mb-0 fw-bold text-primary"), dbc.Input(id="product-price-input", type="number", min=0, step=0.01, placeholder="0.00", size="sm")], width=3),
                    dbc.Col([dbc.Label("Herramienta", className="small mb-0 invisible"), dbc.Button("Simular Precio", id={'type': 'open-sim-button', 'index': 'create'}, color="info", outline=True, size="sm", className="w-100")], width=3),
                    dbc.Col([dbc.Label("Stock Ini.", className="small mb-0"), dbc.Input(id="product-stock-input", type="number", min=0, placeholder=0, size="sm")], width=3),
                    dbc.Col([dbc.Label("Alerta", className="small mb-0"), dbc.Input(id="product-alert-input", type="number", min=0, placeholder=5, size="sm")], width=3),
                ], className="g-2 align-items-end"),

            ], className="py-2 px-3"),
            
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="close-add-modal", className="me-auto", size="sm", color="light"),
                dcc.Loading(
                    dbc.Button("Guardar Producto", id="save-product-button", color="primary", size="sm"),
                    type="circle"
                )
            ], className="py-1 bg-light")
        ], id="add-product-modal", size="lg", backdrop="static", centered=True),

        # Modal Simulador
        dbc.Modal([
            dbc.ModalHeader("Simulador de Precio", close_button=True),
            dbc.ModalBody(html.Div([
                dbc.Alert(id="sim-modal-cost-alert", color="info", className="mb-3 small"),
                dbc.Row([
                    dbc.Col(html.Div([dbc.Label("Margen Deseado (%)", className="fw-bold small"), dbc.Input(id="sim-percentage-input", type="number", placeholder=60)]), xs=12, md=4),
                    dbc.Col(html.Div([dbc.Label("Precio Sugerido:", className="fw-bold small text-info"), html.H5(id='lbl-sim-suggested-price', className='text-info fw-bold'), html.P(id='lbl-sim-profit', className='small text-muted')]), xs=12, md=4),
                    dbc.Col(dbc.Button("Usar Este Precio", id="use-suggested-price-button", color="primary", className="w-100 mt-3"), xs=12, md=4),
                ])
            ])),
            dbc.ModalFooter(dbc.Button("Cerrar", id="close-price-simulator-modal", color="secondary")),
        ], id="price-simulator-modal", is_open=False, size="lg", centered=True),

        # Modal Gestionar Categorías
        dbc.Modal([
            dbc.ModalHeader("Gestionar Categorías", close_button=True),
            dbc.ModalBody([
                html.Div(id="add-category-alert"),
                dbc.InputGroup([
                    dbc.Input(id="category-name-input-small", placeholder="Nueva categoría..."),
                    dcc.Loading(
                        dbc.Button("Guardar", id="save-category-small-button", color="success"),
                        type="circle"
                    )
                ], className="mb-3"),
                html.Hr(),
                html.Label("Categorías Existentes", className="small text-muted fw-bold mb-2"),
                dash_table.DataTable(
                    id='categories-manager-table',
                    columns=[{'name': 'Nombre', 'id': 'name'}, {'name': '', 'id': 'delete', 'presentation': 'markdown'}],
                    data=[], style_as_list_view=True, page_size=5, style_header={'display': 'none'}, style_cell={'textAlign': 'left', 'padding': '8px', 'fontFamily': 'sans-serif'},
                    style_data_conditional=[{'if': {'column_id': 'delete'}, 'cursor': 'pointer', 'textAlign': 'right', 'color': '#dc3545', 'width': '40px'}]
                )
            ]),
        ], id="add-category-modal", size="sm", centered=True, zIndex=1060),

        # Modal Confirmar Borrar Categoría
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Seguro que deseas eliminar esta categoría?", id="delete-cat-body-text"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-delete-category-button", color="secondary"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-delete-category-button", color="danger"),
                    type="circle"
                )
            ])
        ], id="category-delete-confirm-modal", centered=True, zIndex=1070),

        # Modal Detalle
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle(id="detail-prod-title"), close_button=True),
            dbc.ModalBody([
                html.Div(id="detail-sku-display", className="badge bg-light text-dark border mb-3"),
                dbc.Row([
                    dbc.Col([html.Small("Categoría", className="text-muted"), html.H6(id="detail-cat-display")], xs=6),
                    dbc.Col([html.Small("Stock Actual", className="text-muted"), html.H4(id="detail-stock-display", className="text-primary")], xs=6)
                ], className="mb-3"),
                dbc.Row([
                    dbc.Col([html.Small("Precio Venta", className="text-muted"), html.H6(id="detail-price-display")], xs=6), 
                    dbc.Col([html.Small("Costo Total", className="text-muted"), html.H6(id="detail-cost-display")], xs=6)
                ]),
                html.Hr(className="my-2"), 
                html.P(id="detail-desc-display", className="small text-muted fst-italic"),
                html.Hr(),
                html.Label("Gestión Rápida de Stock", className="fw-bold small text-muted text-uppercase"),
                dbc.InputGroup([
                    dbc.InputGroupText("Añadir"),
                    dbc.Input(id="quick-add-stock-input", type="number", min=1, placeholder="Cant."),
                    dcc.Loading(
                        dbc.Button("Confirmar", id="btn-quick-add-stock", color="success"),
                        type="circle"
                    )
                ], className="mb-2"),
                html.Div(id="quick-stock-alert")
            ]),
            dbc.ModalFooter([
                dbc.Button("Editar Completo", id="open-edit-from-detail", color="warning", size="sm", className="me-auto"),
                dbc.Button("Reportar Merma", id="open-waste-modal-btn", color="dark", size="sm", className="me-2", outline=True),
                dbc.Button("Eliminar", id="open-delete-from-detail", color="danger", size="sm"),
                dbc.Button("Cerrar", id="close-detail-prod", color="secondary", size="sm")
            ])
        ], id="product-detail-modal", size="md", centered=True),

        # Modal Editar
        dbc.Modal([
            dbc.ModalHeader("Editar Producto", close_button=True),
            dbc.ModalBody([
                html.Div(id='edit-product-alert'),
                dbc.Row([
                    dbc.Col([
                        dbc.Row([
                            dbc.Col([dbc.Label("SKU / Código"), dbc.Input(id='edit-product-sku')], xs=12, md=4),
                            dbc.Col([dbc.Label("Nombre"), dbc.Input(id='edit-product-name')], xs=12, md=8),
                            dbc.Col([dbc.Label("Categoría"), dcc.Dropdown(id='edit-product-category', options=category_opts)], xs=12, md=5),
                        ], className="mb-2 g-2"),
                        dbc.Label("Descripción"), dbc.Textarea(id='edit-product-desc', className="mb-3", rows=2, size="sm"),
                        html.Hr(),
                        dbc.Row([
                            dbc.Col([dbc.Label("Precio Venta"), dbc.Input(id='edit-product-price', type='number')], xs=4),
                            dbc.Col([dbc.Label("Stock Actual"), dbc.Input(id='edit-product-stock', type='number')], xs=4),
                            dbc.Col([dbc.Label("Alerta Mínima"), dbc.Input(id='edit-product-alert-input', type='number', min=0, placeholder=5, size="sm")], xs=4),
                        ], className="g-2 mb-2"),
                        dbc.Button("Simular Precio", id={'type': 'open-sim-button', 'index': 'edit'}, color="info", outline=True, size="sm", className="w-100"),
                    ], xs=12, md=6, className="pe-md-3 border-end"),
                    
                    dbc.Col([
                        html.H6("Estructura de Costos (Receta)", className="text-primary fw-bold mb-2"),
                        html.Div([dbc.Label("Costo Extra", style={"fontSize": "0.9rem"}, className="fw-bold me-2"), html.I(className="bi bi-info-circle text-muted", id="tt-edit-cost-help")], className="d-flex align-items-center mb-1"),
                        dbc.Tooltip("Costo adicional...", target="tt-edit-cost-help"),
                        dbc.Input(id="edit-product-cost", type="number", min=0, step=0.01, className="mb-2", placeholder="0.00"),
                        dbc.Row([dbc.Label("Insumo", style={"fontSize": "0.9rem"}), dcc.Dropdown(id='edit-bom-material-dropdown', options=material_opts, placeholder="Seleccionar...")], className="g-2 mb-2 align-items-end"),
                        dbc.Row([
                            dbc.Col([dbc.Label("Cant.", style={"fontSize": "0.9rem"}), dbc.Input(id='edit-bom-quantity-input', type='number', placeholder="0")], width=6),
                            dbc.Col([dbc.Label("Acción", className="invisible"), dbc.Button("Add", id='btn-edit-add-bom', color="dark", size="sm", className="w-100")], width=6),
                        ], className="g-2 mb-2 align-items-end"),
                        html.Div(id='edit-bom-feedback-msg'),
                    ], xs=12, md=6),
                ], className="g-3"),
                html.Hr(),
                dash_table.DataTable(
                    id='edit-bom-table', 
                    columns=[{'name': 'Insumo', 'id': 'name'}, {'name': 'Cant.', 'id': 'quantity'}, {'name': 'Costo U.', 'id': 'cost_display'}, {'name': 'Total', 'id': 'total_display'}, {'name': '', 'id': 'delete', 'presentation': 'markdown'}], 
                    data=[], style_as_list_view=True, page_size=5, style_table={'overflowX': 'auto', 'minWidth': '100%'}, style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa'}, style_cell={'fontSize': '14px', 'padding': '5px'},
                    style_data_conditional=[{'if': {'column_id': 'delete'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '50px'}, {'if': {'column_id': 'total_display'}, 'textAlign': 'right', 'fontWeight': 'bold'}]
                ),
                dbc.Row([dbc.Col(html.Div([html.Span("Costo Total Actualizado: ", className="text-muted me-2"), html.Span(id='lbl-total-cost-edit', children='$0.00', className='text-success fw-bold fs-5')]), className="text-end mt-2")], className="mb-3"),
            ], style={"maxHeight": "70vh", "overflowY": "auto"}),
            
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-product-button", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar Cambios", id="save-edited-product-button", color="primary", size="lg"),
                    type="circle"
                )
            ]),
        ], id="product-edit-modal", size="lg", centered=True, backdrop="static"),

        # Modal Confirmar Borrar Producto
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Seguro que deseas eliminar este producto? Esta acción es irreversible."),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-delete-product-button", color="secondary"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-delete-product-button", color="danger"),
                    type="circle"
                )
            ]),
        ], id="product-delete-confirm-modal", centered=True),

        # ---- STORES SERVICIOS ----
        dcc.Store(id='store-service-id-to-edit'),
        dcc.Store(id='store-service-id-to-delete'),
        dcc.Store(id='store-service-cost-cart', data=[]),
        dcc.Store(id='store-edit-service-cost-cart', data=[]),

        # ---- MODAL NUEVO SERVICIO ----
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Nuevo Servicio", className="fs-5"), close_button=True, className="py-2"),
            dbc.ModalBody([
                html.Div(id="add-service-alert"),
                dbc.Row([
                    dbc.Col([dbc.Label("Nombre del Servicio", className="small fw-bold mb-0"),
                             dbc.Input(id="service-name-input", size="sm", placeholder="Ej: Corte de cabello")], md=8),
                    dbc.Col([dbc.Label("Categoría", className="small fw-bold mb-0"),
                             dcc.Dropdown(id="service-category-dropdown", options=category_opts,
                                          placeholder="...", style={'fontSize': '0.85rem'})], md=4),
                ], className="g-2 mb-2"),
                dbc.Row([
                    dbc.Col([dbc.Label("Descripción", className="small mb-0"),
                             dbc.Textarea(id="service-desc-input", rows=2, size="sm",
                                          placeholder="Detalle del servicio...")], md=12),
                ], className="g-2 mb-3"),

                html.Hr(className="my-2"),
                html.H6("Desglose de Costos", className="text-muted small text-uppercase fw-bold"),

                dbc.Row([
                    dbc.Col([dbc.Label("Ítem de costo", className="small mb-0"),
                             dbc.Input(id="service-cost-label-input", size="sm",
                                       placeholder="Ej: Mano de obra, Materiales...")], md=7),
                    dbc.Col([dbc.Label("Monto ($)", className="small mb-0"),
                             dbc.Input(id="service-cost-amount-input", type="number", min=0,
                                       step=0.01, size="sm", placeholder="0.00")], md=3),
                    dbc.Col([dbc.Label("‎", className="small mb-0 d-block"),
                             dbc.Button("Add", id="btn-add-service-cost", color="dark",
                                        size="sm", className="w-100")], md=2),
                ], className="g-2 mb-2 align-items-end"),

                html.Div(id="service-cost-table-container"),
                html.Div([
                    html.Span("Costo Total: ", className="small text-muted me-2"),
                    html.Span(id="lbl-service-total-cost-create", children="$0.00",
                              className="text-success fw-bold")
                ], className="text-end mt-1 mb-3"),

                html.Hr(className="my-2"),
                dbc.Row([
                    dbc.Col([dbc.Label("Precio de Venta ($)", className="small fw-bold mb-0 text-primary"),
                             dbc.Input(id="service-price-input", type="number", min=0,
                                       step=0.01, size="sm", placeholder="0.00")], md=6),
                    dbc.Col([dbc.Label("‎", className="small mb-0 d-block"),
                             html.Div(id="lbl-service-margin-create", className="small text-info fw-bold mt-1")], md=6),
                ], className="g-2"),
            ], className="py-2 px-3"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="close-add-service-modal", color="light", size="sm", className="me-auto"),
                dcc.Loading(
                    dbc.Button("Guardar Servicio", id="save-service-button", color="primary", size="sm"),
                    type="circle"
                )
            ], className="py-1 bg-light")
        ], id="add-service-modal", size="lg", backdrop="static", centered=True),

        # ---- MODAL EDITAR SERVICIO ----
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Editar Servicio", className="fs-5"), close_button=True, className="py-2"),
            dbc.ModalBody([
                html.Div(id="edit-service-alert"),
                dbc.Row([
                    dbc.Col([dbc.Label("Nombre del Servicio", className="small fw-bold mb-0"),
                             dbc.Input(id="edit-service-name-input", size="sm")], md=8),
                    dbc.Col([dbc.Label("Categoría", className="small fw-bold mb-0"),
                             dcc.Dropdown(id="edit-service-category-dropdown", options=category_opts,
                                          style={'fontSize': '0.85rem'})], md=4),
                ], className="g-2 mb-2"),
                dbc.Row([
                    dbc.Col([dbc.Label("Descripción", className="small mb-0"),
                             dbc.Textarea(id="edit-service-desc-input", rows=2, size="sm")], md=12),
                ], className="g-2 mb-3"),

                html.Hr(className="my-2"),
                html.H6("Desglose de Costos", className="text-muted small text-uppercase fw-bold"),

                dbc.Row([
                    dbc.Col([dbc.Label("Ítem de costo", className="small mb-0"),
                             dbc.Input(id="edit-service-cost-label-input", size="sm",
                                       placeholder="Ej: Mano de obra...")], md=7),
                    dbc.Col([dbc.Label("Monto ($)", className="small mb-0"),
                             dbc.Input(id="edit-service-cost-amount-input", type="number", min=0,
                                       step=0.01, size="sm", placeholder="0.00")], md=3),
                    dbc.Col([dbc.Label("‎", className="small mb-0 d-block"),
                             dbc.Button("Add", id="btn-add-edit-service-cost", color="dark",
                                        size="sm", className="w-100")], md=2),
                ], className="g-2 mb-2 align-items-end"),

                html.Div(id="edit-service-cost-table-container"),
                html.Div([
                    html.Span("Costo Total: ", className="small text-muted me-2"),
                    html.Span(id="lbl-service-total-cost-edit", children="$0.00",
                              className="text-success fw-bold")
                ], className="text-end mt-1 mb-3"),

                html.Hr(className="my-2"),
                dbc.Row([
                    dbc.Col([dbc.Label("Precio de Venta ($)", className="small fw-bold mb-0 text-primary"),
                             dbc.Input(id="edit-service-price-input", type="number", min=0,
                                       step=0.01, size="sm")], md=6),
                    dbc.Col([dbc.Label("‎", className="small mb-0 d-block"),
                             html.Div(id="lbl-service-margin-edit", className="small text-info fw-bold mt-1")], md=6),
                ], className="g-2"),
            ], className="py-2 px-3"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-service-modal", color="light", size="sm", className="me-auto"),
                dcc.Loading(
                    dbc.Button("Guardar Cambios", id="save-edit-service-button", color="primary", size="sm"),
                    type="circle"
                )
            ], className="py-1 bg-light")
        ], id="edit-service-modal", size="lg", backdrop="static", centered=True),

        # ---- MODAL CONFIRMAR BORRAR SERVICIO ----
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Seguro que deseas eliminar este servicio?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-delete-service-button", color="secondary"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-delete-service-button", color="danger"),
                    type="circle"
                )
            ])
        ], id="service-delete-confirm-modal", centered=True),

    ], fluid=True, className="py-3 bg-light", style={"minHeight": "100vh"})

def register_callbacks(app):
    register_consignment_callbacks(app)
    # 1. CARGA INICIAL
    # --- En products.py, busca el callback update_snapshot_and_kpis ---

    @app.callback(
        Output('store-inventory-snapshot', 'data'),
        Output('product-category-dropdown', 'options'),
        Output('edit-product-category', 'options'),
        Output('product-category-filter', 'options'),
        Output('add-bom-material-dropdown', 'options'),
        Output('kpi-total-investment', 'children'),
        Output('kpi-total-potential', 'children'),
        Output('stock-by-category-chart', 'figure'),
        Output('service-category-dropdown', 'options'),
        Output('edit-service-category-dropdown', 'options'),
        Input('store-data-signal', 'data')
    )
    def update_snapshot_and_kpis(signal):
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        
        df_prod = load_products(uid)
        df_cat = load_categories(uid)
        mat_opts = get_raw_material_options(uid)
        
        cat_opts = []
        if not df_cat.empty:
            cat_opts = [{'label': r['name'], 'value': r['category_id']} for _, r in df_cat[df_cat['is_active'] == True].iterrows()]
        
        df_active = df_prod[df_prod['is_active'] == True] if not df_prod.empty else df_prod
        snapshot_data = [] 
        
        if not df_active.empty:
            merged = pd.merge(df_active, df_cat, on='category_id', how='left')
            merged['cat_name'] = merged['name_y'].fillna('Otros')
            
            # 2. CÁLCULOS FINANCIEROS
            merged['inv_total'] = merged['stock'] * merged['cost']
            merged['pot_total'] = merged['stock'] * merged['price'] # <--- NUEVO CÁLCULO (Venta)
            
            snapshot_data = merged.to_dict('records')
            
            total_inv = merged['inv_total'].sum()
            total_pot = merged['pot_total'].sum() # <--- SUMA TOTAL (Venta)
            
            grp = merged.groupby('cat_name').agg(Inv=('inv_total', 'sum'), Qty=('stock', 'sum')).reset_index().sort_values('Inv', ascending=False)

            fig = go.Figure()
            fig.add_trace(go.Bar(x=grp['cat_name'], y=grp['Inv'], name='Inversión ($)', marker_color='#0d6efd', opacity=0.8, yaxis='y1'))
            fig.add_trace(go.Scatter(x=grp['cat_name'], y=grp['Qty'], name='Stock (Unid.)', mode='lines+markers', line=dict(color='#fd7e14', width=2), yaxis='y2'))
            fig.update_layout(title=dict(text="Distribución de Stock", font=dict(size=14)), legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1), yaxis=dict(title="Inversión ($)", showgrid=True, gridcolor='#eee'), yaxis2=dict(title="Stock (#)", overlaying='y', side='right', showgrid=False), margin=dict(l=40, r=40, t=40, b=30), paper_bgcolor='rgba(0,0,0,0)', plot_bgcolor='rgba(0,0,0,0)', font=dict(size=11))
            
            kpi_inv_text = f"${total_inv:,.2f}"
            kpi_pot_text = f"${total_pot:,.2f}" # <--- TEXTO PARA EL KPI
        else:
            fig = go.Figure(); fig.update_layout(title="Sin datos", margin=dict(t=30, b=30))
            kpi_inv_text = "$0.00"
            kpi_pot_text = "$0.00"

        return snapshot_data, cat_opts, cat_opts, cat_opts, mat_opts, kpi_inv_text, kpi_pot_text, fig, cat_opts, cat_opts


    # 2. ABRIR MODAL CREAR (Limpiar 12 valores)
    @app.callback(
        Output("add-product-modal", "is_open"),
        Output("product-name-input", "value"),
        Output("product-category-dropdown", "value"),
        Output("product-desc-input", "value"),
        Output("product-cost-input", "value"),
        Output("add-bom-material-dropdown", "value", allow_duplicate=True),
        Output("add-bom-quantity-input", "value", allow_duplicate=True),
        Output("product-price-input", "value", allow_duplicate=True),
        Output("store-bom-cart", "data", allow_duplicate=True), 
        Output("product-stock-input", "value"),
        Output("product-alert-input", "value"),
        Output("add-product-alert", "children", allow_duplicate=True),
        Input("open-add-product-modal", "n_clicks"),
        Input("save-product-button", "n_clicks"),
        State("add-product-modal", "is_open"),
        prevent_initial_call=True
    )
    def toggle_add_modal(n_open, n_save, is_open):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id']
        
        if "open-add-product-modal" in trig:
            return (True, "", None, "", None, None, None, None, [], 0, 5, None)
        return (is_open, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update)

    # 3. GESTIÓN CATEGORÍAS
    @app.callback(
        Output("add-category-modal", "is_open", allow_duplicate=True),
        Output("add-category-alert", "children", allow_duplicate=True),
        Output("category-name-input-small", "value", allow_duplicate=True),
        Input("open-add-category-small", "n_clicks"),
        State("add-category-modal", "is_open"),
        prevent_initial_call=True
    )
    def toggle_cat_modal(n_open, is_open):
        if n_open: return True, None, ""
        return is_open, no_update, no_update

    # 4. GUARDAR CATEGORÍA
    @app.callback(
        Output('add-category-alert', 'children'), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output("add-category-modal", "is_open", allow_duplicate=True),
        Output("category-name-input-small", "value", allow_duplicate=True), 
        Output(STORE_ID, "data", allow_duplicate=True), 
        Output('save-category-small-button', 'disabled'),
        Input('save-category-small-button', 'n_clicks'), 
        State('category-name-input-small', 'value'), 
        State('store-data-signal', 'data'),
        prevent_initial_call=True
    )
    def save_new_category(n, name, sig):
        if not n: raise PreventUpdate
        clean_name = name.strip()
        uid = int(current_user.id)
        try:
            success, msg = add_product_category_strict(clean_name, uid)
            if success:
                new_signal = {'type': 'inventory_update', 'ts': time.time()}
                return None, new_signal, False, "", show_msg(msg, "success"), False
            else:
                return dbc.Alert(msg, color="danger", dismissable=True), no_update, True, no_update, no_update, False
        except Exception as e: 
            return dbc.Alert(f"Error: {e}", color="danger", dismissable=True), no_update, True, no_update, no_update, False

    # 5. GRID
    @app.callback(
        Output('products-grid-container', 'children'),
        Input('store-inventory-snapshot', 'data'), 
        Input('product-search-input', 'value'), 
        Input('product-category-filter', 'value'), 
        Input('product-sort-select', 'value')
    )
    def update_grid_only(data, search, cat_filter, sort_val):
        if data is None: return []
        dff = pd.DataFrame(data)
        if dff.empty: return html.Div("No hay productos registrados.", className="text-center text-muted w-100 mt-4")

        if search: dff = dff[dff['name_x'].str.contains(search, case=False, na=False)]
        if cat_filter: dff = dff[dff['category_id'] == cat_filter]
        if sort_val == 'stock_asc': dff = dff.sort_values('stock')
        elif sort_val == 'price_desc': dff = dff.sort_values('price', ascending=False)
        else: dff = dff.sort_values('name_x')

        cards = []
        for _, r in dff.iterrows():
            stock = int(r['stock']); alert = int(r['alert_threshold'] or 0); inv_total = float(r.get('inv_total', 0))
            border_color = "danger" if stock <= alert and alert > 0 else "light"
            card = dbc.Col(html.Div([dbc.Card([dbc.CardBody([
                html.Div([html.H6(r['name_x'], className="text-truncate fw-bold mb-0"), html.Small(r['cat_name'], className="text-muted")], className="mb-2"),
                html.Div([html.Span(f"${r['price']:,.2f}", className="badge bg-light text-dark border"), html.Span(f"{stock} u.", className=f"badge bg-{ 'danger' if stock<=alert else 'success' } ms-1")]),
                html.Div([html.Small("Inv. Total: ", className="text-muted me-1", style={"fontSize": "0.75rem"}), html.Strong(f"${inv_total:,.2f}", className="text-secondary", style={"fontSize": "0.85rem"})], className="border-top pt-2 mt-1")
            ], className="p-3")], className=f"h-100 pos-card border-{border_color} product-card-hover hover-lift")], id={'type': 'product-card', 'index': int(r['product_id'])}, n_clicks=0, style={"cursor": "pointer", "transition": "0.4s"}, className="h-100"), xs=12, sm=6, md=6, lg=3, xl=3)
            cards.append(card)
        if not cards: return html.Div("No hay productos que coincidan.", className="text-center text-muted w-100 mt-4")
        return cards

    # 6. TABLA CATEGORÍAS
    @app.callback(
        Output('categories-manager-table', 'data'),
        Input('store-data-signal', 'data'),
        Input("add-category-modal", "is_open"),
        prevent_initial_call=True
    )
    def refresh_cat_manager_table(sig, is_open):
        if not is_open: raise PreventUpdate
        uid = int(current_user.id)
        df = load_categories(uid)
        records = []
        if not df.empty:
            df['is_active'] = df['is_active'].astype(bool)
            df = df[df['is_active'] == True].sort_values(by='name', key=lambda col: col.str.lower())
            for _, row in df.iterrows(): records.append({'name': row['name'], 'id': row['category_id'], 'delete': '🗑️'})
        return records

    # 7. CONFIRMAR BORRAR CATEGORÍA
    @app.callback(
        Output('category-delete-confirm-modal', 'is_open'),
        Output('store-category-id-to-delete', 'data'),
        Output('delete-cat-body-text', 'children'),
        Input('categories-manager-table', 'active_cell'),
        State('categories-manager-table', 'derived_viewport_data'),
        prevent_initial_call=True
    )
    def prompt_delete_category(cell, viewport_data):
        if not cell or not viewport_data: raise PreventUpdate
        if cell['column_id'] == 'delete':
            row_idx = cell['row']
            if row_idx < len(viewport_data):
                item = viewport_data[row_idx]
                return True, item['id'], f"¿Seguro que deseas eliminar la categoría '{item['name']}'?"
        raise PreventUpdate

    # 8. EJECUTAR BORRAR CATEGORÍA
    @app.callback(
        Output('category-delete-confirm-modal', 'is_open', allow_duplicate=True),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('add-category-alert', 'children', allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output('confirm-delete-category-button', 'disabled'),
        Input('confirm-delete-category-button', 'n_clicks'),
        State('store-category-id-to-delete', 'data'),
        State('store-data-signal', 'data'),
        prevent_initial_call=True
    )
    def execute_delete_category(n, cat_id, sig):
        if not n or not cat_id: raise PreventUpdate
        try:
            delete_category(cat_id, int(current_user.id))
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return False, new_signal, None, show_msg("Categoría eliminada", "success"), False
        except Exception as e:
            return False, no_update, dbc.Alert(f"Error: {e}", color="danger"), no_update, False

    @app.callback(Output('category-delete-confirm-modal', 'is_open', allow_duplicate=True), Input('cancel-delete-category-button', 'n_clicks'), prevent_initial_call=True)
    def cancel_delete_cat(n): return False

    # 9. GUARDAR PRODUCTO
    @app.callback(
        Output('add-product-alert', 'children'),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output("add-product-modal", "is_open", allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output('save-product-button', 'disabled'),
        Input('save-product-button', 'n_clicks'),
        [State('product-sku-input', 'value'), # <-- AGREGAR ESTO
        State('product-name-input', 'value'), 
         State('product-desc-input', 'value'), 
         State('product-category-dropdown', 'value'), State('product-price-input', 'value'), 
         State('product-cost-input', 'value'), State('product-stock-input', 'value'), 
         State('product-alert-input', 'value'), State('store-bom-cart', 'data'), 
         State('store-data-signal', 'data')],
        prevent_initial_call=True
    )
    def save_product_logic(n, sku, name, desc, cat, price, cost, stock, alert, bom, sig):
        if not n: raise PreventUpdate
        if not name or not cat: return dbc.Alert("Falta Nombre o Categoría", color="danger", className="py-1 small"), no_update, True, no_update, False
        
        uid = int(current_user.id)
        try:
            base_cost_val = float(cost or 0)
            price_val = float(price or 0)
            stock_val = float(stock or 0) 
            alert_val = int(alert or 0)
            
            with engine.connect() as conn:
                with conn.begin():
                    if stock_val > 0 and bom: validate_and_deduct_materials(conn, bom, stock_val, uid)
                    final_cost = base_cost_val
                    if bom: final_cost += sum(float(i.get('quantity', 0)) * float(i.get('unit_cost', 0)) for i in bom)
                    
                    pid = conn.execute(text("""
        INSERT INTO products (name, description, category_id, price, cost, stock, alert_threshold, user_id, is_active, sku) 
        VALUES (:n, :d, :c, :p, :co, :s, :a, :u, TRUE, :sku) 
        RETURNING product_id
    """), {"n": name, "d": desc, "c": cat, "p": price_val, "co": final_cost, "s": stock_val, "a": alert_val, "u": uid, "sku": sku}).scalar()
                    if bom: save_product_materials(conn, pid, {i['material_id']: i['quantity'] for i in bom}, uid)
            
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return None, new_signal, False, show_msg(f"Producto '{name}' guardado.", "success"), False
        except ValueError as ve: return dbc.Alert(str(ve), color="warning", className="py-1 small"), no_update, True, no_update, False
        except Exception as e: return dbc.Alert(f"Error BD: {e}", color="danger", className="py-1 small"), no_update, True, no_update, False

    # 10. DETALLE PRODUCTO
    @app.callback(
        Output('product-detail-modal', 'is_open'), 
        Output('detail-prod-title', 'children'), 
        Output('current-detail-product-id', 'data'), 
        Output('quick-stock-alert', 'children'),
        Output('detail-cat-display', 'children'),
        Output('detail-stock-display', 'children'),
        Output('detail-price-display', 'children'),
        Output('detail-cost-display', 'children'),
        Output('detail-desc-display', 'children'),
        Output('detail-sku-display', 'children'),
        [Input({'type': 'product-card', 'index': ALL}, 'n_clicks'), Input('close-detail-prod', 'n_clicks')], 
        prevent_initial_call=True
    )
    def open_detail(n_cards, n_close):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig_id = ctx.triggered[0]['prop_id']
        if 'close-detail' in trig_id: 
            return False, no_update, no_update, "", no_update, no_update, no_update, no_update, no_update, no_update
        if 'product-card' in trig_id:
            import json
            if not ctx.triggered[0]['value']: raise PreventUpdate
            pid = json.loads(trig_id.split('.')[0])['index']
            uid = int(current_user.id)
            prods = load_products(uid); cats = load_categories(uid)
            row = prods[prods['product_id'] == pid].iloc[0]
            sku_text = f"SKU: {row['sku']}" if pd.notna(row.get('sku')) and row['sku'] != "" else "Sin SKU"
            cat_name = "Sin Categoría"
            if not cats.empty and pd.notna(row['category_id']):
                c = cats[cats['category_id'] == int(row['category_id'])]
                if not c.empty: cat_name = c.iloc[0]['name']
            return True, row['name'], pid, "", cat_name, row['stock'], f"${row['price']:,.2f}", f"${row['cost']:,.2f}", row['description'] or "Sin descripción",sku_text
        raise PreventUpdate

    # 11. STOCK RÁPIDO
# 11. STOCK RÁPIDO (CON DEDUCCIÓN DE INSUMOS)
    # 11. STOCK RÁPIDO (CON DEDUCCIÓN DE INSUMOS Y RECALCULO DE COSTO PROMEDIO)
    @app.callback(
        Output('quick-stock-alert', 'children', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('detail-stock-display', 'children', allow_duplicate=True), 
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output('btn-quick-add-stock', 'disabled'),
        Input('btn-quick-add-stock', 'n_clicks'), 
        [State('quick-add-stock-input', 'value'), 
         State('current-detail-product-id', 'data'), 
         State('store-data-signal', 'data')],
        prevent_initial_call=True
    )
    def quick_add_stock(n, qty, pid, sig):
        if not n: raise PreventUpdate
        if not qty or float(qty) <= 0: 
            return dbc.Alert("Cantidad inválida", color="warning", className="py-1 small"), no_update, no_update, no_update, False
        
        uid = int(current_user.id)
        qty_to_add = float(qty)

        try:
            with engine.connect() as conn:
                with conn.begin(): # Inicia transacción atómica
                    # 1. Obtener la receta (BOM) y datos actuales del producto
                    linked_mats = get_linked_material_quantities(conn, pid, uid)
                    
                    # 2. Calcular el costo de producción ACTUAL (basado en precios actuales de MP)
                    prod_cost_now = 0.0
                    bom_list = []
                    if linked_mats:
                        bom_list = [{'material_id': mid, 'quantity': q} for mid, q in linked_mats.items()]
                        # Obtener mapa de costos actuales de los insumos
                        material_ids = [m['material_id'] for m in bom_list]
                        costs_map = get_material_costs_map(uid, material_ids)
                        # Suma de (cantidad usada * costo promedio actual del insumo)
                        prod_cost_now = sum(float(m['quantity']) * float(costs_map.get(m['material_id'], 0)) for m in bom_list)
                    
                    # 3. Validar y restar insumos de la base de datos
                    if bom_list:
                        # Esta función lanza ValueError si no hay suficiente materia prima
                        validate_and_deduct_materials(conn, bom_list, qty_to_add, uid)
                    
                    # 4. Obtener stock y costo actual del producto terminado para promediar
                    curr_prod = conn.execute(
                        text("SELECT stock, cost FROM products WHERE product_id = :p AND user_id = :u FOR UPDATE"),
                        {"p": pid, "u": uid}
                    ).fetchone()

                    old_stock = float(curr_prod[0] or 0)
                    old_cost = float(curr_prod[1] or 0)

                    # 5. Calcular el nuevo Costo Promedio Ponderado del producto
                    new_total_qty = old_stock + qty_to_add
                    if new_total_qty > 0:
                        # Fórmula: ((Stock Viejo * Costo Viejo) + (Stock Nuevo * Costo Nuevo)) / Stock Total
                        new_avg_cost = ((old_stock * old_cost) + (qty_to_add * prod_cost_now)) / new_total_qty
                    else:
                        new_avg_cost = prod_cost_now

                    # 6. Actualizar stock Y el nuevo costo promedio en la tabla products
                    conn.execute(
                        text("UPDATE products SET stock = :s, cost = :c WHERE product_id = :p AND user_id = :u"),
                        {"s": new_total_qty, "c": new_avg_cost, "p": pid, "u": uid}
                    )
                    
                    new_stock_final = new_total_qty

            # Enviamos señal de actualización para refrescar inventario de insumos y productos en todo el sistema
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            
            return (
                None, 
                new_signal, 
                f"{new_stock_final:g}", 
                show_msg(f"Stock actualizado (+{qty_to_add:g}) e insumos deducidos. Costo promedio actualizado.", "success"), 
                False
            )

        except ValueError as ve:
            # Error de stock insuficiente de insumos
            return dbc.Alert(str(ve), color="danger", className="py-1 small"), no_update, no_update, no_update, False
        except Exception as e:
            print(f"Error en quick_add_stock: {e}")
            return dbc.Alert("Error técnico al actualizar stock.", color="danger"), no_update, no_update, no_update, False

        except ValueError as ve:
            # Captura el error de "Stock insuficiente de [Insumo]" lanzado por validate_and_deduct_materials
            return dbc.Alert(str(ve), color="danger", className="py-1 small"), no_update, no_update, no_update, False
        except Exception as e:
            print(f"Error en quick_add_stock: {e}")
            return dbc.Alert("Error al actualizar stock.", color="danger"), no_update, no_update, no_update, False

    # 12. ABRIR EDICIÓN
    @app.callback(
        Output('product-edit-modal', 'is_open'), 
        Output('store-product-id-to-edit', 'data'), 
        Output('edit-product-sku', 'value'),     # <-- AGREGA ESTA LÍNEA
        Output('edit-product-name', 'value'),
        Output('edit-product-category', 'value'), 
        Output('edit-product-desc', 'value'), 
        Output('edit-product-price', 'value'), 
        Output('edit-product-stock', 'value'), 
        Output('edit-product-cost', 'value'),       
        Output('edit-product-alert', 'value'), 
        Output('edit-product-alert-input', 'value'),
        Output('store-edit-bom-cart', 'data'),      
        Output('product-detail-modal', 'is_open', allow_duplicate=True),
        Input('open-edit-from-detail', 'n_clicks'), 
        Input('cancel-edit-product-button', 'n_clicks'), 
        State('current-detail-product-id', 'data'), 
        prevent_initial_call=True
    )
    def open_edit_modal(n_open, n_cancel, pid):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        if 'cancel' in trig: 
            # Debemos devolver 13 valores. 
            # Contamos: 1 (False) + 11 (no_update) + 1 ([]) = 13
            return (
                False,      # product-edit-modal.is_open
                no_update,  # store-product-id-to-edit.data
                no_update,  # edit-product-sku.value
                no_update,  # edit-product-name.value
                no_update,  # edit-product-category.value
                no_update,  # edit-product-desc.value
                no_update,  # edit-product-price.value
                no_update,  # edit-product-stock.value
                no_update,  # edit-product-cost.value
                no_update,  # edit-product-alert.value
                no_update,  # edit-product-alert-input.value
                [],         # store-edit-bom-cart.data
                no_update   # product-detail-modal.is_open
            )
    
        if 'open-edit' in trig and pid:
            uid = int(current_user.id)
            with engine.connect() as conn:
                df = load_products(uid); row = df[df['product_id'] == pid].iloc[0]
                linked_mats = get_linked_material_quantities(conn, pid, uid) 
                edit_cart = []
                bom_cost_total = 0.0
                if linked_mats:
                    mat_ids = list(linked_mats.keys())
                    costs_map = get_material_costs_map(uid, mat_ids)
                    opts = get_raw_material_options(uid)
                    name_map = {o['value']: o['label'] for o in opts}
                    for mid, qty in linked_mats.items():
                        unit_cost = costs_map.get(mid, 0.0); qty_float = float(qty)
                        bom_cost_total += (qty_float * unit_cost)
                        edit_cart.append({'material_id': mid, 'name': name_map.get(mid, f"ID: {mid}"), 'quantity': qty_float, 'unit_cost': unit_cost})
                total_cost_db = float(row['cost'] or 0)
                base_cost_derived = round(max(0, total_cost_db - bom_cost_total), 4)
                return True, pid, row.get('sku', ''), row['name'], int(row['category_id']) if pd.notna(row['category_id']) else None, row['description'], row['price'], row['stock'], base_cost_derived, None, row['alert_threshold'], edit_cart, False
        raise PreventUpdate

    # 13. GUARDAR EDICIÓN
    @app.callback(
        Output('product-edit-modal', 'is_open', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('edit-product-alert', 'children'), 
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output('save-edited-product-button', 'disabled'),
        Input('save-edited-product-button', 'n_clicks'), 
        [State('store-product-id-to-edit', 'data'), 
         State('edit-product-sku', 'value'),
         State('edit-product-name', 'value'), 
         State('edit-product-desc', 'value'), 
         State('edit-product-category', 'value'), State('edit-product-price', 'value'), State('edit-product-stock', 'value'), 
         State('edit-product-cost', 'value'), State('edit-product-alert-input', 'value'), State('store-edit-bom-cart', 'data'), 
         State('store-data-signal', 'data')],
        prevent_initial_call=True
    )
    def save_edit_logic(n, pid,sku, name, desc, cat, price, new_stock_input, base_cost, alert_input, bom_cart, sig):
        if not n: raise PreventUpdate
        uid = int(current_user.id)
        new_stock = float(new_stock_input or 0)
        bom_total = sum([item['quantity'] * item['unit_cost'] for item in bom_cart]) if bom_cart else 0
        final_total_cost = (float(base_cost) if base_cost else 0) + bom_total
        data_update = {"name": name, "sku": sku, "description": desc, "category_id": cat, "price": price, "stock": new_stock, "cost": final_total_cost, "alert_threshold": alert_input}
        
        try:
            with engine.connect() as conn:
                with conn.begin():
                    old_stock = float(conn.execute(text("SELECT stock FROM products WHERE product_id = :p AND user_id = :u"), {"p": pid, "u": uid}).scalar() or 0)
                    old_recipe = get_linked_material_quantities(conn, pid, uid) 
                    new_recipe = {item['material_id']: float(item['quantity']) for item in bom_cart} if bom_cart else {}
                    all_mids = set(old_recipe.keys()) | set(new_recipe.keys())
                    deductions = []; restorations = {}
                    for mid in all_mids:
                        net_diff = (new_recipe.get(mid, 0.0) * new_stock) - (old_recipe.get(mid, 0.0) * old_stock)
                        if net_diff > 0: deductions.append({'material_id': mid, 'quantity': net_diff})
                        elif net_diff < 0: restorations[mid] = abs(net_diff)
                    if deductions: validate_and_deduct_materials(conn, deductions, 1.0, uid)
                    if restorations: restore_materials_for_product(conn, restorations, 1.0, uid)
                    update_product(conn, pid, data_update, uid)
                    save_product_materials(conn, pid, {item['material_id']: item['quantity'] for item in bom_cart}, uid)
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return False, new_signal, None, show_msg(f"Producto '{name}' actualizado.", "success"), False
        except Exception as e: return True, no_update, dbc.Alert(f"Error: {e}", color="danger"), no_update, False

    # 14. BORRAR PRODUCTO
    @app.callback(
        Output('product-delete-confirm-modal', 'is_open'), 
        Output('store-product-id-to-delete', 'data'),
        Output('product-delete-confirm-modal', 'children'),
        Input('open-delete-from-detail', 'n_clicks'), 
        Input('cancel-delete-product-button', 'n_clicks'), 
        State('current-detail-product-id', 'data'), 
        prevent_initial_call=True
    )
    def toggle_delete_modal(n_open, n_cancel, pid):
        if 'open-delete' in callback_context.triggered[0]['prop_id']: 
            modal_content = [
                dbc.ModalHeader("Confirmar Eliminación"),
                dbc.ModalBody([html.P("¿Seguro que deseas eliminar este producto?", className="fw-bold"), dbc.Alert("ℹ️ Los insumos utilizados en el stock actual SERÁN DEVUELTOS al inventario de materia prima.", color="info", className="small")]),
                dbc.ModalFooter([dbc.Button("Cancelar", id="cancel-delete-product-button", color="secondary"), dcc.Loading(dbc.Button("Eliminar y Restaurar Insumos", id="confirm-delete-product-button", color="danger"), type="circle")]),
            ]
            return True, pid, modal_content
        return False, no_update, no_update

    @app.callback(
        Output('product-delete-confirm-modal', 'is_open', allow_duplicate=True), 
        Output('product-detail-modal', 'is_open', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output('confirm-delete-product-button', 'disabled'),
        Input('confirm-delete-product-button', 'n_clicks'), 
        State('store-product-id-to-delete', 'data'), 
        State('store-data-signal', 'data'), 
        prevent_initial_call=True
    )
    def confirm_delete(n, pid, sig):
        if n and pid:
            delete_product_with_restore(pid, int(current_user.id))
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return False, False, new_signal, show_msg("Producto eliminado y stock restaurado", "success"), False
        raise PreventUpdate

    # 15. CARGAR COSTOS BOM
    @app.callback(Output('store-material-unit-costs', 'data'), Input('store-data-signal', 'data'))
    def load_costs(sig):
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        try:
            opts = get_raw_material_options(uid); ids = [i['value'] for i in opts]
            if not ids: return {}
            return {str(k): v for k, v in get_material_costs_map(uid, ids).items()}
        except: return {}

    # 16. BOM - CREAR
    @app.callback(
        Output('store-bom-cart', 'data'), Output('add-bom-material-dropdown', 'value'), Output('add-bom-quantity-input', 'value'), Output('add-bom-feedback-msg', 'children'),
        Input('btn-add-bom', 'n_clicks'), [State('add-bom-material-dropdown', 'value'), State('add-bom-quantity-input', 'value'), State('store-bom-cart', 'data'), State('store-material-unit-costs', 'data'), State('add-bom-material-dropdown', 'options')], prevent_initial_call=True
    )
    def add_bom_create(n, mid, qty, cart, costs, opts):
        if not mid or not qty: raise PreventUpdate
        new_cart = list(cart)
        existing_idx = next((index for (index, d) in enumerate(new_cart) if d["material_id"] == mid), None)
        try: qty_float = float(qty)
        except ValueError: return no_update, no_update, no_update, dbc.Alert("Cantidad inválida.", color="danger", duration=2000, className="py-1 small")
        if existing_idx is not None:
            new_cart[existing_idx]['quantity'] = float(new_cart[existing_idx]['quantity']) + qty_float
            msg = dbc.Alert("Cantidad actualizada.", color="info", duration=2000, className="py-1 small")
        else:
            cname = next((o['label'] for o in opts if o['value'] == mid), f"ID:{mid}")
            ucost = costs.get(str(mid), 0.0)
            new_cart.append({'material_id': mid, 'name': cname, 'quantity': qty_float, 'unit_cost': ucost})
            msg = None
        return new_cart, None, None, msg

    @app.callback(
        Output('bom-delete-confirm-modal', 'is_open'), 
        Output('store-bom-row-to-delete', 'data'), # Aquí ahora guardaremos el material_id
        Output('store-is-editing-bom', 'data'),
        Input('add-bom-table', 'active_cell'), 
        Input('edit-bom-table', 'active_cell'), 
        prevent_initial_call=True
    )
    def ask_delete_bom_row(cell_create, cell_edit):
        ctx = callback_context; trig = ctx.triggered[0]['prop_id']
        cell = cell_create if 'add-bom-table' in trig else cell_edit
        is_editing = True if 'edit-bom-table' in trig else False
        
        # IMPORTANTE: Usamos row_id en lugar de row
        if cell and cell['column_id'] == 'delete': 
            return True, cell['row_id'], is_editing 
        raise PreventUpdate

    @app.callback(
        Output('store-bom-cart', 'data', allow_duplicate=True), 
        Output('store-edit-bom-cart', 'data', allow_duplicate=True), 
        Output('bom-delete-confirm-modal', 'is_open', allow_duplicate=True),
        Input('confirm-delete-bom-row', 'n_clicks'), 
        State('store-bom-row-to-delete', 'data'), # Este ahora contiene el material_id
        State('store-is-editing-bom', 'data'), 
        State('store-bom-cart', 'data'), 
        State('store-edit-bom-cart', 'data'), 
        prevent_initial_call=True
    )
    def execute_delete_bom_row(n, target_id, is_editing, cart_create, cart_edit):
        if not n or target_id is None: raise PreventUpdate
        
        if is_editing:
            # Filtramos la lista: dejamos todos los que NO sean el target_id
            new_cart_edit = [item for item in cart_edit if item['material_id'] != target_id]
            return no_update, new_cart_edit, False
        else:
            # Filtramos para el carrito de creación
            new_cart_create = [item for item in cart_create if item['material_id'] != target_id]
            return new_cart_create, no_update, False

    @app.callback(Output('bom-delete-confirm-modal', 'is_open', allow_duplicate=True), Input('cancel-delete-bom-row', 'n_clicks'), prevent_initial_call=True)
    def cancel_delete_bom(n): return False

    @app.callback(Output('add-bom-table', 'data'), Output('lbl-total-cost-create', 'children'), Output('store-bom-cart', 'data', allow_duplicate=True), Input('store-bom-cart', 'data'), Input('add-bom-table', 'active_cell'), Input('product-cost-input', 'value'), prevent_initial_call=True)
    def ui_bom_create_and_calc(cart, cell, base_cost):
        rows = []; bom_cost = 0.0
        if not cart: return [], f"${(float(base_cost) if base_cost else 0):,.2f}", no_update
        for i in cart:
            try:
                mid = i.get('material_id')
                qty = float(i.get('quantity', 0)); unit = float(i.get('unit_cost', 0))
                total_line = qty * unit; bom_cost += total_line
                rows.append({
                    'id': mid, # <--- AGREGAR ESTO: Dash usará esto como identificador de fila
                    'name': i.get('name', 'N/A'), 
                    'quantity': qty, 
                    'total_display': f"${total_line:,.2f}", 
                    'delete': '🗑️'
                })
            except: continue
        return rows, f"${((float(base_cost) if base_cost else 0) + bom_cost):,.2f}", no_update

    # 17. BOM - EDITAR
    @app.callback(
        Output('store-edit-bom-cart', 'data', allow_duplicate=True), Output('edit-bom-material-dropdown', 'value'), Output('edit-bom-quantity-input', 'value'), Output('edit-bom-feedback-msg', 'children'),
        Input('btn-edit-add-bom', 'n_clicks'), [State('edit-bom-material-dropdown', 'value'), State('edit-bom-quantity-input', 'value'), State('store-edit-bom-cart', 'data'), State('store-material-unit-costs', 'data'), State('edit-bom-material-dropdown', 'options')], prevent_initial_call=True
    )
    def add_bom_edit(n, mid, qty, cart, costs, opts):
        if not mid or not qty: raise PreventUpdate
        try: qty_float = float(qty)
        except ValueError: return no_update, no_update, no_update, dbc.Alert("Cantidad inválida.", color="danger", duration=2000, className="py-1 small")
        cname = next((o['label'] for o in opts if o['value'] == mid), f"ID:{mid}")
        ucost = costs.get(str(mid), 0.0)
        new_cart = [i for i in cart if i['material_id'] != mid]
        new_cart.append({'material_id': mid, 'name': cname, 'quantity': qty_float, 'unit_cost': ucost})
        return new_cart, None, None, dbc.Alert(f"Receta para {cname} actualizada.", color="info", duration=2000, className="py-1 small")

    @app.callback(Output('edit-bom-table', 'data'), Output('lbl-total-cost-edit', 'children'), Output('store-edit-bom-cart', 'data', allow_duplicate=True), Input('store-edit-bom-cart', 'data'), Input('edit-bom-table', 'active_cell'), Input('edit-product-cost', 'value'), prevent_initial_call=True)
    def ui_bom_edit(cart, cell, base_cost):
        rows = []; bom_cost = 0.0
        if not cart: return [], f"${(float(base_cost) if base_cost else 0):,.2f}", no_update
        for i in cart:
            try:
                mid = i.get('material_id')
                qty = float(i.get('quantity', 0)); unit = float(i.get('unit_cost', 0))
                total_line = qty * unit; bom_cost += total_line
                rows.append({
                    'id': mid, # <--- AGREGAR ESTO
                    'name': i.get('name', 'N/A'), 
                    'quantity': qty, 
                    'cost_display': f"${unit:,.2f}", 
                    'total_display': f"${total_line:,.2f}", 
                    'delete': '🗑️'
                })
            except: continue
        return rows, f"${((float(base_cost) if base_cost else 0) + bom_cost):,.2f}", no_update
    
    # 18. SIMULADOR
    @app.callback([Output('price-simulator-modal', 'is_open'), Output('sim-modal-cost-alert', 'children'), Output('store-current-total-cost', 'data')], Input({'type': 'open-sim-button', 'index': ALL}, 'n_clicks'), State('lbl-total-cost-create', 'children'), State('lbl-total-cost-edit', 'children'), prevent_initial_call=True)
    def open_sim(n_clicks_list, cost_str_create, cost_str_edit):
        ctx = callback_context
        if not any(n_clicks_list): raise PreventUpdate
        cost_str = cost_str_edit if ctx.triggered_id and ('edit' in str(ctx.triggered_id) or 'edit' in str(ctx.triggered[0]['prop_id'])) else cost_str_create
        if not cost_str: cost_str = "$0.00"
        return True, f"Calculado sobre Costo Total: {cost_str}", cost_str.replace('$', '').replace(',', '')

    @app.callback([Output('lbl-sim-suggested-price', 'children'), Output('lbl-sim-profit', 'children')], [Input('sim-percentage-input', 'value')], State('store-current-total-cost', 'data'))
    def calc_sim(pct, raw_cost):
        c = float(raw_cost) if raw_cost else 0; p = float(pct) if pct else 0
        if p >= 100: return "Error", "El margen debe ser menor a 100%"
        try: sug = c / (1 - (p / 100))
        except: return "Error", "El margen debe ser menor a 100%"
        return f"${sug:,.2f}", f"Ganancia neta: ${(sug - c):,.2f}"

    @app.callback([Output('product-price-input', 'value'), Output('price-simulator-modal', 'is_open', allow_duplicate=True)], Input('use-suggested-price-button', 'n_clicks'), State('lbl-sim-suggested-price', 'children'), prevent_initial_call=True)
    def use_sim(n, sug_str):
        if n: return round(float(sug_str.replace('$', '').replace(',', '')), 2), False
        raise PreventUpdate

    @app.callback(Output('price-simulator-modal', 'is_open', allow_duplicate=True), Input('close-price-simulator-modal', 'n_clicks'), prevent_initial_call=True)
    def close_sim(n): return False

    # 19. MERMA
    @app.callback(Output('waste-product-modal', 'is_open'), Output('waste-qty-input', 'value'), Output('waste-notes-input', 'value'), Output('waste-alert', 'children'), Output('waste-reason-dropdown', 'options'), Input('open-waste-modal-btn', 'n_clicks'), Input('close-waste-modal', 'n_clicks'), State('waste-product-modal', 'is_open'), prevent_initial_call=True)
    def toggle_waste_modal(n_open, n_close, is_open):
        if 'open-waste' in callback_context.triggered[0]['prop_id']:
            uid = int(current_user.id); seed_default_loss_reasons(uid); opts = get_loss_reasons(uid)
            return True, None, "", None, opts
        return False, no_update, no_update, no_update, no_update

    @app.callback(
        Output('waste-product-modal', 'is_open', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('waste-alert', 'children', allow_duplicate=True), 
        Output('detail-stock-display', 'children', allow_duplicate=True),
        Output('waste-qty-input', 'value', allow_duplicate=True),
        Output('waste-reason-dropdown', 'value', allow_duplicate=True),
        Output('waste-notes-input', 'value', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output('confirm-waste-button', 'disabled'),
        Input('confirm-waste-button', 'n_clicks'),
        State('current-detail-product-id', 'data'),
        State('waste-qty-input', 'value'),
        State('waste-reason-dropdown', 'value'),
        State('waste-notes-input', 'value'),
        State('store-data-signal', 'data'),
        prevent_initial_call=True
    )
    def confirm_waste(n, pid, qty, reason_id, notes, sig):
        if not n: raise PreventUpdate
        if not qty or float(qty) <= 0: return True, no_update, dbc.Alert("Cantidad inválida", color="warning"), no_update, no_update, no_update, no_update, no_update, False
        try:
            success, msg = register_inventory_loss(user_id=current_user.id, item_type='product', item_id=pid, quantity=float(qty), reason_id=reason_id, notes=notes)
            if success:
                with engine.connect() as conn: new_stock = conn.execute(text("SELECT stock FROM products WHERE product_id=:p"), {"p":pid}).scalar()
                new_signal = {'type': 'inventory_update', 'ts': time.time()}
                return False, new_signal, None, new_stock, None, None, None, show_msg(f"Merma registrada: {msg}", "success"), False
            else: return True, no_update, dbc.Alert(f"Error: {msg}", color="danger"), no_update, no_update, no_update, no_update, no_update, False
        except Exception as e: return True, no_update, dbc.Alert(f"Error: {e}", color="danger"), no_update, no_update, no_update, no_update, no_update, False

    # 20. RAZONES MERMA
    @app.callback(Output("add-waste-reason-modal", "is_open"), Input("open-add-waste-reason", "n_clicks"), Input("save-new-waste-reason", "n_clicks"), State("add-waste-reason-modal", "is_open"), prevent_initial_call=True)
    def toggle_reason_modal(n_open, n_save, is_open):
        if 'open-add-waste-reason' in callback_context.triggered[0]['prop_id']: return True
        return is_open 

    @app.callback(
        Output("add-waste-reason-modal", "is_open", allow_duplicate=True),
        Output("waste-reason-dropdown", "options", allow_duplicate=True),
        Output("new-waste-reason-alert", "children"),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output("save-new-waste-reason", "disabled"),
        Input("save-new-waste-reason", "n_clicks"),
        State("new-waste-reason-name", "value"),
        prevent_initial_call=True
    )
    def save_new_reason(n, name):
        if not n: raise PreventUpdate
        if not name: return True, no_update, dbc.Alert("Nombre vacío", color="warning", className="py-1 small"), no_update, False
        uid = int(current_user.id)
        success, msg = add_loss_reason_strict(name, uid)
        if success:
            opts = get_loss_reasons(uid)
            return False, opts, None, show_msg("Razón creada", "success"), False
        else: return True, no_update, dbc.Alert(msg, color="danger", className="py-1 small"), no_update, False

    # ============================================================
    # CALLBACKS DE SERVICIOS
    # ============================================================

    # Asegurar que las tablas existen al cargar la app
    ensure_services_table()

    def _build_cost_table(cart):
        """Construye la tabla visual de ítems de costo."""
        if not cart:
            return html.P("Sin ítems de costo aún.", className="text-muted small fst-italic")
        rows = []
        for i, item in enumerate(cart):
            rows.append(dbc.Row([
                dbc.Col(html.Span(item['label'], className="small"), width=7),
                dbc.Col(html.Span(f"${float(item['amount']):,.2f}", className="small fw-bold text-end d-block"), width=3),
                dbc.Col(dbc.Button("✕", id={'type': 'del-service-cost', 'index': i},
                                   color="link", size="sm", className="text-danger p-0"), width=2),
            ], className="align-items-center border-bottom py-1 g-0"))
        return html.Div(rows)

    def _calc_total(cart):
        return sum(float(i.get('amount', 0)) for i in cart) if cart else 0.0

    def _margin_label(price, cost):
        try:
            p, c = float(price or 0), float(cost)
            if p > 0:
                margin = ((p - c) / p) * 100
                ganancia = p - c
                color = "text-success" if margin >= 0 else "text-danger"
                return html.Span(f"Margen: {margin:.1f}%  |  Ganancia: ${ganancia:,.2f}", className=f"small {color} fw-bold")
        except:
            pass
        return ""

    # S1. ABRIR/CERRAR MODAL NUEVO SERVICIO
    @app.callback(
        Output("add-service-modal", "is_open"),
        Output("service-name-input", "value"),
        Output("service-category-dropdown", "value"),
        Output("service-desc-input", "value"),
        Output("service-cost-label-input", "value", allow_duplicate=True),
        Output("service-cost-amount-input", "value", allow_duplicate=True),
        Output("store-service-cost-cart", "data", allow_duplicate=True),
        Output("service-price-input", "value", allow_duplicate=True),
        Output("add-service-alert", "children", allow_duplicate=True),
        Input("open-add-service-modal", "n_clicks"),
        Input("close-add-service-modal", "n_clicks"),
        Input("save-service-button", "n_clicks"),
        prevent_initial_call=True
    )
    def toggle_add_service_modal(n_open, n_close, n_save):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id']
        if "open-add-service-modal" in trig:
            return True, "", None, "", "", None, [], None, None
        return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update

    # S2. AGREGAR ÍTEM AL CARRITO DE COSTOS (CREAR)
    @app.callback(
        Output("store-service-cost-cart", "data"),
        Output("service-cost-label-input", "value"),
        Output("service-cost-amount-input", "value"),
        Input("btn-add-service-cost", "n_clicks"),
        State("service-cost-label-input", "value"),
        State("service-cost-amount-input", "value"),
        State("store-service-cost-cart", "data"),
        prevent_initial_call=True
    )
    def add_service_cost_item(n, label, amount, cart):
        if not n or not label or amount is None: raise PreventUpdate
        new_cart = list(cart or [])
        new_cart.append({'label': label.strip(), 'amount': float(amount)})
        return new_cart, "", None

    # S3. ELIMINAR ÍTEM DE COSTO (CREAR) con pattern matching
    @app.callback(
        Output("store-service-cost-cart", "data", allow_duplicate=True),
        Input({'type': 'del-service-cost', 'index': ALL}, 'n_clicks'),
        State("store-service-cost-cart", "data"),
        prevent_initial_call=True
    )
    def delete_service_cost_item(n_list, cart):
        ctx = callback_context
        if not ctx.triggered or not any(n_list): raise PreventUpdate
        import json
        idx = json.loads(ctx.triggered[0]['prop_id'].split('.')[0])['index']
        new_cart = [item for i, item in enumerate(cart) if i != idx]
        return new_cart

    # S4. RENDER TABLA + TOTALES + MARGEN (CREAR)
    @app.callback(
        Output("service-cost-table-container", "children"),
        Output("lbl-service-total-cost-create", "children"),
        Output("lbl-service-margin-create", "children"),
        Input("store-service-cost-cart", "data"),
        Input("service-price-input", "value"),
        prevent_initial_call=True
    )
    def render_service_cost_table_create(cart, price):
        total = _calc_total(cart)
        return _build_cost_table(cart), f"${total:,.2f}", _margin_label(price, total)

    # S5. GUARDAR NUEVO SERVICIO
    @app.callback(
        Output("add-service-alert", "children"),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output("add-service-modal", "is_open", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("save-service-button", "disabled"),
        Input("save-service-button", "n_clicks"),
        State("service-name-input", "value"),
        State("service-desc-input", "value"),
        State("service-category-dropdown", "value"),
        State("service-price-input", "value"),
        State("store-service-cost-cart", "data"),
        State("store-data-signal", "data"),
        prevent_initial_call=True
    )
    def save_service_callback(n, name, desc, cat, price, cost_items, sig):
        if not n: raise PreventUpdate
        if not name:
            return dbc.Alert("El nombre es obligatorio.", color="danger", className="py-1 small"), no_update, True, no_update, False
        uid = int(current_user.id)
        try:
            save_service(uid, name.strip(), desc, cat, float(price or 0), cost_items or [])
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return None, new_signal, False, show_msg(f"Servicio '{name}' creado.", "success"), False
        except Exception as e:
            return dbc.Alert(f"Error: {e}", color="danger", className="py-1 small"), no_update, True, no_update, False

    # S6. GRID DE SERVICIOS
    @app.callback(
        Output("services-grid-container", "children"),
        Input("store-data-signal", "data"),
        Input("product-tabs", "active_tab"),
    )
    def render_services_grid(sig, active_tab):
        if active_tab != "tab-services": raise PreventUpdate
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        ensure_services_table()
        df = load_services(uid)
        cats = load_categories(uid)
        if df.empty:
            return html.Div("No hay servicios registrados aún.", className="text-center text-muted w-100 mt-4")
        cat_map = {} if cats.empty else {r['category_id']: r['name'] for _, r in cats.iterrows()}
        cards = []
        for _, row in df.iterrows():
            try:
                items_df = load_service_cost_items(int(row['service_id']), uid)
                total_cost = float(items_df['amount'].sum()) if not items_df.empty else 0.0
            except:
                total_cost = 0.0
            price = float(row['price'])
            margin = ((price - total_cost) / price * 100) if price > 0 else 0
            cat_name = cat_map.get(row['category_id'], 'Sin Categoría')
            card = dbc.Col(dbc.Card([
                dbc.CardHeader([
                    html.H6(row['name'], className="mb-0 fw-bold text-truncate"),
                    html.Small(cat_name, className="text-muted")
                ], className="pos-card-header-dark pt-3"),
                dbc.CardBody([
                    html.P(row['description'] or "", className="small text-muted mb-2",
                           style={"minHeight": "2rem", "overflow": "hidden"}),
                    html.Div([
                        html.Div([html.Small("Costo Total:", className="text-muted"),
                                  html.Span(f"  ${total_cost:,.2f}", className="fw-bold")]),
                        html.Div([html.Small("Precio Venta:", className="text-muted"),
                                  html.Span(f"  ${price:,.2f}", className="fw-bold text-primary")]),
                        dbc.Badge(f"Margen: {margin:.1f}%",
                                  color="success" if margin >= 30 else ("warning" if margin >= 0 else "danger"),
                                  className="mt-1"),
                    ]),
                    html.Div([
                        dbc.Button("Editar", id={'type': 'edit-service-btn', 'index': int(row['service_id'])},
                                   color="warning", size="sm", outline=True, className="me-2 mt-2"),
                        dbc.Button("Eliminar", id={'type': 'delete-service-btn', 'index': int(row['service_id'])},
                                   color="danger", size="sm", outline=True, className="mt-2"),
                    ], className="d-flex mt-2"),
                ])
            ], className="pos-card h-100"), xs=12, sm=6, md=4, lg=3)
            cards.append(card)
        return cards

    # S7. ABRIR MODAL EDITAR SERVICIO
    @app.callback(
        Output("edit-service-modal", "is_open"),
        Output("store-service-id-to-edit", "data"),
        Output("edit-service-name-input", "value"),
        Output("edit-service-category-dropdown", "value"),
        Output("edit-service-desc-input", "value"),
        Output("edit-service-price-input", "value"),
        Output("store-edit-service-cost-cart", "data"),
        Input({'type': 'edit-service-btn', 'index': ALL}, 'n_clicks'),
        Input("cancel-edit-service-modal", "n_clicks"),
        Input("save-edit-service-button", "n_clicks"),
        prevent_initial_call=True
    )
    def open_edit_service_modal(n_list, n_cancel, n_save):
        ctx = callback_context
        if not ctx.triggered or not any(v for v in (n_list or []) if v): raise PreventUpdate
        trig = ctx.triggered[0]['prop_id']
        if 'cancel-edit-service-modal' in trig or 'save-edit-service-button' in trig:
            return False, no_update, no_update, no_update, no_update, no_update, no_update
        if 'edit-service-btn' in trig:
            import json
            sid = json.loads(trig.split('.')[0])['index']
            uid = int(current_user.id)
            df = load_services(uid)
            row = df[df['service_id'] == sid].iloc[0]
            items_df = load_service_cost_items(sid, uid)
            cart = [{'label': r['label'], 'amount': float(r['amount'])} for _, r in items_df.iterrows()]
            return True, sid, row['name'], row['category_id'], row['description'], float(row['price']), cart
        raise PreventUpdate

    # S8. AGREGAR ÍTEM AL CARRITO DE COSTOS (EDITAR)
    @app.callback(
        Output("store-edit-service-cost-cart", "data", allow_duplicate=True),
        Output("edit-service-cost-label-input", "value"),
        Output("edit-service-cost-amount-input", "value"),
        Input("btn-add-edit-service-cost", "n_clicks"),
        State("edit-service-cost-label-input", "value"),
        State("edit-service-cost-amount-input", "value"),
        State("store-edit-service-cost-cart", "data"),
        prevent_initial_call=True
    )
    def add_edit_service_cost_item(n, label, amount, cart):
        if not n or not label or amount is None: raise PreventUpdate
        new_cart = list(cart or [])
        new_cart.append({'label': label.strip(), 'amount': float(amount)})
        return new_cart, "", None

    # S9. ELIMINAR ÍTEM DE COSTO (EDITAR)
    @app.callback(
        Output("store-edit-service-cost-cart", "data", allow_duplicate=True),
        Input({'type': 'del-edit-service-cost', 'index': ALL}, 'n_clicks'),
        State("store-edit-service-cost-cart", "data"),
        prevent_initial_call=True
    )
    def delete_edit_service_cost_item(n_list, cart):
        ctx = callback_context
        if not ctx.triggered or not any(n_list): raise PreventUpdate
        import json
        idx = json.loads(ctx.triggered[0]['prop_id'].split('.')[0])['index']
        return [item for i, item in enumerate(cart) if i != idx]

    def _build_edit_cost_table(cart):
        if not cart:
            return html.P("Sin ítems de costo aún.", className="text-muted small fst-italic")
        rows = []
        for i, item in enumerate(cart):
            rows.append(dbc.Row([
                dbc.Col(html.Span(item['label'], className="small"), width=7),
                dbc.Col(html.Span(f"${float(item['amount']):,.2f}", className="small fw-bold text-end d-block"), width=3),
                dbc.Col(dbc.Button("✕", id={'type': 'del-edit-service-cost', 'index': i},
                                   color="link", size="sm", className="text-danger p-0"), width=2),
            ], className="align-items-center border-bottom py-1 g-0"))
        return html.Div(rows)

    # S10. RENDER TABLA + TOTALES + MARGEN (EDITAR)
    @app.callback(
        Output("edit-service-cost-table-container", "children"),
        Output("lbl-service-total-cost-edit", "children"),
        Output("lbl-service-margin-edit", "children"),
        Input("store-edit-service-cost-cart", "data"),
        Input("edit-service-price-input", "value"),
        prevent_initial_call=True
    )
    def render_service_cost_table_edit(cart, price):
        total = _calc_total(cart)
        return _build_edit_cost_table(cart), f"${total:,.2f}", _margin_label(price, total)

    # S11. GUARDAR EDICIÓN SERVICIO
    @app.callback(
        Output("edit-service-alert", "children"),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output("edit-service-modal", "is_open", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("save-edit-service-button", "disabled"),
        Input("save-edit-service-button", "n_clicks"),
        State("store-service-id-to-edit", "data"),
        State("edit-service-name-input", "value"),
        State("edit-service-desc-input", "value"),
        State("edit-service-category-dropdown", "value"),
        State("edit-service-price-input", "value"),
        State("store-edit-service-cost-cart", "data"),
        State("store-data-signal", "data"),
        prevent_initial_call=True
    )
    def save_edit_service_callback(n, sid, name, desc, cat, price, cost_items, sig):
        if not n: raise PreventUpdate
        if not name:
            return dbc.Alert("El nombre es obligatorio.", color="danger", className="py-1 small"), no_update, True, no_update, False
        uid = int(current_user.id)
        try:
            update_service(sid, uid, name.strip(), desc, cat, float(price or 0), cost_items or [])
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return None, new_signal, False, show_msg(f"Servicio '{name}' actualizado.", "success"), False
        except Exception as e:
            return dbc.Alert(f"Error: {e}", color="danger", className="py-1 small"), no_update, True, no_update, False

    # S12. CONFIRMAR BORRAR SERVICIO
    @app.callback(
        Output("service-delete-confirm-modal", "is_open"),
        Output("store-service-id-to-delete", "data"),
        Input({'type': 'delete-service-btn', 'index': ALL}, 'n_clicks'),
        Input("cancel-delete-service-button", "n_clicks"),
        prevent_initial_call=True
    )
    def toggle_delete_service_modal(n_list, n_cancel):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id']
        if 'cancel-delete-service' in trig:
            return False, no_update
        if 'delete-service-btn' in trig and any(v for v in (n_list or []) if v):
            import json
            sid = json.loads(trig.split('.')[0])['index']
            return True, sid
        raise PreventUpdate

    # S13. EJECUTAR BORRAR SERVICIO
    @app.callback(
        Output("service-delete-confirm-modal", "is_open", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("confirm-delete-service-button", "disabled"),
        Input("confirm-delete-service-button", "n_clicks"),
        State("store-service-id-to-delete", "data"),
        State("store-data-signal", "data"),
        prevent_initial_call=True
    )
    def confirm_delete_service(n, sid, sig):
        if not n or not sid: raise PreventUpdate
        uid = int(current_user.id)
        try:
            delete_service(sid, uid)
            new_signal = {'type': 'inventory_update', 'ts': time.time()}
            return False, new_signal, show_msg("Servicio eliminado.", "success"), False
        except Exception as e:
            return False, no_update, show_msg(f"Error: {e}", "error"), False