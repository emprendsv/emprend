# expenses.py
from dash import dcc, html, dash_table, no_update, callback_context
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output, State
from dash.dash_table.Format import Format, Scheme
import pandas as pd
import base64
import io
import dash
from flask_login import current_user
from datetime import datetime
from sqlalchemy import text
from dash.exceptions import PreventUpdate
import time

from app import app
from ui_helper import show_msg, STORE_ID  # <--- IMPORTANTE

from database import (
    load_expenses_detailed, load_expense_categories, get_expense_category_options,
    add_expense_category_strict, add_expense_concept, get_expense_concept_options,
    load_expense_concepts, delete_expense_concept, delete_expense, delete_expense_category,
    delete_expenses_bulk, engine,
    update_expense_concept, update_expense_category_strict
)
def clean_string(val):
    if pd.isna(val): return ""
    return str(val).strip().lower()

def get_layout():
    return html.Div([
        # --- STORES (Almacenamiento temporal de IDs) ---
        dcc.Store(id='store-expense-id-to-delete'),
        dcc.Store(id='store-expense-id-to-edit'),
        dcc.Store(id='store-concept-id-to-delete'),
        dcc.Store(id='store-concept-id-to-edit'),
        dcc.Store(id='store-exp-cat-id-to-delete'),
        dcc.Store(id='store-exp-cat-id-to-edit'),
        dcc.Store(id='cache-categories', storage_type='memory'), 
        dcc.Store(id='cache-concepts', storage_type='memory'),

        # ==============================================================================
        # 1. MODALES DE EDICIÓN Y ELIMINACIÓN
        # ==============================================================================

        # --- A. EDITAR GASTO ---
        dbc.Modal([
            dbc.ModalHeader("Editar Gasto"),
            dbc.ModalBody([
                html.Div(id="alert-edit-expense"),
                html.Label("Concepto"),
                dcc.Dropdown(id='dropdown-edit-concept', placeholder="Seleccionar nuevo concepto"),
                html.Label("Monto", className="mt-2"),
                dbc.Input(id='input-edit-amount', type='number'),
                html.Label("Fecha", className="mt-2"),
                dcc.DatePickerSingle(id='date-edit-expense', display_format='YYYY-MM-DD', className="d-block")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-exp", className="me-2"),
                dcc.Loading(
                    dbc.Button("Guardar", id="save-edit-exp", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-edit-exp", is_open=False),

        # --- B. ELIMINAR GASTO ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación"),
            dbc.ModalBody("¿Estás seguro de que deseas eliminar este gasto?"),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-del-exp", className="me-2"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-del-exp", color="danger"),
                    type="circle"
                )
            ])
        ], id="modal-del-exp", is_open=False),

        # --- C. EDITAR CONCEPTO ---
        dbc.Modal([
            dbc.ModalHeader("Editar Concepto"),
            dbc.ModalBody([
                html.Div(id="alert-edit-concept"),
                html.Label("Nombre del Concepto"),
                dbc.Input(id='input-edit-con-name'),
                html.Label("Categoría Padre", className="mt-2"),
                dcc.Dropdown(id='dropdown-edit-con-cat')
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-con", className="me-2"),
                dcc.Loading(
                    dbc.Button("Guardar", id="save-edit-con", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-edit-con", is_open=False),

        # --- D. ELIMINAR CONCEPTO ---
        dbc.Modal([
            dbc.ModalHeader("Eliminar Concepto"),
            dbc.ModalBody("¿Eliminar este concepto? Si tiene gastos asociados, podría causar errores o perderse el historial."),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-del-con", className="me-2"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-del-con", color="danger"),
                    type="circle"
                )
            ])
        ], id="modal-del-con", is_open=False),

        # --- E. EDITAR CATEGORÍA ---
        dbc.Modal([
            dbc.ModalHeader("Editar Categoría"),
            dbc.ModalBody([
                html.Div(id="alert-edit-cat"),
                html.Label("Nombre de la Categoría"),
                dbc.Input(id='input-edit-cat-name')
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-edit-cat", className="me-2"),
                dcc.Loading(
                    dbc.Button("Guardar", id="save-edit-cat", color="primary"),
                    type="circle"
                )
            ])
        ], id="modal-edit-cat", is_open=False),

        # --- F. ELIMINAR CATEGORÍA ---
        dbc.Modal([
            dbc.ModalHeader("Eliminar Categoría"),
            dbc.ModalBody("¿Eliminar esta categoría? Esto podría afectar a todos los conceptos y gastos asociados."),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="cancel-del-cat", className="me-2"),
                dcc.Loading(
                    dbc.Button("Eliminar", id="confirm-del-cat", color="danger"),
                    type="circle"
                )
            ])
        ], id="modal-del-exp-cat", is_open=False),

        # ==============================================================================
        # 2. NUEVOS MODALES DE GESTIÓN (Tus nuevos Managers)
        # ==============================================================================
        
        # --- MANAGER DE CATEGORÍAS ---
        dbc.Modal([
            dbc.ModalHeader("Gestión de Categorías de Gasto"),
            dbc.ModalBody([
                dbc.Row([
                    dbc.Col([
                        html.H5("Nueva Categoría", className="mb-3"),
                        html.Div(id="alert-add-category"),
                        html.Label("Nombre Categoría", className="small fw-bold"),
                        dbc.Input(id='input-category-name', placeholder="Ej: Marketing", className="mb-3"),
                        dcc.Loading(
                            dbc.Button("Crear Categoría", id="btn-save-category", color="primary", className="w-100"),
                            type="circle"
                        )
                    ], xs=12, md=4, className="mb-4 mb-md-0"),
                    dbc.Col([
                        html.H5("Categorías Existentes"),
                        dash_table.DataTable(
                            id='table-categories',
                            columns=[{"name": "Nombre", "id": "name"}, {"name": "Editar", "id": "editar"}, {"name": "Eliminar", "id": "eliminar"}],
                            data=[], page_size=1000, style_table={'overflowX': 'auto', 'height': '200px', 'overflowY': 'auto'}, 
                            style_cell={'textAlign': 'left'},
                            style_cell_conditional=[
                                {'if': {'column_id': 'eliminar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'},
                                {'if': {'column_id': 'editar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'}
                            ]
                        )
                    ], xs=12, md=8)
                ])
            ]),
            dbc.ModalFooter(dbc.Button("Cerrar", id="close-cat-manager", className="ms-auto", color="secondary")),
        ], id="modal-cat-manager", is_open=False, size="xl"),
        
        # --- MANAGER DE CONCEPTOS ---
        dbc.Modal([
            dbc.ModalHeader("Gestión de Conceptos de Gasto"),
            dbc.ModalBody([
                dbc.Row([
                    dbc.Col([
                        html.H5("Nuevo Concepto", className="mb-3"),
                        html.Div(id="alert-add-concept"),
                        html.Label("Categoría Padre", className="small fw-bold"),
                        dcc.Dropdown(id='dropdown-parent-category', placeholder="Selecciona categoría...", className="mb-3"),
                        html.Label("Nombre del Concepto", className="small fw-bold"),
                        dbc.Input(id='input-concept-name', placeholder="Ej: Pauta Instagram", className="mb-3"),
                        dcc.Loading(
                            dbc.Button("Crear Concepto", id="btn-save-concept", color="primary", className="w-100"),
                            type="circle"
                        )
                    ], xs=12, md=4, className="mb-4 mb-md-0"),
                    dbc.Col([
                        html.H5("Conceptos Existentes"),
                        dash_table.DataTable(
                            id='table-concepts',
                            columns=[
                                {"name": "Categoría", "id": "category_name"},
                                {"name": "Concepto", "id": "concept_name"},
                                {"name": "Editar", "id": "editar"},
                                {"name": "Eliminar", "id": "eliminar"}
                            ],
                            data=[], page_size=1000, style_table={'overflowX': 'auto', 'height': '200px', 'overflowY': 'auto'},
                            style_cell={'textAlign': 'left'},
                            style_cell_conditional=[
                                {'if': {'column_id': 'eliminar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'},
                                {'if': {'column_id': 'editar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'}
                            ]
                        )
                    ], xs=12, md=8)
                ])
            ]),
            dbc.ModalFooter(dbc.Button("Cerrar", id="close-con-manager", className="ms-auto", color="secondary")),
        ], id="modal-con-manager", is_open=False, size="xl"),
        
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Errores en Importación de Gastos"), className="bg-warning"),
            dbc.ModalBody(id="modal-exp-error-body-content"),
            dbc.ModalFooter([
                dbc.Button("Volver al Editor", id="btn-return-to-exp-editor", color="secondary"),
                dcc.Loading(
                    dbc.Button("Importar solo los válidos", id="btn-force-import-valid-exp", color="primary", className="fw-bold"),
                    type="circle"
                )
            ])
        ], id="modal-confirm-exp-errors", is_open=False, centered=True),
        # ==============================================================================
        # 3. PESTAÑAS PRINCIPALES
        # ==============================================================================
        dbc.Tabs(id="expense-tabs", active_tab="tab-add-expense", children=[
            
            # TAB 1: REGISTRAR GASTO
            dbc.Tab(label="Registrar Gasto", tab_id="tab-add-expense", children=[
                dbc.Card(className="m-2 m-md-4 pos-card", children=[
                    dbc.CardHeader("REGISTRAR NUEVO GASTO", className="pos-card-header-dark"),
                    dbc.CardBody(className="p-4", children=[
                        html.Div(id="alert-add-expense"),
                        dbc.Row([
                            dbc.Col([
                                html.Label("Categoría del Gasto", className="fw-bold small"),
                                # Dropdown + Botón (+)
                                html.Div(className="d-flex align-items-center mb-3", children=[
                                    dcc.Dropdown(id='dropdown-expense-categories', 
                                                 placeholder="Busca la categoría...", 
                                                 options=[], 
                                                 className="me-2 flex-grow-1 modern-input",
                                                 style={'flex': '1'}),
                                    dbc.Button("+", id="btn-open-cat-manager", size="sm", className="p-1 btn-glow-success", style={'width': '35px', 'height': '35px'})
                                ]),
                                html.Div(id="alert-category-select")
                            ], xs=12, md=6, className="mb-3 mb-md-0"),
                            dbc.Col([
                                html.Label("Concepto del Gasto", className="fw-bold small"),
                                # Dropdown + Botón (+)
                                html.Div(className="d-flex align-items-center mb-3", children=[
                                    dcc.Dropdown(id='dropdown-expense-concepts', 
                                                 placeholder="Busca el concepto...", 
                                                 options=[], 
                                                 className="me-2 flex-grow-1 modern-input",
                                                 style={'flex': '1'}),
                                    dbc.Button("+", id="btn-open-con-manager", size="sm", className="p-1 btn-glow-success", style={'width': '35px', 'height': '35px'})
                                ])
                            ], xs=12, md=6),
                        ]),
                        dbc.Row([
                            dbc.Col([
                                html.Label("Monto", className="fw-bold small"),
                                dbc.Input(id='input-expense-amount', type='number', min=0, placeholder="0.00", className="modern-input")
                            ], xs=12, md=6),
                        ], className="mb-4"),
                        dcc.Loading(
                            dbc.Button("Guardar Gasto", id="btn-save-expense", className="btn-glow-success px-4 py-2 w-100 w-md-auto"),
                            type="circle"
                        )
                    ])
                ]),
            ]),

            # TAB 2: HISTORIAL
            dbc.Tab(label="Historial", tab_id="tab-history", children=[
                html.Div(className="p-2 p-md-4", children=[
                    
                    # Importar Excel (Accordion)
                    dbc.Accordion([
                        # Dentro de expenses.py -> get_layout() -> AccordionItem de Gastos
                        dbc.AccordionItem([
                            html.Div([
                                html.H6([html.I(className="bi bi-info-circle-fill me-2"), "Instrucciones de Importación"], className="fw-bold mb-2"),
                                html.P("Asegúrate de que tu archivo Excel contenga las siguientes columnas:", className="small mb-1"),
                                html.Ol([
                                    html.Li([html.B("OBLIGATORIAS: "), "Categoria, Concepto, Monto, Fecha"], className="text-danger small"),
                                    html.Li("La fecha debe ser válida (ej: 2024-05-30).", className="text-muted small"),
                                    html.Li("Una vez ya tengas todo correcto, sube el archivo",className="text-muted small"),
                                    html.Li("Abajo aparecera un cuadro de dicion y luego puedes importar la data.",className="text-muted small")
                                ], className="mb-3"),

                                # Botón de Descarga y Componente Download
                                dcc.Download(id="download-expenses-template"),
                                dbc.Button(
                                    [html.I(className="fas fa-file-download me-2"), "Descargar Plantilla (.xlsx)"],
                                    id="btn-download-expenses-template",
                                    color="outline-success", size="sm", className="fw-bold mb-3"
                                ),

                                dcc.Upload(
                                    id='upload-expenses-data',
                                    children=html.Div(['Arrastra tu archivo o ', html.A('Selecciona Archivo Excel', className="fw-bold text-primary")]),
                                    style={
                                        'width': '100%', 'height': '60px', 'lineHeight': '60px',
                                        'borderWidth': '1px', 'borderStyle': 'dashed', 'borderRadius': '5px',
                                        'textAlign': 'center', 'cursor': 'pointer', 'backgroundColor': '#f8f9fa'
                                    },
                                    multiple=False
                                ),
                                html.Div(id='upload-expenses-output', className="mt-2")
                            ])
                        ], title="📥 Importar Gastos desde Excel")
                    
                    
                    ], start_collapsed=True, className="mb-4"),
                    
                    html.Div(id="container-exp-import-validation", style={"display": "none"}, children=[
                        dbc.Card(className="shadow-sm border-primary mb-4", children=[
                            dbc.CardHeader(className="bg-primary text-white d-flex justify-content-between align-items-center py-2", children=[
                                html.H5([html.I(className="bi bi-pencil-square me-2"), "Editor de Validación de Gastos"], className="mb-0 fs-6"),
                                dbc.Button("X Cancelar", id="btn-abort-exp-import", color="light", size="sm", outline=True)
                            ]),
                            dbc.CardBody([
                                html.Div([
                                    html.P([
                                        html.I(className="bi bi-info-circle-fill me-2 text-primary"),
                                        html.B("Instrucciones: "), "Corrige las celdas en rojo. Al terminar, presiona ", 
                                        html.Span("Re-Validar", className="badge bg-warning text-dark"), 
                                        " para confirmar los cambios."
                                    ], className="small mb-2"),
                                ], className="bg-light p-2 rounded border mb-3"),
                                
                                html.Div(id="exp-validation-summary-text", className="mb-3"),
                                
                                dash_table.DataTable(
                                    id='table-exp-import-editor',
                                    columns=[
                                        {"name": "Categoría", "id": "categoria", "editable": True},
                                        {"name": "Concepto", "id": "concepto", "editable": True},
                                        {"name": "Monto", "id": "monto", "editable": True, "type": "numeric"},
                                        {"name": "Fecha", "id": "fecha", "editable": True},
                                        {"name": "MOTIVO DEL ERROR", "id": "motivo_error", "editable": False},
                                    ],
                                    data=[],
                                    row_deletable=True,
                                    style_table={'overflowX': 'auto', 'maxHeight': '400px'},
                                    style_header={'backgroundColor': '#f8f9fa', 'fontWeight': 'bold', 'fontSize': '0.8rem'},
                                    style_cell={'textAlign': 'left', 'fontSize': '0.85rem', 'padding': '5px'},
                                    style_data_conditional=[{
                                        'if': {'filter_query': '{motivo_error} != ""'},
                                        'backgroundColor': '#fff5f5', 'color': '#c53030'
                                    }]
                                ),
                                
                                dbc.Row([
                                    dbc.Col([
                                        dcc.Download(id="download-exp-template"),
                                        dcc.Loading(
                                            dbc.Button("Re-Validar Cambios", id="btn-revalidate-exp", color="warning", size="sm", className="me-2 fw-bold"),
                                            type="circle"
                                        ),
                                        dcc.Loading(
                                            dbc.Button("IMPORTAR GASTOS VÁLIDOS", id="btn-confirm-exp-import", color="success", className="fw-bold"),
                                            type="circle"
                                        )
                                    ], width="auto", className="ms-auto d-flex align-items-center")
                                ], className="mt-3")
                            ])
                        ])
                    ]),
                    # Tabla Historial
                    dbc.Row([
                        dbc.Col(html.H4("Historial de Gastos"), width="auto"),
                        dbc.Col([
                            dcc.Loading(
                                dbc.Button("Borrar Seleccionados", id="btn-bulk-del-exp", color="danger", size="sm"),
                                type="circle"
                            )
                        ], width="auto", className="ms-auto")
                    ], className="mb-3 align-items-center"),
                    
                    html.Div(id="output-bulk-del-exp"),
                    
                    dash_table.DataTable(
                        id='table-expenses-history',
                        columns=[
                            {"name": "Fecha", "id": "fecha_fmt"},
                            {"name": "Categoría", "id": "categoria"},
                            {"name": "Concepto", "id": "concepto"},
                            {"name": "Monto", "id": "amount", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed)},
                            {"name": "Editar", "id": "editar"},
                            {"name": "Eliminar", "id": "eliminar"}
                        ],
                        data=[], page_size=15, row_selectable='multi', selected_rows=[],
                        sort_action='native', filter_action='native',
                        style_table={'overflowX': 'auto'},
                        style_cell={'textAlign': 'left', 'minWidth': '100px'},
                        style_cell_conditional=[
                            {'if': {'column_id': 'eliminar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'},
                            {'if': {'column_id': 'editar'}, 'cursor': 'pointer', 'textAlign': 'center', 'width': '80px'}
                        ]
                    )
                ])
            ]),
        ])
    ])

def validate_expenses_dataframe(df, uid):
    if df.empty:
        return df, 0, 0

    from database import load_expense_categories, load_expense_concepts
    cats_db = load_expense_categories(uid)
    cons_db = load_expense_concepts(uid)
    
    # Mapas de búsqueda con limpieza
    cat_map = {clean_string(r['name']): int(r['expense_category_id']) for _, r in cats_db.iterrows()}
    con_map = {(clean_string(r['category_name']), clean_string(r['concept_name'])): int(r['concept_id']) 
               for _, r in cons_db.iterrows()}

    df_result = df.copy()
    error_list = []
    
    for i, row in df_result.iterrows():
        msgs = []
        c_cat = clean_string(row.get('categoria'))
        c_con = clean_string(row.get('concepto'))
        
        # 1. Validar Categoría
        if c_cat not in cat_map:
            msgs.append("Categoría no encontrada")
        
        # 2. Validar Concepto (Búsqueda por el par Categoría-Concepto)
        if (c_cat, c_con) not in con_map:
            msgs.append("Concepto no existe en esta categoría")
            
        # 3. Validar Monto
        try:
            monto_val = float(row.get('monto', 0))
            if monto_val <= 0: msgs.append("Monto debe ser mayor a 0")
        except: msgs.append("Monto no es un número válido")
            
        # 4. Validar Fecha
        try:
            pd.to_datetime(row.get('fecha'))
        except: msgs.append("Fecha inválida (AAAA-MM-DD)")

        error_list.append(" | ".join(msgs))
    
    df_result['motivo_error'] = error_list
    
    # Ordenamiento: Errores primero para facilitar corrección
    df_result['_has_error'] = df_result['motivo_error'] != ""
    df_result = df_result.sort_values(by='_has_error', ascending=False).drop(columns=['_has_error'])
    
    v_n = len(df_result[df_result['motivo_error'] == ""])
    e_n = len(df_result[df_result['motivo_error'] != ""])
    return df_result, v_n, e_n


def register_callbacks(app):
    @app.callback(
        [Output("container-exp-import-validation", "style"),
         Output("table-exp-import-editor", "data"),
         Output("exp-validation-summary-text", "children"),
         Output("btn-revalidate-exp", "disabled"),
         Output("btn-confirm-exp-import", "disabled"),
         Output('upload-expenses-output', 'children')],
        [Input("upload-expenses-data", "contents"),
         Input("btn-revalidate-exp", "n_clicks"),
         Input("btn-abort-exp-import", "n_clicks")],
        State("table-exp-import-editor", "data"),
        prevent_initial_call=True
    )
    def handle_exp_import_workflow(contents, n_reval, n_abort, table_data):
        ctx = callback_context
        trig = ctx.triggered[0]['prop_id']
        uid = int(current_user.id)

        # 1. Cancelar
        if "btn-abort" in trig: 
            return {"display": "none"}, [], "", False, False, ""

        # 2. Cargar archivo nuevo
        if "upload-expenses-data" in trig and contents:
            content_type, content_string = contents.split(',')
            decoded = base64.b64decode(content_string)
            
            # CAMBIO AQUÍ: Agregamos engine='openpyxl' para evitar el ValueError
            try:
                df = pd.read_excel(io.BytesIO(decoded), engine='openpyxl')
            except Exception as e:
                # Si falla openpyxl, intentamos cargarlo sin motor por si es un formato antiguo
                df = pd.read_excel(io.BytesIO(decoded))
            
            df.columns = [str(c).lower().strip() for c in df.columns]
            
            df_val, v_n, e_n = validate_expenses_dataframe(df, uid)
            msg = html.Div([
                dbc.Badge(f"{v_n} listos", color="success", className="me-2"),
                dbc.Badge(f"{e_n} errores (revisa las primeras filas)", color="danger" if e_n > 0 else "success")
            ])
            return {"display": "block"}, df_val.to_dict('records'), msg, False, False, ""

        # 3. Re-validar cambios
        if "btn-revalidate" in trig and table_data:
            df = pd.DataFrame(table_data)
            if 'motivo_error' in df.columns: del df['motivo_error']
            df_val, v_n, e_n = validate_expenses_dataframe(df, uid)
            return no_update, df_val.to_dict('records'), f"Actualizado: {v_n} listos para importar.", False, False, no_update

        raise PreventUpdate
    
    @app.callback(
        [Output("container-exp-import-validation", "style", allow_duplicate=True),
         Output(STORE_ID, "data", allow_duplicate=True),
         Output("store-data-signal", "data", allow_duplicate=True),
         Output("btn-confirm-exp-import", "disabled", allow_duplicate=True),
         Output("modal-confirm-exp-errors", "is_open"),
         Output("modal-exp-error-body-content", "children"),
         Output("btn-force-import-valid-exp", "disabled")], # 7 Outputs totales
        [Input("btn-confirm-exp-import", "n_clicks"),
         Input("btn-force-import-valid-exp", "n_clicks"),
         Input("btn-return-to-exp-editor", "n_clicks")],
        State("table-exp-import-editor", "data"),
        prevent_initial_call=True
    )
    def commit_exp_editor_to_db(n_main, n_force, n_return, table_data):
        ctx = callback_context
        if not ctx.triggered or not table_data:
            raise PreventUpdate
        
        trig_id = ctx.triggered[0]['prop_id'].split('.')[0]
        uid = int(current_user.id)
        
        df_all = pd.DataFrame(table_data)
        
        # Garantizar que la columna exista para evitar KeyError
        if 'motivo_error' not in df_all.columns:
            df_all['motivo_error'] = ""
            
        df_valid = df_all[df_all['motivo_error'] == ""].copy()
        error_count = len(df_all) - len(df_valid)

        # 1. Si decide volver para corregir
        if trig_id == "btn-return-to-exp-editor":
            return no_update, no_update, no_update, False, False, "", False

        # 2. Si presionó el botón principal de la tabla
        if trig_id == "btn-confirm-exp-import":
            if error_count > 0:
                msg = html.Div([
                    html.P([html.I(className="bi bi-exclamation-octagon me-2 text-danger"),
                            f"Atención: Tienes ", html.B(f"{error_count} registros con errores.")]),
                    html.P("Si continúas, el sistema solo importará los gastos válidos (filas blancas).", className="small"),
                    html.P("¿Deseas proceder?", className="fw-bold")
                ])
                # Retornamos True para abrir el modal
                return no_update, no_update, no_update, False, True, msg, False
            
            if df_valid.empty:
                return no_update, show_msg("No hay gastos válidos para importar. Corrige los errores en rojo.", "danger"), no_update, False, False, "", False

        # 3. Lógica de inserción final (Sin errores o confirmación forzada)
        if trig_id == "btn-force-import-valid-exp" or (trig_id == "btn-confirm-exp-import" and error_count == 0):
            try:
                from database import load_expense_concepts, engine
                cons_db = load_expense_concepts(uid) #
                con_map = {(clean_string(r['category_name']), clean_string(r['concept_name'])): int(r['concept_id']) 
                           for _, r in cons_db.iterrows()}

                with engine.connect() as conn:
                    with conn.begin(): # Transacción atómica
                        for _, row in df_valid.iterrows():
                            key = (clean_string(row['categoria']), clean_string(row['concepto']))
                            cid = con_map.get(key)
                            if cid:
                                conn.execute(text("""
                                    INSERT INTO expenses (expense_concept_id, amount, expense_date, user_id)
                                    VALUES (:cid, :amt, :dt, :uid)
                                """), {
                                    "cid": cid, "amt": float(row['monto']),
                                    "dt": pd.to_datetime(row['fecha']), "uid": uid
                                })

                # Retornamos los 7 valores, cerrando el editor y el modal
                return {"display": "none"}, show_msg(f"✅ ¡Éxito! Se importaron {len(df_valid)} gastos.", "success"), {'type': 'exp_update', 'ts': time.time()}, False, False, "", False
            except Exception as e:
                return no_update, show_msg(f"Error en la base de datos: {str(e)}", "danger"), no_update, False, False, "", False

        raise PreventUpdate
    
    # --- 1. CARGA DE DATOS Y ACTUALIZACIÓN DE "FOTOGRAFÍA" (CACHE) ---
    @app.callback(
        Output('table-expenses-history', 'data'), 
        Output('cache-categories', 'data'),       
        Output('cache-concepts', 'data'),         
        Output('table-categories', 'data'),       
        Output('table-concepts', 'data'),         
        [Input('expense-tabs', 'active_tab'), Input('store-data-signal', 'data')]
    )
    def refresh_data_and_cache(tab, signal):
        if not current_user.is_authenticated: raise PreventUpdate
        uid = int(current_user.id)
        
        expenses = load_expenses_detailed(uid)
        expenses['fecha_fmt'] = expenses['expense_date'].dt.strftime('%Y-%m-%d')
        expenses['eliminar'] = "🗑️"; expenses['editar'] = "✏️"; expenses['id'] = expenses['expense_id']

        cats = load_expense_categories(uid)
        if not cats.empty and 'is_active' in cats.columns:
            cats = cats[cats['is_active'] == True]

        cats['eliminar'] = "🗑️"; cats['editar'] = "✏️"; cats['id'] = cats['expense_category_id']
        cats_data = cats.to_dict('records')

        concepts = load_expense_concepts(uid)
        if not concepts.empty and 'is_active' in concepts.columns:
            concepts = concepts[concepts['is_active'] == True]
        concepts['eliminar'] = "🗑️"; concepts['editar'] = "✏️"; concepts['id'] = concepts['concept_id']
        concepts_data = concepts.to_dict('records')

        return expenses.to_dict('records'), cats_data, concepts_data, cats_data, concepts_data

    # --- 2. DROPDOWNS ---
    @app.callback(
        Output('dropdown-expense-categories', 'options'),
        Output('dropdown-parent-category', 'options'), 
        Output('dropdown-edit-con-cat', 'options'),    
        Input('cache-categories', 'data')              
    )
    def update_category_dropdowns(cats_data):
        if not cats_data: return [], [], []
        options = [{'label': c['name'], 'value': c['expense_category_id']} for c in cats_data if c.get('is_active', True)]
        return options, options, options

    @app.callback(Output('dropdown-edit-concept', 'options'), Input('cache-concepts', 'data'))
    def update_edit_concept_dropdown(cons_data):
        if not cons_data: return []
        return [{'label': c['concept_name'], 'value': c['concept_id']} for c in cons_data]

    # --- 3. FILTRO RÁPIDO (CORREGIDO) ---
    @app.callback(
        Output('dropdown-expense-concepts', 'options'),
        Output('dropdown-expense-concepts', 'value'),
        Output('alert-category-select', 'children'),
        Input('dropdown-expense-categories', 'value'),
        # CAMBIO AQUÍ: De State a Input para que se refresque automáticamente al crear uno nuevo
        Input('cache-concepts', 'data')  
    )
    def filter_concepts_by_category_cached(selected_cat_id, all_concepts_data):
        # El resto de la función queda igual
        if not current_user.is_authenticated: raise PreventUpdate
        
        if not all_concepts_data:
            return [], None, None

        filtered_opts = [
            {'label': c['concept_name'], 'value': c['concept_id']} 
            for c in all_concepts_data 
            if c['expense_category_id'] == selected_cat_id
        ]
        
        return filtered_opts, None, None

    # --- 3. CRUD (Managers) ---
    
    # Toggle Modales
    @app.callback(Output('modal-cat-manager', 'is_open'), Input('btn-open-cat-manager', 'n_clicks'), Input('close-cat-manager', 'n_clicks'), State('modal-cat-manager', 'is_open'), prevent_initial_call=True)
    def toggle_cat_manager(n_open, n_close, is_open): return not is_open

    @app.callback(Output('modal-con-manager', 'is_open'), Input('btn-open-con-manager', 'n_clicks'), Input('close-con-manager', 'n_clicks'), State('modal-con-manager', 'is_open'), prevent_initial_call=True)
    def toggle_con_manager(n_open, n_close, is_open): return not is_open

    # Guardar Categoría
    @app.callback(
        Output('alert-add-category', 'children'), 
        Output('input-category-name', 'value'), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output("btn-save-category", "disabled"), # Loading
        
        Input('btn-save-category', 'n_clicks'), 
        State('input-category-name', 'value'), 
        State('store-data-signal', 'data'), 
        prevent_initial_call=True
    )
    def save_cat(n, name, signal):
        if not n: raise PreventUpdate 
        if not name or not name.strip(): return dbc.Alert("Nombre vacío.", color="warning"), dash.no_update, dash.no_update, dash.no_update, False
        try:
            success, msg = add_expense_category_strict(name, current_user.id)
            if success:
                new_sig = {'type': 'expenses_update', 'ts': time.time()}
                return None, "", new_sig, show_msg(msg, "success"), False
            return dbc.Alert(msg, color="danger"), dash.no_update, dash.no_update, dash.no_update, False
        except Exception as e: return dbc.Alert(f"Error: {e}", color="danger"), dash.no_update, dash.no_update, dash.no_update, False

    # Guardar Concepto
    @app.callback(
        Output('alert-add-concept', 'children'), 
        Output('input-concept-name', 'value'), 
        Output('dropdown-parent-category', 'value'), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output("btn-save-concept", "disabled"), # Loading
        
        Input('btn-save-concept', 'n_clicks'), 
        [State('input-concept-name', 'value'), State('dropdown-parent-category', 'value'), State('store-data-signal', 'data')], 
        prevent_initial_call=True
    )
    def save_con(n, name, cat_id, signal):
        if not n: raise PreventUpdate
        if not cat_id: return dbc.Alert("Falta Categoría.", color="warning"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
        if not name or not name.strip(): return dbc.Alert("Falta Nombre.", color="warning"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
        try:
            success, msg = add_expense_concept(name, cat_id, current_user.id)
            if success:
                new_sig = {'type': 'expenses_update', 'ts': time.time()}
                return None, "", None, new_sig, show_msg(msg, "success"), False
            return dbc.Alert(msg, color="danger"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
        except Exception as e: return dbc.Alert(f"Error: {e}", color="danger"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False

    # Guardar Gasto
    @app.callback(
        Output('alert-add-expense', 'children'), 
        Output('input-expense-amount', 'value'), 
        Output('dropdown-expense-concepts', 'value', allow_duplicate=True), 
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output("btn-save-expense", "disabled"), # Loading
        
        Input('btn-save-expense', 'n_clicks'), 
        [State('dropdown-expense-concepts', 'value'), State('input-expense-amount', 'value'), State('store-data-signal', 'data')], 
        prevent_initial_call=True
    )
    def save_exp(n, con_id, amt, signal):
        if not n: raise PreventUpdate
        if not con_id: return dbc.Alert("Falta Concepto.", color="warning"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
        try:
            val = float(amt)
            if val <= 0: raise ValueError
        except: return dbc.Alert("Monto inválido.", color="danger"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
        try:
            pd.DataFrame([{'expense_concept_id': int(con_id), 'amount': val, 'expense_date': datetime.now(), 'user_id': int(current_user.id)}]).to_sql('expenses', engine, if_exists='append', index=False)
            new_sig = {'type': 'expenses_update', 'ts': time.time()}
            return None, "", None, new_sig, show_msg("Gasto registrado.", "success"), False
        except Exception as e: return dbc.Alert(f"Error: {e}", color="danger"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False

    # --- 4. ACCIONES (Editar/Eliminar) ---
    # (Se mantienen igual, solo abren el modal)
    @app.callback(Output('modal-edit-exp', 'is_open'), Output('store-expense-id-to-edit', 'data'), Output('dropdown-edit-concept', 'value'), Output('input-edit-amount', 'value'), Output('date-edit-expense', 'date'), Output('modal-del-exp', 'is_open'), Output('store-expense-id-to-delete', 'data'), Input('table-expenses-history', 'active_cell'), State('table-expenses-history', 'derived_virtual_data'), prevent_initial_call=True)
    def action_expenses(cell, data):
        if not cell or not data: raise PreventUpdate
        eid = cell['row_id']; col = cell['column_id']; record = next((r for r in data if r['id'] == eid), None)
        if col == 'editar' and record:
            d_val = str(record['expense_date']).split('T')[0] if record.get('expense_date') else None
            return True, eid, record.get('expense_concept_id'), record.get('amount'), d_val, False, dash.no_update
        elif col == 'eliminar': return False, dash.no_update, dash.no_update, dash.no_update, dash.no_update, True, eid
        raise PreventUpdate

    @app.callback(Output('modal-edit-con', 'is_open'), Output('store-concept-id-to-edit', 'data'), Output('dropdown-edit-con-cat', 'value'), Output('input-edit-con-name', 'value'), Output('modal-del-con', 'is_open'), Output('store-concept-id-to-delete', 'data'), Input('table-concepts', 'active_cell'), State('table-concepts', 'derived_virtual_data'), prevent_initial_call=True)
    def action_concepts(cell, data):
        if not cell: raise PreventUpdate
        cid = cell['row_id']; col = cell['column_id']
        if col == 'editar':
            record = next((r for r in data if r['id'] == cid), None)
            if record:
                try: cat_id = int(load_expense_concepts(current_user.id)[load_expense_concepts(current_user.id)['concept_id'] == cid].iloc[0]['expense_category_id'])
                except: cat_id = None
                return True, cid, cat_id, record.get('concept_name'), False, dash.no_update
        elif col == 'eliminar': return False, dash.no_update, dash.no_update, dash.no_update, True, cid
        raise PreventUpdate

    @app.callback(Output('modal-edit-cat', 'is_open'), Output('store-exp-cat-id-to-edit', 'data'), Output('input-edit-cat-name', 'value'), Output('modal-del-exp-cat', 'is_open'), Output('store-exp-cat-id-to-delete', 'data'), Input('table-categories', 'active_cell'), State('table-categories', 'derived_virtual_data'), prevent_initial_call=True)
    def action_categories(cell, data):
        if not cell: raise PreventUpdate
        cid = cell['row_id']; col = cell['column_id']
        if col == 'editar':
            record = next((r for r in data if r['id'] == cid), None)
            return True, cid, record.get('name'), False, dash.no_update
        elif col == 'eliminar': return False, dash.no_update, dash.no_update, True, cid
        raise PreventUpdate

    # --- 5. CONFIRMAR EDICIONES ---
    @app.callback(
        Output('modal-edit-exp', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('alert-edit-expense', 'children'), Output(STORE_ID, 'data', allow_duplicate=True), Output("save-edit-exp", "disabled"),
        Input('save-edit-exp', 'n_clicks'), [State('store-expense-id-to-edit', 'data'), State('dropdown-edit-concept', 'value'), State('input-edit-amount', 'value'), State('date-edit-expense', 'date')], prevent_initial_call=True
    )
    def save_edit_exp(n, eid, cid, amt, dt):
        if not n: raise PreventUpdate
        if not cid or not amt or not dt: return True, dash.no_update, dbc.Alert("Datos incompletos.", color="danger"), dash.no_update, False
        try:
            with engine.connect() as conn:
                with conn.begin(): conn.execute(text("UPDATE expenses SET expense_concept_id=:cid, amount=:amt, expense_date=:dt WHERE expense_id=:eid"), {"cid":cid, "amt":amt, "dt":dt, "eid":eid})
            new_sig = {'type': 'expenses_update', 'ts': time.time()}
            return False, new_sig, None, show_msg("Gasto actualizado", "success"), False
        except Exception as e: return True, dash.no_update, dbc.Alert(f"Error: {e}", color="danger"), dash.no_update, False

    @app.callback(
        Output('modal-edit-con', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('alert-edit-concept', 'children'), Output(STORE_ID, 'data', allow_duplicate=True), Output("save-edit-con", "disabled"),
        Input('save-edit-con', 'n_clicks'), [State('store-concept-id-to-edit', 'data'), State('input-edit-con-name', 'value'), State('dropdown-edit-con-cat', 'value')], prevent_initial_call=True
    )
    def save_edit_con(n, cid, name, cat_id):
        if not n: raise PreventUpdate
        try:
            update_expense_concept(cid, name, cat_id, current_user.id)
            new_sig = {'type': 'expenses_update', 'ts': time.time()}
            return False, new_sig, None, show_msg("Concepto actualizado", "success"), False
        except Exception as e: return True, dash.no_update, dbc.Alert(str(e), color="danger"), dash.no_update, False

    @app.callback(
        Output('modal-edit-cat', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('alert-edit-cat', 'children'), Output(STORE_ID, 'data', allow_duplicate=True), Output("save-edit-cat", "disabled"),
        Input('save-edit-cat', 'n_clicks'), [State('store-exp-cat-id-to-edit', 'data'), State('input-edit-cat-name', 'value')], prevent_initial_call=True
    )
    def save_edit_cat(n, cid, name):
        if not n: raise PreventUpdate
        try:
            update_expense_category_strict(cid, name, current_user.id)
            new_sig = {'type': 'expenses_update', 'ts': time.time()}
            return False, new_sig, None, show_msg("Categoría actualizada", "success"), False
        except Exception as e: return True, dash.no_update, dbc.Alert(str(e), color="danger"), dash.no_update, False

    # --- 6. CONFIRMAR ELIMINACIONES ---
    @app.callback(Output('modal-del-exp', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output(STORE_ID, 'data', allow_duplicate=True), Output("confirm-del-exp", "disabled"), Input('confirm-del-exp', 'n_clicks'), State('store-expense-id-to-delete', 'data'), prevent_initial_call=True)
    def conf_del_exp(n, eid):
        if n and eid: 
            delete_expense(eid, current_user.id)
            return False, {'type': 'expenses_update', 'ts': time.time()}, show_msg("Gasto eliminado", "success"), False
        raise PreventUpdate

    @app.callback(Output('modal-del-con', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output(STORE_ID, 'data', allow_duplicate=True), Output("confirm-del-con", "disabled"), Input('confirm-del-con', 'n_clicks'), State('store-concept-id-to-delete', 'data'), prevent_initial_call=True)
    def conf_del_con(n, cid):
        if n and cid: 
            delete_expense_concept(cid, current_user.id)
            return False, {'type': 'expenses_update', 'ts': time.time()}, show_msg("Concepto eliminado", "success"), False
        raise PreventUpdate

    @app.callback(Output('modal-del-exp-cat', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output(STORE_ID, 'data', allow_duplicate=True), Output("confirm-del-cat", "disabled"), Input('confirm-del-cat', 'n_clicks'), State('store-exp-cat-id-to-delete', 'data'), prevent_initial_call=True)
    def conf_del_cat(n, cid):
        if n and cid: 
            delete_expense_category(cid, current_user.id)
            return False, {'type': 'expenses_update', 'ts': time.time()}, show_msg("Categoría eliminada", "success"), False
        raise PreventUpdate

    # --- 7. CIERRE DE MODALES ---
    @app.callback(Output('modal-edit-exp', 'is_open', allow_duplicate=True), Input('cancel-edit-exp', 'n_clicks'), prevent_initial_call=True)
    def c1(n): return False
    @app.callback(Output('modal-edit-con', 'is_open', allow_duplicate=True), Input('cancel-edit-con', 'n_clicks'), prevent_initial_call=True)
    def c2(n): return False
    @app.callback(Output('modal-edit-cat', 'is_open', allow_duplicate=True), Input('cancel-edit-cat', 'n_clicks'), prevent_initial_call=True)
    def c3(n): return False
    @app.callback(Output('modal-del-exp', 'is_open', allow_duplicate=True), Input('cancel-del-exp', 'n_clicks'), prevent_initial_call=True)
    def c4(n): return False
    @app.callback(Output('modal-del-con', 'is_open', allow_duplicate=True), Input('cancel-del-con', 'n_clicks'), prevent_initial_call=True)
    def c5(n): return False
    @app.callback(Output('modal-del-exp-cat', 'is_open', allow_duplicate=True), Input('cancel-del-cat', 'n_clicks'), prevent_initial_call=True)
    def c6(n): return False

    # --- 8. ELIMINACIÓN MASIVA ---
    @app.callback(
        Output('output-bulk-del-exp', 'children'),
        Output('store-data-signal', 'data', allow_duplicate=True),
        Output('table-expenses-history', 'selected_rows'),
        Output('table-expenses-history', 'selected_row_ids'),
        Output(STORE_ID, 'data', allow_duplicate=True),
        Output("btn-bulk-del-exp", "disabled"), # Loading
        
        Input('btn-bulk-del-exp', 'n_clicks'),
        State('table-expenses-history', 'selected_row_ids'),
        prevent_initial_call=True
    )
    def bulk_del(n, ids):
        if not n: raise PreventUpdate
        if not ids: return dash.no_update, dash.no_update, dash.no_update, dash.no_update, show_msg("Selecciona gastos primero.", "warning"), False
        
        success, msg = delete_expenses_bulk(ids, current_user.id)
        if success:
            new_sig = {'type': 'expenses_update', 'ts': time.time()}
            return None, new_sig, [], [], show_msg(msg, "success"), False
        
        return dbc.Alert(msg, color="danger"), dash.no_update, dash.no_update, dash.no_update, dash.no_update, False
    
    @app.callback(
        [Output("download-expenses-template", "data"),
         Output("btn-download-expenses-template", "disabled")],
        Input("btn-download-expenses-template", "n_clicks"),
        prevent_initial_call=True
    )
    def download_expenses_tpl(n):
        if not n: raise PreventUpdate
        from resumen_excel import generate_expenses_template
        folder = generate_expenses_template()
        return dcc.send_bytes(folder.getvalue(), "Plantilla_Importar_Gastos.xlsx"), False