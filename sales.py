# sales.py
import dash_bootstrap_components as dbc
from dash import dcc, html, dash_table, callback_context, no_update, ALL
from dash.dependencies import Input, Output, State
from dash.exceptions import PreventUpdate
import pandas as pd
from flask_login import current_user
from datetime import datetime
from sqlalchemy import text
import base64
import io
import uuid 
import time

from app import app
from ui_helper import show_msg, STORE_ID  # <--- IMPORTANTE

from database import (
    engine, load_products, load_categories, get_clients, get_channels, 
    register_sale, load_sales, update_stock, delete_ticket, update_ticket_sale,
    add_client, add_channel, get_full_stock_map  # <--- AGREGA ESTA ÚLTIMA
)

def clean_string(val):
    """Limpia espacios extra y estandariza a minúsculas para comparaciones precisas."""
    if pd.isna(val): return ""
    return str(val).strip().lower()

def get_layout():
    label_style = {"fontSize": "0.75rem", "marginBottom": "2px", "fontWeight": "bold", "color": "#6c757d"}
    return html.Div(className="p-3", children=[
        
        # --- STORES ---
        dcc.Store(id='store-error-df', data=None),
        dcc.Store(id='cart-store', data=[]), 
        dcc.Store(id='products-info-store', data={}), 
        dcc.Store(id='channels-info-store', data={}),
        dcc.Store(id='sale-success-signal', data=0),
        dcc.Store(id='selected-invoice-id', data=None),
        dcc.Store(id='client-timestamp-store'),
        
        # --- NUEVO MODAL: CONFIRMAR IMPORTACIÓN ---
        # --- PANEL DE VALIDACIÓN DE IMPORTACIÓN (Aparece tras subir archivo) ---
        # Store para guardar los datos válidos antes de la confirmación
        dcc.Store(id='store-valid-sales-data', data=[]),
        # Store para guardar el estado del stock (True/False)
        dcc.Store(id='store-update-stock-flag', data=False),

        # --- MODAL 1: DETALLES DE VENTA (INFO + ACCIONES) ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Detalle del Ticket"), close_button=True),
            dbc.ModalBody(id="info-modal-content"),
            dbc.ModalFooter([
                dbc.Button([html.I(className="bi bi-trash me-2"), "Anular Venta"], id="btn-open-delete", color="danger", outline=True, className="me-auto"),
                dbc.Button([html.I(className="bi bi-pencil me-2"), "Editar"], id="btn-open-edit", color="primary", className="ms-2"),
                dbc.Button("Cerrar", id="btn-close-info", color="secondary", className="ms-2")
            ])
        ], id="modal-sale-info", is_open=False, size="lg", scrollable=True),

        # --- MODAL 1.5: EDITAR TICKET ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Editar Información Completa del Ticket")),
            dbc.ModalBody([
                html.Div(id="edit-ticket-feedback"),
                
                # --- PARTE 1: METADATOS GLOBALES ---
                dbc.Row([
                    dbc.Col([
                        dbc.Label("Fecha de Venta:", className="small fw-bold"),
                        dcc.DatePickerSingle(
                            id='edit-sale-date',
                            min_date_allowed=datetime(2020, 1, 1),
                            max_date_allowed=datetime(2030, 12, 31),
                            initial_visible_month=datetime.now(),
                            display_format='YYYY-MM-DD',
                            className="modern-datepicker-small w-100"
                        ),
                    ], width=6),
                    dbc.Col([
                        dbc.Label("Canal de Venta:", className="small fw-bold"),
                        dcc.Dropdown(id="edit-channel-dropdown", options=[], placeholder="Canal...", className="modern-input"),
                    ], width=6),
                ], className="mb-3"),

                dbc.Row([
                    dbc.Col([
                        dbc.Label("Cliente:", className="small fw-bold"),
                        dcc.Dropdown(id="edit-client-dropdown", options=[], placeholder="Cliente...", className="modern-input"),
                    ], width=12),
                ], className="mb-3"),

                dbc.Row([
                    dbc.Col([
                        dbc.Label("Método de Pago:", className="small fw-bold"),
                        dbc.Select(id="edit-payment-method", options=[
                            {"label": "💵 Efectivo", "value": "Efectivo"},
                            {"label": "💳 Tarjeta", "value": "Tarjeta"},
                            {"label": "🏦 Transferencia", "value": "Transferencia"},
                            {"label": "🔗 Link de Pago", "value": "Link de Pago"},
                        ])
                    ], width=6),
                    dbc.Col([
                        dbc.Label("Recibido ($):", className="small fw-bold"),
                        dbc.Input(id="edit-cash-received", type="number", min=0)
                    ], width=6, id="edit-cash-col"),
                ], className="mb-3"),
                
                dbc.Label("Notas del Ticket:", className="small fw-bold"),
                dbc.Textarea(id="edit-notes", placeholder="Notas...", rows=2, className="mb-3"),
                
                # --- PARTE 2: PRODUCTOS Y DESCUENTOS ---
                html.Hr(),
                html.H6([html.I(className="bi bi-box-seam me-2"), "Productos y Cantidades"], className="fw-bold mb-3"),
                html.Div([
                    dbc.Row([
                        dbc.Col(html.Small("Producto", className="text-muted fw-bold"), width=5),
                        dbc.Col(html.Small("Cant.", className="text-muted fw-bold text-center"), width=3),
                        dbc.Col(html.Small("Desc. ($)", className="text-muted fw-bold text-center"), width=4),
                    ], className="mb-2 px-2")
                ]),
                html.Div(id="edit-items-container", className="border rounded p-2 bg-light")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-edit-ticket", color="secondary", outline=True),
                dcc.Loading(
                    dbc.Button("Guardar Cambios", id="btn-save-edit-ticket", color="success", className="fw-bold px-4"),
                    type="circle"
                )
            ])
        ], id="modal-edit-ticket", is_open=False, size="lg"),

        # --- MODAL 2: CONFIRMAR BORRADO ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Anulación", className="bg-danger text-white"),
            dbc.ModalBody([
                html.H5("¿Estás seguro de anular este ticket?", className="text-danger"),
                html.P("Esta acción es irreversible:", className="fw-bold mt-3"),
                html.Ul([
                    html.Li("Se eliminará el registro financiero completo."),
                    html.Li("Se RESTAURARÁ el stock de todos los productos.")
                ])
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-delete", color="secondary"),
                dcc.Loading(
                    dbc.Button("Sí, Anular Ticket", id="btn-confirm-delete", color="danger", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-delete-confirm", is_open=False, centered=True),

        # --- NUEVO MODAL: CREAR CLIENTE RÁPIDO ---
        dbc.Modal([
            dbc.ModalHeader("Nuevo Cliente Rápido"),
            dbc.ModalBody([
                dbc.Label("Nombre *"),
                dbc.Input(id="quick-client-name", placeholder="Nombre del cliente", className="mb-2"),
                dbc.Label("Teléfono (Opcional)"),
                dbc.Input(id="quick-client-phone", placeholder="Teléfono", className="mb-2"),
                dbc.Label("Email (Opcional)"),
                dbc.Input(id="quick-client-email", placeholder="Email"),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-quick-client", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar y Usar", id="btn-save-quick-client", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-quick-client", is_open=False, centered=True, zIndex=1060),

        # --- NUEVO MODAL: CREAR CANAL RÁPIDO ---
        dbc.Modal([
            dbc.ModalHeader("Nuevo Canal Rápido"),
            dbc.ModalBody([
                dbc.Label("Nombre del Canal *"),
                dbc.Input(id="quick-channel-name", placeholder="Ej: Instagram, Feria X", className="mb-2"),
                dbc.Label("Comisión Variable (%)"),
                dbc.Input(id="quick-channel-pct", type="number", placeholder="0", value=0),
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-cancel-quick-channel", size="sm", color="secondary"),
                dcc.Loading(
                    dbc.Button("Guardar y Usar", id="btn-save-quick-channel", size="sm", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-quick-channel", is_open=False, centered=True, zIndex=1060),
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Errores Detectados"), className="bg-warning"),
            dbc.ModalBody(id="modal-error-body-content"),
            dbc.ModalFooter([
                dbc.Button("Volver a Corregir", id="btn-return-to-editor", color="secondary"),
                # Agregamos Loading al botón de importación forzada
                dcc.Loading(
                    dbc.Button("Importar solo las válidas", id="btn-force-import-valid", color="primary", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-confirm-errors", is_open=False, centered=True),

        # --- MODAL 3: COBRO (CHECKOUT) ---
        dbc.Modal([
    dbc.ModalHeader(
        dbc.ModalTitle([
            "Finalizar Venta",
            html.Span(id="lbl-header-subtotal", className="ms-md-3 text-muted", style={"fontSize": "0.8rem"})
        ]),
        close_button=True, className="py-1 bg-light" # py-1 reduce altura del header
    ),
    
    dbc.ModalBody([
        html.Div(id="checkout-feedback"),
        
        # Reducimos márgenes de fila (mb-2 en lugar de mb-3)
        dbc.Row([
            dbc.Col([
                dbc.Label("Cliente:", className="small fw-bold mb-0", style={"fontSize": "0.75rem"}),
                dbc.Row([
                    dbc.Col(dcc.Dropdown(id='sale-client-dropdown', placeholder="Consumidor Final", className="sm-dropdown", maxHeight=120), className="pe-1"),
                    dbc.Col(dbc.Button("+", id="btn-open-quick-client", color="outline-primary", size="sm", style={"height": "32px"}), width="auto", className="ps-0")
                ], className="g-0 align-items-center"),
            ], width=6),
            
            dbc.Col([
                dbc.Label("Canal *:", className="small fw-bold mb-0", style={"fontSize": "0.75rem"}),
                dbc.Row([
                    dbc.Col(dcc.Dropdown(id='sale-channel-dropdown', placeholder="Seleccionar...", className="sm-dropdown", maxHeight=120), className="pe-1"),
                    dbc.Col(dbc.Button("+", id="btn-open-quick-channel", color="outline-primary", size="sm", style={"height": "32px"}), width="auto", className="ps-0")
                ], className="g-0 align-items-center"),
            ], width=6),
        ], className="mb-2"), # Margen reducido
        
        html.Div(id="channel-fee-info", className="text-end text-muted fst-italic mb-1", style={"fontSize": "0.65rem"}),
        html.Hr(className="my-1"), # Hr más delgado

        # FILA 2: ESTRUCTURA DIVIDIDA (Más compacta)
        dbc.Row([
            dbc.Col([
                dbc.Row([
                    dbc.Col([
                        dbc.Label(["Recargo (%): ", html.I(className="bi bi-info-circle", id="tt-fee")], style={"fontSize": "0.75rem"}, className="mb-0"),
                        dbc.Input(id='sale-payment-fee', type='number', min=0, placeholder="0", size="sm"),
                    ], width=12)
                ], className="mb-1"),

                dbc.Row([
                    dbc.Col([
                        dbc.Switch(id="sale-absorb-fee", label="Asumir gasto", value=False, style={"fontSize": "0.7rem"}, className="fw-bold")
                    ], width=12)
                ], className="mb-1"),

                dbc.Row([
                    dbc.Col([
                        dbc.Label("Descuento:", style={"fontSize": "0.75rem"}, className="mb-0"),
                        dbc.InputGroup([
                            dbc.Input(id='sale-discount', type='number', min=0, placeholder="0", size="sm"),
                            dbc.Select(
                                id="sale-discount-type",
                                options=[{"label": "$", "value": "fixed"}, {"label": "%", "value": "percent"}],
                                value="fixed",
                                size="sm",
                                style={"maxWidth": "60px", "flex": "none"}
                            ),
                        ], size="sm"),
                    ], width=12)
                ]),
            ], width=7, className="pe-2 border-end"),

            dbc.Col([
                html.Div([
                    html.Small("TOTAL A COBRAR", className="text-success fw-bold d-block mb-1", style={"fontSize": "0.75rem", "letterSpacing": "0.5px"}),
                    html.H3("$ 0.00", id='lbl-total-final', className="text-success fw-bold m-0", style={"fontSize": "1.8rem"})
                ], className="total-glass-box h-100 d-flex flex-column justify-content-center align-items-center p-3 text-center")
            ], width=5),
        ], className="mb-2"),

        dbc.Label("Notas:", style={"fontSize": "0.75rem"}, className="mb-0"),
        dbc.Textarea(id='sale-notes', placeholder="Opcional...", rows=1, className="mb-2", style={"fontSize": "0.8rem"}),
        
        # MÉTODO DE PAGO
        html.Div([
            dbc.RadioItems(
                id="sale-payment-method",
                options=[
                        {"label": "💵 Efec.", "value": "Efectivo"},
                        {"label": "💳 Tarj.", "value": "Tarjeta"},
                        {"label": "🏦 Trans.", "value": "Transferencia"},
                        {"label": "🔗 Link", "value": "Link de Pago"},
                    ],
                value="Efectivo", inline=True, className="small mb-1", style={"fontSize": "0.8rem"}
            ),
        ]),

        # CAMBIO (Solo si es efectivo)
        dbc.Collapse([
            dbc.Row([
                dbc.Col([
                    dbc.InputGroup([
                        dbc.InputGroupText("$", className="py-0"),
                        dbc.Input(id="sale-cash-received", type="number", placeholder="Recibido", size="sm", className="fw-bold"),
                    ], size="sm")
                ], width=6),
                dbc.Col([
                    html.Div([
                        html.Small("CAMBIO: ", className="text-muted small"),
                        html.Span("$ 0.00", id="sale-change-due", className="text-primary fw-bold")
                    ], className="text-end border rounded px-2 bg-light", style={"lineHeight": "30px"})
                ], width=6),
            ], className="g-1 align-items-center"),
        ], id="collapse-cash-payment", is_open=True),

            ], className="px-4 py-3"),
            
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="btn-close-modal", color="light", size="md", className="rounded-pill px-4 fw-bold text-muted", n_clicks=0),
                dcc.Loading(
                    dbc.Button("CONFIRMAR PAGO", id="btn-finalize-sale", className="btn-glow-success px-5", n_clicks=0),
                    type="circle"
                )
            ], className="py-3 bg-white border-top-0")
        ], id="modal-checkout", is_open=False, size="lg", backdrop="static", centered=True),

        
        # --- TABS ---
        dbc.Tabs(id="sales-tabs", active_tab="tab-pos", className="small mb-2", children=[
            dbc.Tab(label="Nueva Venta", tab_id="tab-pos", label_style={"padding": "5px 15px"}, children=[
                html.Div(className="pt-2", children=[
                    dbc.Row(className="g-2", children=[
                        # COLUMNA 1: SELECCIÓN (Crecida a ~42%)
                        dbc.Col(width=12, md=5, children=[
                            dbc.Card(className="pos-card", children=[
                                dbc.CardHeader("1. CONFIGURACIÓN", className="pos-card-header-dark"),
                                dbc.CardBody(className="p-3", children=[
                                    # Ubicación
                                    html.Label("Punto de Venta (Origen):", style=label_style),
                                    dcc.Dropdown(
                                        id='sale-location-source', 
                                        options=[],
                                        value='MAIN',  # <--- CAMBIO: Ponemos 'MAIN' directamente
                                        className="mb-3 sm-dropdown modern-input",
                                        clearable=False # Recomendado para que siempre haya un origen seleccionado
                                    ),
                                    
                                    # Producto
                                    html.Label("Seleccionar Producto:", style=label_style),
                                    dcc.Dropdown(
                                        id='sale-product-dropdown', 
                                        placeholder="Buscar por nombre...", 
                                        optionHeight=35, # Altura de cada fila en píxeles
                                        className="mb-2 sm-dropdown modern-input",
                                        # --- ESTO LIMITA LA ALTURA ---
                                        style={"fontSize": "1rem"},
                                        # Esta propiedad 'custom' afecta al contenedor de las opciones:
                                        maxHeight=150 # 150px equivale aprox a 4-5 opciones si cada una mide 35px
                                    ),
                                    
                                    # Cantidad y Botón
                                    dbc.Row(className="g-2 align-items-end", children=[
                                        dbc.Col(width=4, children=[
                                            html.Label("Cantidad:", style=label_style),
                                            dbc.Input(id='sale-quantity', type='number', min=1, value=1, size="md", className="text-center modern-input"),
                                        ]),
                                        dbc.Col(width=8, children=[
                                            dbc.Button([html.I(className="bi bi-cart-plus me-2"), "AÑADIR"],
                                                id='btn-add-to-cart', className="btn-glow-success w-100"
                                            ),
                                        ])
                                    ]),
                                    
                                    html.Div(id="stock-warning-msg", className="text-danger mt-2 small", style={"textAlign": "center", "fontWeight": "500"}),
                                    html.Hr(className="my-3"),
                                    html.Div(id="lbl-source-info", className="text-muted fst-italic", style={"fontSize": "0.7rem", "textAlign": "center"})
                                ])
                            ])
                        ]),

                        # COLUMNA 2: CARRITO (Reducida a ~58%)
                        dbc.Col(width=12, md=7, children=[
                            dbc.Card(className="pos-card", children=[
                                dbc.CardHeader(
                                    dbc.Row(className="align-items-center g-0", children=[
                                        dbc.Col(html.Span([html.I(className="bi bi-cart3 me-2"), "PRODUCTOS EN CARRITO"], className="ms-1"), className="fw-bold small"),
                                        dbc.Col(html.Div(id="lbl-cart-preview", className="badge bg-white text-primary rounded-pill px-3 py-1 shadow-sm"), width="auto")
                                    ]),
                                    className="pos-card-header-brand list-group-item-success"
                                ),
                                dbc.CardBody(className="p-0", children=[
                                    html.Div(id='sale-feedback-main'), 
                                    html.Div(style={'maxHeight': 'calc(100vh - 400px)', 'overflowY': 'auto'}, children=[
                                        dash_table.DataTable(
                                            id='cart-table',
                                            columns=[
                                                {'name': 'Nombre', 'id': 'name'},
                                                {'name': 'Cant.', 'id': 'quantity'},
                                                {'name': 'Total', 'id': 'total_display'},
                                                {'name': '', 'id': 'delete', 'presentation': 'markdown'}
                                            ],
                                            style_as_list_view=True,
                                            fixed_rows={'headers': True},
                                            style_table={'minWidth': '100%'},
                                            style_cell={'textAlign': 'left', 'padding': '8px', 'fontSize': '0.85rem'},
                                            style_header={'backgroundColor': '#f8f9fa', 'fontWeight': 'bold', 'fontSize': '0.8rem'},
                                            data=[]
                                        ),
                                        html.Div(id='cart-empty-msg', className="text-center text-muted mt-5", children=[
                                            html.Div(html.I(className="bi bi-cart-x", style={"fontSize": "2rem"}), className="mb-2"),
                                            html.Small("El carrito está vacío", className="fw-light")
                                        ])
                                    ])
                                ]),
                                dbc.CardFooter(className="bg-light p-3 border-top-0", children=[
                                    dbc.Button([html.I(className="bi bi-cash-coin me-2"), "PROCEDER AL PAGO"],
                                        id="btn-open-checkout", className="btn-glow-success w-100", disabled=True
                                    )
                                ])
                            ])
                        ])
                    ])
                ])
            ]),

            dbc.Tab(label="Historial de Tickets", tab_id="tab-history", label_style={"fontWeight": "bold"}, children=[
                html.Div(className="p-3 bg-white shadow-sm rounded mt-3", children=[
                    dbc.Accordion([
                        dbc.AccordionItem([
                            html.Div([
                                html.H6([html.I(className="bi bi-info-circle-fill me-2"), "Guía de Importación Correcta"], className="fw-bold mb-2 text-primary"),
                                html.P("Sigue estos pasos para un registro masivo exitoso:", className="small mb-1"),
                                html.Ol([
                                    html.Li("Descarga la plantilla oficial."),
                                    html.Li("Puedes usar el nombre o el SKU. Usa preferiblemente el SKU (Código) del producto para evitar errores de nombre."),
                                    html.Li("Asegúrate de que la fecha tenga el formato AAAA-MM-DD (Ej: 2024-05-20)."),
                                    html.Li("Si el cliente o canal no existen, el sistema los dejará como 'Venta Directa'."),
                                    html.Li("Cuando ya todo este correcto, sube el archivo."),
                                    html.Li("Abajo aparecera un cuadro de dicion y luego puedes importar la data.")
                                ], className="small text-muted mb-3"),
                                
                                # Botones de Acción
                               dbc.Stack([
                                    # Componente invisible que gestiona la descarga física del archivo
                                    dcc.Download(id="download-sales-template"), 
                                    
                                    # Botón envuelto en Loading
                                    dcc.Loading(
                                        dbc.Button([html.I(className="fas fa-file-download me-2"), "Descargar Plantilla"],
                                                id="btn-download-sales-template", color="success", size="sm", className="fw-bold"),
                                        type="circle"
                                    ),
                                    
                                    dcc.Download(id="download-sales-errors"),
                                    dbc.Button([html.I(className="fas fa-exclamation-triangle me-2"), "Descargar Reporte de Errores"],
                                            id="btn-download-errors", color="danger", size="sm", className="fw-bold", style={"display": "none"}),
                                ], direction="horizontal", gap=2, className="mb-3"),

                                dcc.Upload(
                                    id='upload-sales-data',
                                    children=html.Div(['Arrastra tu archivo o ', html.A('Selecciónalo', className="fw-bold text-primary")]),
                                    style={
                                        'width': '100%', 'height': '60px', 'lineHeight': '60px',
                                        'borderWidth': '1px', 'borderStyle': 'dashed', 'borderRadius': '5px',
                                        'textAlign': 'center', 'cursor': 'pointer', 'backgroundColor': '#f8f9fa'
                                    },
                                    multiple=False
                                ),
                                # dbc.Switch(id="upload-sales-update-stock", label="Descontar stock automáticamente", value=False, className="mt-3 fw-bold text-muted small"),
                                html.Div(id='upload-sales-output', className="mt-2")
                            ])
                        ], title="📥 Importar Ventas Masivas (Excel)")

                    ], start_collapsed=True, className="mb-4"),

                    html.Div(id="container-import-validation", style={"display": "none"}, children=[
                    dbc.Card(className="shadow-sm border-primary mb-4", children=[
                        dbc.CardHeader(className="bg-primary text-white d-flex justify-content-between align-items-center py-2", children=[
                            html.H5([html.I(className="bi bi-pencil-square me-2"), "Editor de Validación de Datos"], className="mb-0 fs-6"),
                            dbc.Button("X Cancelar", id="btn-abort-import", color="light", size="sm", outline=True)
                        ]),
                        dbc.CardBody([
                            html.Div([
                                html.P([
                                    html.I(className="bi bi-info-circle-fill me-2 text-primary"),
                                    html.B("¿Cómo editar?: "), "Haz doble clic sobre cualquier celda blanca para corregir el texto. (El error aparece en la ultima columa)",
                                    "Al terminar, presiona ", html.Span("Re-Validar Cambios", className="badge bg-warning text-dark"), 
                                    " para verificar si el error desapareció."
                                ], className="small mb-2"),
                            ], className="bg-light p-2 rounded border mb-3"),
                            html.Div(id="validation-summary-text", className="mb-3"),
                            
                            # La tabla de edición en vivo
                            dash_table.DataTable(
                                id='table-import-editor',
                                columns=[
                                    {"name": "SKU", "id": "sku", "editable": True},
                                    {"name": "Nombre", "id": "nombre", "editable": True},
                                    {"name": "Categoría", "id": "categoria", "editable": True},
                                    {"name": "Cant.", "id": "cantidad", "editable": True, "type": "numeric"},
                                    {"name": "Fecha", "id": "fecha", "editable": True},
                                    {"name": "Canal", "id": "canal", "editable": True},
                                    {"name": "Descuento", "id": "descuento", "editable": True},
                                    {"name": "Notas", "id": "notas", "editable": True},
                                    {"name": "MOTIVO DEL ERROR", "id": "motivo_error", "editable": False},
                                ],
                                data=[],
                                row_deletable=True,
                                style_table={'overflowX': 'auto', 'maxHeight': '400px'},
                                style_header={'backgroundColor': '#f8f9fa', 'fontWeight': 'bold', 'fontSize': '0.8rem'},
                                style_cell={'textAlign': 'left', 'fontSize': '0.85rem', 'padding': '5px'},
                                # Marcado de errores en rojo suave
                                style_data_conditional=[
                                    {
                                        'if': {'filter_query': '{motivo_error} != ""'},
                                        'backgroundColor': '#fff5f5',
                                        'color': '#c53030'
                                    }
                                ]
                            ),
                            
                            dbc.Row([
                                # NUEVA UBICACIÓN DEL SWITCH
                                dbc.Col([
                                    dbc.Switch(
                                        id="upload-sales-update-stock", 
                                        label="Descontar unidades del inventario", 
                                        value=False, # Lo ponemos activo por defecto para evitar olvidos
                                        className="fw-bold text-primary"
                                    ),
                                    html.Small("Si se activa, restará el stock de los productos importados.", className="text-muted d-block")
                                ], width=True),
                                
                                dbc.Col([
                                    dcc.Loading(
                                        dbc.Button("Re-Validar Cambios", id="btn-revalidate", color="warning", size="sm", className="me-2 fw-bold"),
                                        type="circle"
                                    ),
                                    dcc.Loading(
                                        dbc.Button("PROCESAR E IMPORTAR", id="btn-confirm-final-import", color="success", className="fw-bold"),
                                        type="circle"
                                    )
                                ], width="auto", className="ms-auto d-flex align-items-center")
                            ], className="mt-3 align-items-center border-top pt-3")
                        ])
                    ])
                ]),


                    dbc.Row([
                        dbc.Col(html.H5("Últimas Ventas", className="m-0 text-muted"), width=True),
                        # dbc.Col(dbc.Button([html.I(className="bi bi-arrow-clockwise me-1"), "Actualizar"], id="btn-refresh-history", color="light", size="sm"), width="auto")
                    ], className="mb-3 align-items-center"),
                    
                    html.Div(id="history-action-feedback"),

                    dash_table.DataTable(
                        id='history-table',
                        columns=[
                            {'name': 'Fecha', 'id': 'date_display'},
                            {'name': 'Ticket ID', 'id': 'invoice_id'},
                            {'name': 'Items', 'id': 'items_count'},
                            {'name': 'Total', 'id': 'total_display'},
                            {'name': 'Info', 'id': 'info', 'presentation': 'markdown'},
                        ],
                        style_as_list_view=True,
                        style_cell={'textAlign': 'left', 'padding': '10px'},
                        style_table={'overflowX': 'auto', 'minWidth': '100%'},
                        style_header={'backgroundColor': '#f8f9fa', 'fontWeight': 'bold'},
                        style_data_conditional=[
                            {'if': {'column_id': 'info'}, 'cursor': 'pointer', 'textAlign': 'center', 'fontSize': '1.2rem'},
                        ],
                        page_size=15,
                        data=[]
                    )
                ])
            ])
        ])
    ])


# --- CALLBACKS ---

def register_callbacks(app):

    # 1. CARGAR DATOS
    # 1. CARGAR DATOS (CON CATEGORÍAS EN EL DROPDOWN)
    # sales.py - Callback 1 corregido
    # En sales.py -> Callback: load_pos_data

    def validate_sales_dataframe(df, uid, update_stock=False):
        """
        Valida el DataFrame considerando la demanda total acumulada por producto
        y evitando el error de ambigüedad de Series.
        """
        if df.empty:
            return df, 0, 0

        prods_db = load_products(uid)
        clients_db = get_clients(uid)
        channels_db = get_channels(uid)
        
        # Mapas de búsqueda (Guardamos la fila completa del producto)
        sku_map = {clean_string(r['sku']): r for _, r in prods_db.iterrows() if r['sku']}
        name_map = {clean_string(r['name']): r for _, r in prods_db.iterrows()}
        
        # Mapas para Clientes y Canales
        client_name_map = {clean_string(r['name']): r['client_id'] for _, r in clients_db.iterrows()}
        channel_name_map = {clean_string(r['name']): r['channel_id'] for _, r in channels_db.iterrows()}
        
        # Canal default (Buscamos el primero si no hay uno especificado)
        default_channel_id = channels_db.iloc[0]['channel_id'] if not channels_db.empty else None
        
        # --- 1. LÓGICA DE AGREGACIÓN (Cálculo de Demanda Total) ---
        temp_df = df.copy()
        temp_df['cantidad'] = pd.to_numeric(temp_df['cantidad'], errors='coerce').fillna(0)
        
        # Función auxiliar corregida: Búsqueda explícita paso a paso
        def get_pid(row):
            c_sku = clean_string(row.get('sku'))
            c_name = clean_string(row.get('nombre'))
            
            # Buscamos primero por SKU
            info = sku_map.get(c_sku)
            if info is None: # Si no hay SKU, buscamos por Nombre
                info = name_map.get(c_name)
            
            return info['product_id'] if info is not None else None

        temp_df['temp_pid'] = temp_df.apply(get_pid, axis=1)
        
        # Mapa de demanda total en el archivo: {product_id: suma_cantidades}
        total_demand_map = temp_df.groupby('temp_pid')['cantidad'].sum().to_dict()

        # --- 2. BUCLE DE VALIDACIÓN FILA POR FILA ---
        df_result = df.copy()
        error_list = []
        
        for i, row in df_result.iterrows():
            msgs = []
            c_sku = clean_string(row.get('sku'))
            c_name = clean_string(row.get('nombre'))
            
            # Búsqueda segura del producto para evitar el error 'ambiguous'
            prod_info = sku_map.get(c_sku)
            if prod_info is None:
                prod_info = name_map.get(c_name)
                
            if prod_info is None: 
                msgs.append("Producto no existe")
            else:
                try:
                    qty_import = float(row.get('cantidad', 0))
                    if update_stock:
                        pid = prod_info['product_id']
                        stock_available = float(prod_info['stock'])
                        total_requested = total_demand_map.get(pid, 0)
                        
                        # Validación de stock acumulado: ¿Alcanza para todo el archivo?
                        if total_requested > stock_available:
                            msgs.append(f"Demanda total ({total_requested:g}) excede el stock ({stock_available:g})")
                    
                    if qty_import <= 0:
                        msgs.append("Cantidad debe ser mayor a 0")
                except:
                    msgs.append("Cantidad no es un número válido")
            
            try:
                pd.to_datetime(row.get('fecha'))
            except:
                msgs.append("Fecha inválida")

            # 4. Mapeo de Cliente (Si no existe, se creará en el insert o aquí mismo)
            c_client_name = clean_string(row.get('cliente'))
            client_id = client_name_map.get(c_client_name)
            
            # Si el cliente no existe y hay un nombre, podríamos crearlo aquí 
            # para obtener el ID de inmediato para esta sesión de validación
            if not client_id and c_client_name:
                try:
                    from database import add_client
                    # Creamos un cliente básico
                    add_client({'nm': row.get('cliente')}, uid)
                    # Recargamos el mapa (optimizar después si es necesario)
                    new_clients = get_clients(uid)
                    client_name_map = {clean_string(r['name']): r['client_id'] for _, r in new_clients.iterrows()}
                    client_id = client_name_map.get(c_client_name)
                except: pass
            
            # 5. Mapeo de Canal
            c_channel_name = clean_string(row.get('canal'))
            channel_id = channel_name_map.get(c_channel_name) or default_channel_id
            
            # 6. Preparar columnas para la DB
            df_result.at[i, 'client_id'] = client_id
            df_result.at[i, 'channel_id'] = channel_id
            df_result.at[i, 'product_id'] = prod_info['product_id'] if prod_info else None
            df_result.at[i, 'user_id'] = uid
            
            # Calcular montos (total_amount = cantidad * precio_venta)
            price_val = float(prod_info['price']) if prod_info else 0
            cost_val = float(prod_info['cost']) if prod_info else 0
            qty_val = float(row.get('cantidad', 0))
            
            df_result.at[i, 'total_amount'] = qty_val * price_val
            df_result.at[i, 'cogs_total'] = qty_val * cost_val
            
            # Calcular comisión
            if channel_id:
                # Buscar info del canal para la comisión
                chan_row = channels_db[channels_db['channel_id'] == channel_id]
                if not chan_row.empty:
                    c_pct = float(chan_row.iloc[0].get('commission_percent', 0))
                    c_fix = float(chan_row.iloc[0].get('commission_fixed', 0))
                    df_result.at[i, 'fee_amount'] = (qty_val * price_val * c_pct) + c_fix
                else:
                    df_result.at[i, 'fee_amount'] = 0
            else:
                df_result.at[i, 'fee_amount'] = 0

            df_result.at[i, 'sale_date'] = pd.to_datetime(row.get('fecha'))
            df_result.at[i, 'discount_amount'] = float(row.get('descuento', 0))
            df_result.at[i, 'notes'] = row.get('notas', '')

            error_list.append(" | ".join(msgs))
        
        df_result['motivo_error'] = error_list
        
        # Ordenamiento: Las filas con error aparecen arriba
        df_result['_has_error'] = df_result['motivo_error'] != ""
        df_result = df_result.sort_values(by='_has_error', ascending=False).drop(columns=['_has_error'])
        
        v_n = len(df_result[df_result['motivo_error'] == ""])
        error_n = len(df_result[df_result['motivo_error'] != ""])
        
        return df_result, v_n, error_n


    @app.callback(
        Output('products-info-store', 'data'),
        Output('sale-location-source', 'options'),
        Output('sale-location-source', 'value'),      # <--- AGREGADO: Forzar valor
        Output('sale-client-dropdown', 'options'),
        Output('sale-channel-dropdown', 'options'),
        Output('channels-info-store', 'data'),
        Input('url', 'pathname'),
        Input('store-data-signal', 'data')
    )
    def load_pos_data(path, signal):
        if not current_user.is_authenticated: return {}, [], "MAIN", [], [], {} # Valor default 'MAIN'
        uid = int(current_user.id)

        products_map = get_full_stock_map(uid)
        df_chan = get_channels(uid)
        
        location_options = [{'label': '🏢 Bodega Principal', 'value': 'MAIN'}]
        channel_options = []
        chan_info = {}

        if not df_chan.empty:
            active_chans = df_chan[df_chan['is_active'] == True]
            for _, row in active_chans.iterrows():
                cid = row['channel_id']
                if row.get('is_physical', False):
                    location_options.append({'label': f"📍 {row['name']}", 'value': cid})
                
                channel_options.append({'label': row['name'], 'value': cid})
                chan_info[str(cid)] = {'pct': float(row['commission_percent'] or 0), 'fixed': float(row['commission_fixed'] or 0), 'name': row['name']}

        df_cli = get_clients(uid)
        cli_options = [{'label': r['name'], 'value': r['client_id']} for _, r in df_cli.iterrows()]

        # Retornamos 'MAIN' como tercer valor para asegurar que se seleccione la Bodega
        return products_map, location_options, 'MAIN', cli_options, channel_options, chan_info

    # 2. CARRITO: AGREGAR
    @app.callback(
        Output('cart-store', 'data'),
        Output('sale-product-dropdown', 'value', allow_duplicate=True),
        Output('sale-quantity', 'value'),
        Output('stock-warning-msg', 'children'),
        Input('btn-add-to-cart', 'n_clicks'),
        [State('sale-product-dropdown', 'value'),
        State('sale-quantity', 'value'),
        State('cart-store', 'data'),
        State('products-info-store', 'data'),
        State('sale-location-source', 'value')], # <--- NUEVO STATE
        prevent_initial_call=True
    )
    def add_to_cart(n, prod_id, qty, cart, prods_info, location_id):
        if not n or not prod_id: raise PreventUpdate
        
        pid_str = str(prod_id)
        if pid_str in prods_info:
            info = prods_info[pid_str]
            
            # VALIDACIÓN SEGÚN UBICACIÓN
            if not location_id or location_id == 'MAIN':
                current_stock = info['main']
            else:
                current_stock = info.get('channels', {}).get(str(location_id), 0)
                
            in_cart_qty = sum([item['quantity'] for item in cart if item['product_id'] == prod_id])
            total_req = in_cart_qty + int(qty)
            
            if total_req > current_stock:
                return no_update, no_update, no_update, f"⚠️ Solo quedan {current_stock} unidades en esta ubicación."
            exists = False
            for item in cart:
                if item['product_id'] == prod_id:
                    item['quantity'] += int(qty)
                    exists = True
                    break
            if not exists:
                cart.append({
                    'product_id': prod_id, 
                    'name': info['name'], 
                    'category': info.get('category', 'Sin Categoría'),
                    'quantity': int(qty), 
                    'price': info['price'], 
                    'cost': info['cost']})
                
            return cart, None, 1, "" 
        return no_update, no_update, no_update, "Error producto"

    # 3. CARRITO: UI
    @app.callback(
        Output('cart-table', 'data'),
        Output('cart-empty-msg', 'style'),
        Output('btn-open-checkout', 'disabled'),
        Output('lbl-cart-preview', 'children'),
        Output('cart-store', 'data', allow_duplicate=True),
        Input('cart-store', 'data'),
        Input('cart-table', 'active_cell'),
        State('cart-table', 'data'),
        prevent_initial_call=True
    )
    def manage_cart_ui(cart, active_cell, table_data):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        if 'cart-table' in trig and active_cell and active_cell['column_id'] == 'delete':
            if active_cell['row'] < len(cart): del cart[active_cell['row']]
        
        table_rows = []
        subtotal = 0.0
        if cart:
            for item in cart:
                tot = item['quantity'] * item['price']
                subtotal += tot
                table_rows.append({
                    'category': item.get('category', '-'),
                    'name': item['name'], 
                    'quantity': item['quantity'],
                    'price_display': f"${item['price']:.2f}",
                    'total_display': f"${tot:.2f}", 'delete': '🗑️'
                })
            return table_rows, {'display': 'none'}, False, f"Total: ${subtotal:.2f}", cart
        else:
            return [], {'display': 'block'}, True, "Total: $0.00", cart

    # 4. CHECKOUT: CÁLCULOS
    @app.callback(
        Output('lbl-header-subtotal', 'children'), 
        Output('lbl-total-final', 'children'),
        Output('channel-fee-info', 'children'),
        [Input('cart-store', 'data'),
         Input('sale-discount', 'value'),
         Input('sale-discount-type', 'value'),
         Input('sale-payment-fee', 'value'),
         Input('sale-absorb-fee', 'value'),
         Input('sale-channel-dropdown', 'value')],
        State('channels-info-store', 'data')
    )
    def update_checkout_math(cart, discount, disc_type, payment_fee_pct, absorb_fee, channel_id, channels_info):
        subtotal = sum([item['quantity'] * item['price'] for item in cart]) if cart else 0.0
        
        # 1. Descuento
        disc_input = float(discount) if discount else 0.0
        if disc_type == 'percent':
            disc_val = subtotal * (disc_input / 100)
        else:
            disc_val = disc_input
        
        base_amount = subtotal - disc_val
        if base_amount < 0: base_amount = 0
        
        # 2. Recargo
        pay_fee_val = float(payment_fee_pct) if payment_fee_pct else 0.0 
        surcharge_amount = base_amount * (pay_fee_val / 100)
        
        if absorb_fee:
            total_final = base_amount
            fee_text = f"(Costo interno: -${surcharge_amount:.2f})"
        else:
            total_final = base_amount + surcharge_amount
            fee_text = ""

        chan_msg = ""
        if channel_id and str(channel_id) in channels_info:
            info = channels_info[str(channel_id)]
            pct = info['pct'] * 100
            fixed = info['fixed']
            cost_channel = (total_final * info['pct']) + fixed
            
            chan_msg = f"Comisión Canal: {round(pct,2)}% + ${fixed:.2f} = ${cost_channel:.2f}"
            if surcharge_amount > 0:
                if absorb_fee:
                    chan_msg += f" | + Recargo asumido: ${surcharge_amount:.2f}"
                else:
                    chan_msg += f" | Recargo cobrado al cliente: ${surcharge_amount:.2f}"

        return f"(Subtotal: ${subtotal:.2f})", f"${total_final:.2f}", chan_msg

    # 5. MODAL TOGGLE (PRINCIPAL)
    @app.callback(
        Output("modal-checkout", "is_open"),
        [Input("btn-open-checkout", "n_clicks"), 
         Input("btn-close-modal", "n_clicks"),
         Input("sale-success-signal", "data")],
        State("modal-checkout", "is_open")
    )
    def toggle_checkout(n_open, n_close, success_sig, is_open):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        if "sale-success-signal" in trig: return False
        if n_open or n_close: return not is_open
        return is_open

    # 6. SUBMIT VENTA (POS)
    @app.callback(
        Output('sale-feedback-main', 'children'),
        Output('checkout-feedback', 'children'), 
        Output('sale-success-signal', 'data'),
        Output('cart-store', 'data', allow_duplicate=True),
        Output('sale-discount', 'value'),
        Output('sale-payment-fee', 'value'),
        Output('sale-notes', 'value'),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True), # Toast
        Output("btn-finalize-sale", "disabled"), # Loading
        
        Input('btn-finalize-sale', 'n_clicks'),
        [State('cart-store', 'data'),
         State('sale-client-dropdown', 'value'),
         State('sale-channel-dropdown', 'value'),
         State('sale-discount', 'value'),
         State('sale-discount-type', 'value'), 
         State('sale-payment-fee', 'value'),
         State('sale-absorb-fee', 'value'),
         State('sale-notes', 'value'),
         State('sale-payment-method', 'value'),
         State('sale-cash-received', 'value'),
         State('channels-info-store', 'data'),
         State('client-timestamp-store', 'data')],
        prevent_initial_call=True
    )
    def submit_pos_sale(n, cart, client, channel, discount, disc_type, pay_fee, absorb_fee, notes, pay_method, cash_val, channels_info, client_time):
        if not n: raise PreventUpdate
        
        if not cart: 
            return no_update, dbc.Alert("❌ Carrito vacío", color="danger", dismissable=True), no_update, no_update, no_update, no_update, no_update, no_update, no_update, False
        if not channel: 
            return no_update, dbc.Alert("⚠️ Debes seleccionar un Canal de Venta", color="warning", dismissable=True), no_update, no_update, no_update, no_update, no_update, no_update, no_update, False

        uid = int(current_user.id)
        
        subtotal = sum([item['quantity'] * item['price'] for item in cart])
        
        # 1. Descuento
        disc_input = float(discount) if discount else 0.0
        if disc_type == 'percent': 
            final_discount_amount = subtotal * (disc_input / 100)
            disc_str = f"{disc_input}%"
        else: 
            final_discount_amount = disc_input
            disc_str = f"${disc_input:.2f}"

        base_taxable = subtotal - final_discount_amount
        if base_taxable < 0: base_taxable = 0
        
        # 2. Recargo Pago
        pay_fee_decimal = (float(pay_fee)/100) if pay_fee else 0.0 
        surcharge_amount = base_taxable * pay_fee_decimal
        
        # 3. Comisión Canal
        channel_cost_val = 0
        chan_details_txt = ""
        if channel and str(channel) in channels_info:
            c_info = channels_info[str(channel)]
            c_pct = c_info['pct'] 
            c_fixed = c_info['fixed']
            
            total_processed = base_taxable if absorb_fee else (base_taxable + surcharge_amount)
            channel_variable = total_processed * c_pct
            channel_cost_val = channel_variable + c_fixed
            
            chan_details_txt = f"Canal ({c_pct*100:.1f}% + ${c_fixed}): ${channel_cost_val:.2f}"

        # 4. Construcción de Notas
        auto_notes = []
        if notes: auto_notes.append(f"Nota: {notes}")
        
        breakdown = []
        if final_discount_amount > 0:
            breakdown.append(f"Dcto: -${final_discount_amount:.2f} ({disc_str})")
        
        if pay_fee_decimal > 0:
            status_fee = "Absorbido" if absorb_fee else "Cobrado"
            breakdown.append(f"Recargo Pago ({float(pay_fee)}%): ${surcharge_amount:.2f} [{status_fee}]")
            
        if channel_cost_val > 0:
            breakdown.append(chan_details_txt)
            
        if breakdown:
            auto_notes.append(" | ".join(breakdown))
            
        final_notes_str = "\n".join(auto_notes)

        # 5. Efectivo y Cambio
        grand_total = base_taxable if absorb_fee else (base_taxable + surcharge_amount)
        final_cash_rec = 0
        final_change = 0
        
        if pay_method == "Efectivo":
            try:
                final_cash_rec = float(cash_val) if cash_val else 0
                if final_cash_rec >= grand_total:
                    final_change = final_cash_rec - grand_total
            except: pass

        final_sale_date = None
        if client_time:
            try:
                final_sale_date = datetime.fromisoformat(client_time)
            except:
                final_sale_date = datetime.now() # Fallback por seguridad
        else:
            final_sale_date = datetime.now()
        # Llamada a BD
        success, msg = register_sale(
        uid, client, channel, cart, 
        final_discount_amount, pay_fee_decimal, final_notes_str, 
        absorb_fees=absorb_fee, 
        payment_method=pay_method,
        cash_rec=final_cash_rec,
        change_ret=final_change,
        custom_date=final_sale_date # <--- PASAR AQUÍ
    )

        if success:
            new_signal = {'type': 'sales_update', 'ts': time.time()}
            # Exito: Limpiar Alerta local, Limpiar Carrito, Signal Success, Limpiar Inputs, Signal Update, Toast Global, Desbloquear
            return None, [], int(n), [], None, None, "", new_signal, show_msg(f"✅ {msg}", "success"), False
        else:
            return no_update, dbc.Alert(f"❌ {msg}", color="danger", dismissable=True), no_update, no_update, no_update, no_update, no_update, no_update, no_update, False
    
    # --- CALLBACKS NUEVOS: MANEJO DE CLIENTE RÁPIDO Y CANAL RÁPIDO ---
    @app.callback(
        Output("modal-quick-client", "is_open"),
        Output("sale-client-dropdown", "options", allow_duplicate=True),
        Output("sale-client-dropdown", "value", allow_duplicate=True),
        Output("quick-client-name", "value"),
        Output("quick-client-phone", "value"),
        Output("quick-client-email", "value"),
        Output(STORE_ID, "data", allow_duplicate=True), # Toast
        Output("btn-save-quick-client", "disabled"), # Loading
        
        Output("modal-quick-channel", "is_open"),
        Output("sale-channel-dropdown", "options", allow_duplicate=True),
        Output("sale-channel-dropdown", "value", allow_duplicate=True),
        Output("channels-info-store", "data", allow_duplicate=True),
        Output("quick-channel-name", "value"),
        Output("quick-channel-pct", "value"),
        Output("btn-save-quick-channel", "disabled"), # Loading
        
        [Input("btn-open-quick-client", "n_clicks"),
         Input("btn-cancel-quick-client", "n_clicks"),
         Input("btn-save-quick-client", "n_clicks"),
         Input("btn-open-quick-channel", "n_clicks"),
         Input("btn-cancel-quick-channel", "n_clicks"),
         Input("btn-save-quick-channel", "n_clicks")],
         
        [State("modal-quick-client", "is_open"),
         State("quick-client-name", "value"), State("quick-client-phone", "value"), State("quick-client-email", "value"),
         State("modal-quick-channel", "is_open"),
         State("quick-channel-name", "value"), State("quick-channel-pct", "value")],
         
        prevent_initial_call=True
    )
    def manage_quick_add(n_open_c, n_canc_c, n_save_c, n_open_ch, n_canc_ch, n_save_ch,
                         is_open_c, c_name, c_phone, c_email,
                         is_open_ch, ch_name, ch_pct):
        
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)
        
        # CLIENTE
        if "btn-open-quick-client" in trig:
            return True, no_update, no_update, "", "", "", no_update, False, no_update, no_update, no_update, no_update, "", 0, no_update
            
        if "btn-cancel-quick-client" in trig:
            return False, no_update, no_update, "", "", "", no_update, False, no_update, no_update, no_update, no_update, "", 0, no_update
            
        if "btn-save-quick-client" in trig and c_name:
            data = {"name": c_name, "phone": c_phone, "email": c_email, "instagram_user": "", "notes": "Creado desde venta rápida"}
            add_client(data, uid) 
            
            df_cli = get_clients(uid)
            new_opts = [{'label': row['name'], 'value': row['client_id']} for _, row in df_cli.iterrows()]
            new_id = df_cli[df_cli['name'] == c_name].iloc[0]['client_id']
            
            return False, new_opts, new_id, "", "", "", show_msg("Cliente creado", "success"), False, no_update, no_update, no_update, no_update, "", 0, no_update

        # CANAL
        if "btn-open-quick-channel" in trig:
            return no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, True, no_update, no_update, no_update, "", 0, False
            
        if "btn-cancel-quick-channel" in trig:
             return no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, False, no_update, no_update, no_update, "", 0, False
             
        if "btn-save-quick-channel" in trig and ch_name:
            pct = float(ch_pct) if ch_pct else 0.0
            data = {"name": ch_name, "commission_percent": pct, "commission_fixed": 0.0}
            add_channel(data, uid)
            
            df_chan = get_channels(uid)
            active_chans = df_chan[df_chan['is_active']==True]
            new_opts = [{'label': row['name'], 'value': row['channel_id']} for _, row in active_chans.iterrows()]
            new_info = {}
            for _, row in active_chans.iterrows():
                new_info[str(row['channel_id'])] = {'pct': float(row['commission_percent'] or 0), 'fixed': float(row['commission_fixed'] or 0)}
            
            new_id = active_chans[active_chans['name'] == ch_name].iloc[0]['channel_id']
            
            return no_update, no_update, no_update, no_update, no_update, no_update, show_msg("Canal creado", "success"), no_update, False, new_opts, new_id, new_info, "", 0, False

        raise PreventUpdate

    @app.callback(
        [Output("container-import-validation", "style"),
        Output("table-import-editor", "data"),
        Output("validation-summary-text", "children"),
        Output('upload-sales-output', 'children'),
        Output("btn-revalidate", "disabled"),
        Output("btn-confirm-final-import", "disabled")],
        [Input("upload-sales-data", "contents"),
        Input("btn-revalidate", "n_clicks"),
        Input("btn-abort-import", "n_clicks"),
        Input("upload-sales-update-stock", "value")], # <--- Ahora es un Input para reacción inmediata
        State("table-import-editor", "data"),
        prevent_initial_call=True
    )
    def handle_import_workflow(contents, n_reval, n_abort, update_stock_val, table_data):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)

        if "btn-abort-import" in trig:
            return {"display": "none"}, [], "", "", False, False

        # Si se sube archivo o se cambia el switch o se presiona re-validar
        if ("upload-sales-data" in trig and contents) or ("upload-sales-update-stock" in trig) or ("btn-revalidate" in trig):
            
            if "upload-sales-data" in trig:
                content_type, content_string = contents.split(',')
                decoded = base64.b64decode(content_string)
                df = pd.read_excel(io.BytesIO(decoded))
                df.columns = [str(c).lower().strip() for c in df.columns]
            else:
                # Si es re-validar o cambio de switch, usamos la data actual de la tabla
                df = pd.DataFrame(table_data)
                if 'motivo_error' in df.columns: del df['motivo_error']

            # Pasamos el valor del switch 'update_stock_val'
            df_validated, v_n, e_n = validate_sales_dataframe(df, uid, update_stock_val)
            
            msg = html.Div([
                dbc.Badge(f"{v_n} filas listas", color="success", className="me-2"),
                dbc.Badge(f"{e_n} filas por corregir", color="danger" if e_n > 0 else "success")
            ])
            return {"display": "block"}, df_validated.to_dict('records'), msg, "", False, False

        raise PreventUpdate


    @app.callback(
        Output('modal-import-confirm', 'is_open', allow_duplicate=True),
        Output('upload-sales-output', 'children', allow_duplicate=True),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True), # Toast
        Output("btn-confirm-import", "disabled"), # Loading
        
        Input('btn-confirm-import', 'n_clicks'),
        Input('btn-cancel-import', 'n_clicks'),
        
        State('store-valid-sales-data', 'data'),
        State('store-update-stock-flag', 'data'),
        prevent_initial_call=True
    )
    def confirm_and_insert_sales(n_confirm, n_cancel, sales_data, update_stock_bool):
        ctx = callback_context
        trig_id = ctx.triggered[0]['prop_id']
        
        if 'btn-cancel-import' in trig_id and n_cancel:
            return False, dbc.Alert("Importación cancelada.", color="info"), no_update, no_update, False

        if 'btn-confirm-import' in trig_id and n_confirm and sales_data:
            # Columnas permitidas en la tabla 'sales'
            DB_SALES_COLS = [
                'product_id', 'quantity', 'total_amount', 'cogs_total', 'sale_date', 
                'user_id', 'discount_amount', 'fee_amount', 'client_id', 'channel_id', 
                'invoice_id', 'notes', 'payment_method', 'cash_received', 'change_returned'
            ]
            
            for sale in sales_data:
                # Cada línea es un ticket único
                unique_invoice_id = "IMP-" + str(uuid.uuid4())[:8]
                sale['invoice_id'] = unique_invoice_id
                sale['payment_method'] = 'Efectivo' # Default para importaciones
                
                # Filtrar solo columnas que existen en la DB
                clean_sale = {k: v for k, v in sale.items() if k in DB_SALES_COLS}
                sales_to_insert.append(clean_sale)
                if update_stock_bool:
                    for pid, qty_deduct in sale['stock_updates'].items():
                        stock_updates_params.append({'product_id': pid, 'quantity': qty_deduct})

            try:
                with engine.connect() as conn:
                    with conn.begin():
                        pd.DataFrame(sales_to_insert).to_sql('sales', conn, if_exists='append', index=False)
                        if update_stock_bool:
                            for item in stock_updates_params:
                                conn.execute(text("UPDATE products SET stock = stock - :qty WHERE product_id = :pid AND user_id = :uid"), {"qty": item['quantity'], "pid": item['product_id'], "uid": uid})
                                
                new_signal = {'type': 'sales_update', 'ts': time.time()}
                return False, None, new_signal, show_msg(f"✅ ¡Éxito! {len(sales_data)} ventas importadas.", "success"), False
                
            except Exception as e:
                return True, dbc.Alert(f"Error fatal: {e}", color="danger"), no_update, no_update, False

        raise PreventUpdate

    # --- 8. HISTORIAL Y DETALLES ---
    # --- 8. HISTORIAL Y DETALLES (ACTUALIZADO) ---
    @app.callback(
        Output('history-table', 'data'),
        Output('modal-sale-info', 'is_open'),
        Output('info-modal-content', 'children'),
        Output('selected-invoice-id', 'data'),
        Output('modal-delete-confirm', 'is_open'),
        Output('history-action-feedback', 'children'),
        Output(STORE_ID, 'data', allow_duplicate=True), # Toast
        Output("btn-confirm-delete", "disabled"), # Loading
        # AGREGADO: Para avisar a la pestaña de venta que el stock cambió
        Output('store-data-signal', 'data', allow_duplicate=True), 
        Output('history-table', 'active_cell'), 
        
        [Input('sales-tabs', 'active_tab'),
         # ELIMINADO: Input('btn-refresh-history', 'n_clicks'),
         Input('sale-success-signal', 'data'),
         Input('history-table', 'active_cell'),
         Input('btn-close-info', 'n_clicks'),
         Input('btn-open-delete', 'n_clicks'),
         Input('btn-confirm-delete', 'n_clicks'),
         Input('btn-cancel-delete', 'n_clicks')],
        
        [State('history-table', 'derived_virtual_data'),
         State('selected-invoice-id', 'data')],
         prevent_initial_call=True
    )
    def manage_history_lifecycle(tab, sig, cell, n_info_close, n_op_del, n_conf_del, n_canc_del, rows, stored_inv_id):
        
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)
        
        # Valores por defecto (no update)
        table_data = no_update
        modal_info = False
        modal_content = no_update
        modal_del = False
        new_store_id = stored_inv_id
        feedback = ""
        toast = no_update
        loading_btn = False
        new_signal = no_update

        # FUNCIÓN HELPER PARA RECARGAR TABLA
        def reload_table_data():
            df = load_sales(uid)
            if df.empty: return []
            
            # Asegurar que invoice_id exista y no sea nulo
            if 'invoice_id' not in df.columns: df['invoice_id'] = None
            
            # Solo poner LEGACY a lo que REALMENTE no tiene ID
            mask = (df['invoice_id'].isna()) | (df['invoice_id'] == '') | (df['invoice_id'] == '0')
            if mask.any(): 
                df.loc[mask, 'invoice_id'] = "S-ID-" + df.index[mask].astype(str)
            
            df_grouped = df.groupby('invoice_id', as_index=False).agg(
                date_display=('sale_date', 'first'),
                client_name=('client_name', 'first'),
                channel_name=('channel_name', 'first'),
                total_amount=('total_amount', 'sum'),
                items_count=('product_id', 'count')
            )
            df_grouped['date_display'] = pd.to_datetime(df_grouped['date_display']).dt.strftime('%Y-%m-%d %H:%M')
            df_grouped['total_display'] = df_grouped['total_amount'].apply(lambda x: f"${x:.2f}")
            df_grouped['info'] = 'ℹ️' 
            return df_grouped.sort_values('date_display', ascending=False).head(50).to_dict('records')

        # 1. CARGA INICIAL O SEÑAL DE ÉXITO DE VENTA
        if (tab == 'tab-history' and not cell) or 'sale-success-signal' in trig:
            table_data = reload_table_data()
            if 'active_cell' not in trig:
                # Return 10 valores
                return table_data, False, no_update, no_update, False, "", no_update, False, no_update, None

        # 2. CLICK EN INFO DE TABLA
        if 'history-table' in trig and cell:
            if cell['column_id'] == 'info':
                # ... (Lógica de detalle IDÉNTICA a la anterior, solo copiada aquí por brevedad) ...
                inv_id = rows[cell['row']]['invoice_id']
                new_store_id = inv_id
                
                df = load_sales(uid)
                # ... (Parche legacy invoice id) ...
                if 'invoice_id' not in df.columns: df['invoice_id'] = None
                mask = df['invoice_id'].isna()
                if mask.any(): df.loc[mask, 'invoice_id'] = "LEGACY-" + df.index[mask].astype(str)

                ticket_rows = df[df['invoice_id'] == inv_id].copy()
                if ticket_rows.empty: return no_update, False, no_update, no_update, False, "", no_update, False, no_update, None

                first = ticket_rows.iloc[0]
                # ... (Extracción de datos del ticket igual que antes) ...
                pay_method = first['payment_method'] if pd.notna(first['payment_method']) else "Indefinido"
                cash_rec = ticket_rows['cash_received'].max() if 'cash_received' in ticket_rows else 0
                change_ret = ticket_rows['change_returned'].max() if 'change_returned' in ticket_rows else 0
                cli = first['client_name'] if pd.notna(first['client_name']) else "Consumidor Final"
                chan = first['channel_name'] if pd.notna(first['channel_name']) else "Desconocido"
                date_str = first['sale_date'].strftime('%d/%m/%Y %H:%M')
                notes_txt = first['notes'] if pd.notna(first['notes']) else ""

                items_html = []
                for _, r in ticket_rows.iterrows():
                    items_html.append(html.Tr([
                        html.Td(r['product_name'] if pd.notna(r['product_name']) else "Producto Eliminado"), 
                        html.Td(str(r['quantity'])), 
                        html.Td(f"${r['total_amount']:.2f}")
                    ]))
                
                grand_total = ticket_rows['total_amount'].sum()
                total_discount = ticket_rows['discount_amount'].fillna(0).sum()
                total_fee = ticket_rows['fee_amount'].fillna(0).sum()
                subtotal_products = grand_total + total_discount
                net_income = grand_total - total_fee

                # Construcción del contenido del modal (Igual que antes)
                modal_content = html.Div([
                    dbc.Row([dbc.Col([html.B("Ticket: "), html.Span(inv_id)], width=6), dbc.Col([html.B("Fecha: "), html.Span(date_str)], width=6)], className="mb-2 small"),
                    dbc.Row([dbc.Col([html.B("Cliente: "), html.Span(cli)], width=6), dbc.Col([html.B("Canal: "), html.Span(chan)], width=6)], className="mb-2 small"),
                    html.Div([html.Span(f"Pago: {pay_method}", className="badge bg-primary me-2"), html.Span(f"Recibido: ${cash_rec:,.2f}", className="badge bg-light text-dark border") if pay_method == "Efectivo" else None], className="mb-3"),
                    html.Table([html.Thead(html.Tr([html.Th("Prod"), html.Th("Cant"), html.Th("Tot")], className="bg-light")), html.Tbody(items_html)], className="table table-sm border-bottom mb-3"),
                    html.Div(className="bg-light p-3 rounded", children=[
                        dbc.Row([dbc.Col("Total Cobrado:", width=7, className="text-end fw-bold"), dbc.Col(f"${grand_total:,.2f}", width=5, className="text-end fw-bold fs-5")]),
                        html.Hr(className="my-1"),
                        dbc.Row([dbc.Col("Ingreso Neto:", width=8, className="text-end text-success small fw-bold"), dbc.Col(f"${net_income:,.2f}", width=4, className="text-end text-success fw-bold")])
                    ]),
                    html.Div([html.Small("Notas:", className="fw-bold text-muted d-block mt-2"), html.P(notes_txt, className="small fst-italic text-secondary")]) if notes_txt else None
                ])
                modal_info = True

        # 3. ABRIR CONFIRMACIÓN BORRAR
        if 'btn-open-delete' in trig:
            modal_info = False; modal_del = True

        # 4. CONFIRMAR BORRADO (Lógica Corregida)
        if 'btn-confirm-delete' in trig and stored_inv_id:
            success, msg = delete_ticket(stored_inv_id, uid)
            if success:
                toast = show_msg(msg, "success")
                # A. Enviamos señal de actualización de inventario (Problem 1 Solved)
                new_signal = {'type': 'inventory_update', 'ts': time.time()}
                # B. Recargamos la tabla inmediatamente (Problem 2 Solved)
                table_data = reload_table_data()
            else:
                feedback = dbc.Alert(msg, color="danger")
            
            # Retornamos tabla actualizada, modales cerrados, señal nueva
            return table_data, False, no_update, None, False, feedback, toast, False, new_signal, None

        # 5. CERRAR MODALES
        if any(x in trig for x in ['btn-close-info', 'btn-cancel-delete']):
            modal_info = False; modal_del = False

        return table_data, modal_info, modal_content, new_store_id, modal_del, feedback, toast, False, new_signal, None

    # --- 8.5 EDITAR TICKET (CALLBACKS) ---
    @app.callback(
        Output("edit-cash-col", "style"),
        Input("edit-payment-method", "value")
    )
    def toggle_edit_cash_visibility(method):
        if method == "Efectivo":
            return {"display": "block"}
        return {"display": "none"}

    @app.callback(
        [Output("modal-edit-ticket", "is_open"),
         Output("edit-payment-method", "value"),
         Output("edit-cash-received", "value"),
         Output("edit-notes", "value"),
         Output("edit-sale-date", "date"),
         Output("edit-client-dropdown", "value"),
         Output("edit-client-dropdown", "options"),
         Output("edit-channel-dropdown", "value"),
         Output("edit-channel-dropdown", "options"),
         Output("edit-items-container", "children"),
         Output("edit-ticket-feedback", "children"),
         Output("sale-success-signal", "data", allow_duplicate=True),
         Output("modal-sale-info", "is_open", allow_duplicate=True)],
        [Input("btn-open-edit", "n_clicks"),
         Input("btn-save-edit-ticket", "n_clicks"),
         Input("btn-cancel-edit-ticket", "n_clicks")],
        [State("selected-invoice-id", "data"),
         State("edit-payment-method", "value"),
         State("edit-cash-received", "value"),
         State("edit-notes", "value"),
         State("edit-sale-date", "date"),
         State("edit-client-dropdown", "value"),
         State("edit-channel-dropdown", "value"),
         State({'type': 'edit-item-qty', 'index': ALL}, 'value'),
         State({'type': 'edit-item-qty', 'index': ALL}, 'id'),
         State({'type': 'edit-item-disc', 'index': ALL}, 'value'),
         State({'type': 'edit-item-disc', 'index': ALL}, 'id')],
        prevent_initial_call=True
    )
    def manage_edit_ticket_workflow(n_open, n_save, n_cancel, inv_id, p_meth, cash_rec, notes, s_date, client_id, channel_id, qtys, qty_ids, discs, disc_ids):
        ctx = callback_context
        if not ctx.triggered: raise PreventUpdate
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)

        if "btn-cancel-edit-ticket" in trig:
            return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, "", no_update, no_update

        if "btn-open-edit" in trig and n_open:
            if not inv_id: return no_update
            df = load_sales(uid)
            ticket_rows = df[df['invoice_id'] == inv_id].copy()
            if ticket_rows.empty: return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, "No encontrado", no_update, False
            
            first = ticket_rows.iloc[0]
            pay_method = first['payment_method'] if pd.notna(first['payment_method']) else "Efectivo"
            cash_received_val = ticket_rows['cash_received'].max() if 'cash_received' in ticket_rows else 0
            notes_val = first['notes'] if pd.notna(first['notes']) else ""
            sale_date_val = first['sale_date'].date().isoformat() if pd.notna(first['sale_date']) else datetime.now().date().isoformat()
            
            # Opciones de clientes y canales
            df_cli = get_clients(uid)
            df_chan = get_channels(uid)
            cli_opts = [{'label': r['name'], 'value': r['client_id']} for _, r in df_cli.iterrows()]
            chan_opts = [{'label': r['name'], 'value': r['channel_id']} for _, r in df_chan.iterrows()]

            cur_client = first['client_id']
            cur_channel = first['channel_id']

            items_inputs = []
            for _, r in ticket_rows.iterrows():
                items_inputs.append(dbc.Row([
                    dbc.Col(html.B(r['product_name'] if pd.notna(r['product_name']) else "Prod. Eliminado"), width=5),
                    dbc.Col(dbc.Input(type="number", min=1, value=r['quantity'], id={'type': 'edit-item-qty', 'index': int(r['sale_id'])}), width=3),
                    dbc.Col(dbc.Input(type="number", min=0, value=r['discount_amount'] or 0, id={'type': 'edit-item-disc', 'index': int(r['sale_id'])}), width=4)
                ], className="mb-2 align-items-center"))
            
            return True, pay_method, cash_received_val, notes_val, sale_date_val, cur_client, cli_opts, cur_channel, chan_opts, items_inputs, "", no_update, False

        if "btn-save-edit-ticket" in trig and n_save:
            items_updates = []
            for q, q_id, d, d_id in zip(qtys, qty_ids, discs, disc_ids):
                items_updates.append({'sale_id': q_id['index'], 'new_qty': q, 'new_disc': d})
            
            success, msg = update_ticket_sale(inv_id, uid, p_meth, cash_rec or 0, notes or "", 
                                              s_date, client_id, channel_id, items_updates)
            if success:
                return False, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, "", time.time(), False
            else:
                return True, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, no_update, dbc.Alert(msg, color="danger"), no_update, True

        return no_update

    # 5.5 CALCULADORA DE CAMBIO
    @app.callback(
        Output("collapse-cash-payment", "is_open"),
        Output("sale-change-due", "children"),
        Output("sale-cash-received", "invalid"),
        Input("sale-payment-method", "value"),
        Input("sale-cash-received", "value"),
        Input("lbl-total-final", "children")
    )
    def update_change_calculator(method, cash_in, total_str):
        if method != "Efectivo": return False, "$ 0.00", False
        try: total_val = float(total_str.replace("$", "").replace(",", ""))
        except: total_val = 0.0
        try: received_val = float(cash_in) if cash_in else 0.0
        except: received_val = 0.0
        change = received_val - total_val
        is_invalid = received_val > 0 and change < -0.01 
        return True, f"${max(0, change):,.2f}", is_invalid
    
    # Al final de register_callbacks(app) en sales.py:

    app.clientside_callback(
        """
        function(n_clicks) {
            if (n_clicks > 0) {
                const now = new Date();
                // Retorna la fecha en formato ISO local
                const offset = now.getTimezoneOffset() * 60000;
                const localISOTime = (new Date(now - offset)).toISOString().slice(0, -1);
                return localISOTime;
            }
            return null;
        }
        """,
        Output('client-timestamp-store', 'data'),
        Input('btn-finalize-sale', 'n_clicks')
    )

    @app.callback(
        [Output("download-sales-template", "data"),
         Output("btn-download-sales-template", "disabled")], # Nuevo output para el estado del botón
        Input("btn-download-sales-template", "n_clicks"),
        prevent_initial_call=True
    )
    def download_sales_tpl(n):
        if not n: raise PreventUpdate
        
        # Importamos y generamos la plantilla desde resumen_excel.py
        from resumen_excel import generate_sales_template
        folder = generate_sales_template()
        
        # Preparamos el archivo para el navegador
        content = dcc.send_bytes(folder.getvalue(), "Plantilla_Importar_Ventas.xlsx")
        
        # Retornamos el archivo y volvemos a habilitar el botón (False para disabled)
        return content, False

    # sales.py - Reemplazar este callback específico

    # sales.py - Callback de filtrado corregido
    # En sales.py -> Callback: update_products_by_location

    # --- sales.py ---

    @app.callback(
        Output('sale-product-dropdown', 'options'),
        Output('sale-product-dropdown', 'value'),
        Output('lbl-source-info', 'children'),
        Output('sale-channel-dropdown', 'value'),     # Asigna el canal automáticamente
        Output('sale-channel-dropdown', 'disabled'),  # Bloquea el selector
        [Input('sale-location-source', 'value'),
        Input('products-info-store', 'data')], 
        State('channels-info-store', 'data')
    )
    def update_products_by_location(location_id, prods_map, chan_info):
        if not prods_map: 
            return [], None, "Selecciona un origen de stock.", None, False
        
        options = []
        
        # --- LÓGICA DE CANAL AUTOMÁTICO ---
        if location_id == 'MAIN' or not location_id:
            # Venta desde bodega: Puedes elegir cualquier canal (Instagram, Feria, etc)
            selected_channel = None 
            disable_channel = False
            location_name = "Bodega Principal"
        else:
            # Venta desde consignación: El "Canal de Venta" es obligatoriamente el lugar físico
            # Esto asegura que la comisión se calcule sobre esa tienda específica
            selected_channel = int(location_id)
            disable_channel = True
            location_name = chan_info.get(str(location_id), {}).get('name', 'Punto de Venta')

        # --- FILTRADO DE PRODUCTOS ---
        for pid, info in prods_map.items():
            if not location_id or location_id == 'MAIN':
                stock_avail = info.get('main', 0)
            else:
                stock_avail = info.get('channels', {}).get(str(location_id), 0)
            
            if stock_avail > 0:
                options.append({
                    'label': f"{info['name']} - {info.get('category', 'S/C')} (Stock: {stock_avail})", 
                    'value': int(pid)
                })
                    
        options.sort(key=lambda x: x['label'])
        return options, None, f"Descontando de: {location_name}", selected_channel, disable_channel
    
    @app.callback(
        Output("download-sales-errors", "data"),
        Input("btn-download-errors", "n_clicks"),
        State("store-error-df", "data"),
        prevent_initial_call=True
    )
    def download_import_errors(n, error_data):
        if not n or not error_data:
            raise PreventUpdate
        
        # Convertimos la lista de diccionarios de vuelta a un DataFrame
        df_err = pd.DataFrame(error_data)
        
        # Reordenamos las columnas para que el motivo del error aparezca primero
        cols = ['MOTIVO_ERROR'] + [c for c in df_err.columns if c != 'MOTIVO_ERROR']
        df_err = df_err[cols]

        # Creamos el archivo Excel en memoria
        output = io.BytesIO()
        with pd.ExcelWriter(output, engine='xlsxwriter') as writer:
            df_err.to_excel(writer, index=False, sheet_name='Errores_Importacion')
        
        return dcc.send_bytes(output.getvalue(), f"errores_venta_{datetime.now().strftime('%H%M%S')}.xlsx")
    
    @app.callback(
        [Output("container-import-validation", "style", allow_duplicate=True),
        Output(STORE_ID, "data", allow_duplicate=True),
        Output("store-data-signal", "data", allow_duplicate=True),
        Output("btn-confirm-final-import", "disabled", allow_duplicate=True),
        Output("modal-confirm-errors", "is_open"),
        Output("modal-error-body-content", "children"),
        Output("btn-force-import-valid", "disabled")], # <-- 7mo Output
        [Input("btn-confirm-final-import", "n_clicks"),
        Input("btn-force-import-valid", "n_clicks"),
        Input("btn-return-to-editor", "n_clicks")],
        [State("table-import-editor", "data"),
        State("upload-sales-update-stock", "value")],
        prevent_initial_call=True
    )
    def commit_editor_to_db(n_main, n_force, n_return, table_data, update_stock):
        ctx = callback_context
        if not ctx.triggered or not table_data:
            raise PreventUpdate
        
        trig_id = ctx.triggered[0]['prop_id'].split('.')[0]
        uid = int(current_user.id)
        
        df_all = pd.DataFrame(table_data)
        
        # --- SOLUCIÓN AL KEYERROR: Aseguramos que la columna exista ---
        if 'motivo_error' not in df_all.columns:
            df_all['motivo_error'] = ""
            
        df_valid = df_all[df_all['motivo_error'] == ""].copy()
        error_count = len(df_all) - len(df_valid)

        # 1. BOTÓN VOLVER (Cierra el modal y permite seguir editando)
        if trig_id == "btn-return-to-editor":
            # Agregamos el 7mo valor (False para disabled)
            return no_update, no_update, no_update, False, False, "", False

        # 2. BOTÓN PRINCIPAL: Validamos si hay errores antes de proceder
        if trig_id == "btn-confirm-final-import":
            if error_count > 0:
                msg = html.Div([
                    html.P([html.I(className="bi bi-exclamation-triangle-fill me-2 text-warning"),
                            f"Se detectaron ", html.B(f"{error_count} filas con errores."), " en tu tabla."]),
                    html.P("Si procedes, solo se guardarán las filas blancas y se ignorarán las rojas.", className="small"),
                    html.P("¿Deseas realizar la importación parcial?", className="fw-bold")
                ])
                # Agregamos el 7mo valor
                return no_update, no_update, no_update, False, True, msg, False
            
            if df_valid.empty:
                # Agregamos el 7mo valor
                return no_update, show_msg("⚠️ No hay filas listas para procesar.", "warning"), no_update, False, False, "", False

        # 3. LÓGICA DE GUARDADO FINAL (Si no hay errores o si el usuario aceptó forzar)
        if trig_id == "btn-force-import-valid" or (trig_id == "btn-confirm-final-import" and error_count == 0):
            try:
                # Maestros frescos para el mapeo final
                prods_db = load_products(uid)
                chans_db = get_channels(uid)
                sku_map = {clean_string(r['sku']): r for _, r in prods_db.iterrows() if r['sku']}
                name_map = {clean_string(r['name']): r for _, r in prods_db.iterrows()}
                chan_map = {clean_string(r['name']): int(r['channel_id']) for _, r in chans_db.iterrows()}

                count_success = 0

                with engine.connect() as conn:
                    with conn.begin(): # Transacción Atómica
                        for _, row in df_valid.iterrows():
                            # Generamos un ID de ticket único por cada línea del Excel
                            unit_invoice_id = "IMP-" + str(uuid.uuid4())[:8].upper()
                            
                            c_sku = clean_string(row.get('sku'))
                            c_name = clean_string(row.get('nombre'))
                            
                            # Búsqueda segura (fix para ambiguous Series)
                            prod_info = sku_map.get(c_sku)
                            if prod_info is None:
                                prod_info = name_map.get(c_name)
                            
                            if prod_info is None: continue

                            pid = int(prod_info['product_id'])
                            qty = float(row.get('cantidad', 0))
                            
                            if update_stock:
                                # Doble verificación de stock real en BD
                                res = conn.execute(
                                    text("SELECT stock, name FROM products WHERE product_id=:p AND user_id=:u FOR UPDATE"),
                                    {"p": pid, "u": uid}
                                ).fetchone()
                                
                                current_db_stock = float(res[0] if res else 0)
                                if qty > current_db_stock:
                                    raise ValueError(f"El stock de '{res[1]}' cambió. Disponible: {current_db_stock:g}")

                            # Inserción de venta con todos los campos necesarios
                            conn.execute(text("""
                                INSERT INTO sales (user_id, product_id, channel_id, invoice_id, quantity, 
                                                total_amount, cogs_total, sale_date, discount_amount, notes,
                                                payment_method, cash_received, change_returned)
                                VALUES (:uid, :pid, :cid, :inv, :qty, :total, :cogs, :date, :disc, :notes,
                                        :pm, :cr, :chg)
                            """), {
                                "uid": uid, "pid": pid, "cid": chan_map.get(clean_string(row.get('canal'))),
                                "inv": unit_invoice_id, "qty": qty, 
                                "total": (float(prod_info['price']) * qty) - float(row.get('descuento', 0) or 0),
                                "cogs": float(prod_info['cost']) * qty, "date": pd.to_datetime(row['fecha']),
                                "disc": float(row.get('descuento', 0) or 0), 
                                "notes": row.get('notas') or f"Importación Masiva {unit_invoice_id}",
                                "pm": "Efectivo", "cr": 0, "chg": 0
                            })

                            if update_stock:
                                conn.execute(text("UPDATE products SET stock=stock-:q WHERE product_id=:p AND user_id=:u"), {"q":qty, "p":pid, "u":uid})
                            
                            count_success += 1

                # Aquí ya tenías los 7 valores correctamente
                return {"display": "none"}, show_msg(f"✅ ¡Éxito! {count_success} ventas importadas.", "success"), {'type': 'sales_update', 'ts': time.time()}, False, False, "", False
                
            except Exception as e:
                return no_update, show_msg(f"Error: {str(e)}", "danger"), no_update, False, False, "", False

        raise PreventUpdate