# admin.py
from dash import dcc, html, callback_context, no_update, dash_table
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output, State, ALL, MATCH
from dash.exceptions import PreventUpdate
import pandas as pd
from flask_login import current_user
import dash
from datetime import date, timedelta, datetime
import json
import plotly.express as px

from app import app
from database import (
    get_all_users, create_user, set_user_block_status,
    reset_user_password, delete_user, extend_subscription,
    get_user_activity_summary, get_daily_active_users,
    toggle_user_test_status, purge_specific_user_data 
)
from auth import set_password

# NOTA: Se eliminó el CSS inline para evitar errores de compatibilidad con html.Style.
# Si deseas el scrollbar personalizado, agrega el CSS en un archivo en la carpeta 'assets/'.

def get_layout():
    if not current_user.is_admin:
        return dbc.Alert("No tienes permisos para ver esta página.", color="danger")

    today = date.today()
    one_month_later = today + timedelta(days=30)

    return html.Div(className="p-2 p-md-4", children=[
        
        # Stores
        dcc.Store(id='admin-user-id-store'), 
        dcc.Store(id='admin-username-store'),
        dcc.Store(id='store-initial-test-status'),
        dcc.Store(id='store-purge-target-type'), 

        # --- MODAL 1: DETALLE DE USUARIO ---
        dbc.Modal([
            dbc.ModalHeader(dbc.ModalTitle("Detalle de Usuario")),
            dbc.ModalBody([
                html.Div(id="admin-user-detail-body"),
                html.Hr(),
                
                # ZONA DE PELIGRO
                dbc.Accordion([
                    dbc.AccordionItem([
                        html.P("Utiliza esto si el usuario subió un Excel erróneo y necesita limpiar una sección específica.", className="small text-muted"),
                        dbc.Row([
                            dbc.Col(
                                dcc.Dropdown(
                                    id="admin-purge-dropdown",
                                    placeholder="Selecciona qué borrar...",
                                    options=[
                                        {'label': '🗑️ Solo Ventas', 'value': 'ventas'},
                                        {'label': '🗑️ Solo Gastos', 'value': 'gastos'},
                                        {'label': '🗑️ Solo Pedidos', 'value': 'pedidos'},
                                        {'label': '⚠️ Productos (y ventas asociadas)', 'value': 'productos'},
                                        {'label': '⚠️ Insumos (y compras asociadas)', 'value': 'insumos'},
                                    ],
                                    clearable=False
                                ), width=8
                            ),
                            dbc.Col(
                                # ID PATTERN MATCHING
                                dbc.Button("Limpiar Datos", id={'type': 'admin-action-btn', 'action': 'purge'}, color="dark", outline=True, className="w-100"),
                                width=4
                            )
                        ], className="align-items-center")
                    ], title="Zona de Peligro: Limpieza de Datos", item_id="danger-zone")
                ], start_collapsed=True, flush=True, className="mt-3")
            ], className="modern-scroll"), # La clase se mantiene pero no tendrá efecto sin el CSS en assets
            
            dbc.ModalFooter([
                dbc.Row([
                    # ID PATTERN MATCHING
                    dbc.Col(dbc.Switch(id={'type': 'admin-action-switch', 'action': 'test-switch'}, label="Es Usuario de Prueba", value=False), width="auto", className="d-flex align-items-center me-3"),
                ], className="me-auto"),
                
                # IDS PATTERN MATCHING PARA BOTONES DE ACCIÓN
                dbc.Button("Bloquear", id={'type': 'admin-action-btn', 'action': 'block'}, color="warning", outline=True, size="sm", className="me-1"),
                dbc.Button("Reset Pass", id={'type': 'admin-action-btn', 'action': 'reset'}, color="info", outline=True, size="sm", className="me-1"),
                dbc.Button("Extender", id={'type': 'admin-action-btn', 'action': 'extend'}, color="success", outline=True, size="sm", className="me-1"),
                dbc.Button("Eliminar Usuario", id={'type': 'admin-action-btn', 'action': 'delete'}, color="danger", size="sm"),
            ])
        ], 
        id="admin-detail-modal", 
        is_open=False, 
        centered=True, 
        size="lg",
        style={"overflowY": "auto", "maxHeight": "85vh"} 
        ),

        # --- MODAL DE PURGA ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Limpieza Masiva", className="bg-warning text-dark"),
            dbc.ModalBody([
                html.H5(id='admin-purge-title', className="text-dark fw-bold"),
                html.P("Esta acción borrará TODOS los registros de esa categoría para este usuario. No se puede deshacer.", className="small text-muted"),
                
                dbc.Label(id="admin-purge-instruction-label", className="mt-3 fw-bold"),
                dbc.Input(id="admin-purge-confirm-input", type="text", className="mb-2", placeholder="Escribe la frase exacta...")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="admin-cancel-purge", color="secondary"),
                dbc.Button("BORRAR DATOS", id="admin-confirm-purge", color="dark"),
            ]),
        ], id="admin-purge-modal", is_open=False),

        # --- OTROS MODALES ---
        dbc.Modal([
            dbc.ModalHeader("Confirmar Reseteo"),
            dbc.ModalBody([
                html.P(id='admin-reset-modal-text'),
                dbc.Label("Nueva Contraseña:", className="mt-2"),
                dbc.Input(id="admin-new-temp-password", type="text")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="admin-cancel-reset-button", color="secondary"),
                dbc.Button("Resetear", id="admin-confirm-reset-button", color="warning"),
            ]),
        ], id="admin-reset-modal", is_open=False),

        dbc.Modal([
            dbc.ModalHeader("Confirmar Eliminación Usuario"),
            dbc.ModalBody([
                html.P(id='admin-delete-modal-text', className="text-danger fw-bold"), 
                html.Div(id='admin-delete-modal-alert', className="mt-2"), 
                dbc.Label(id="admin-delete-instruction-label", className="mt-3 small fw-bold text-muted"),
                dbc.Input(id="admin-delete-confirm-input", type="text", className="mb-2")
            ]),
            dbc.ModalFooter([
                dbc.Button("Cancelar", id="admin-cancel-delete-button", color="secondary"),
                dbc.Button("ELIMINAR USUARIO", id="admin-confirm-delete-button", color="danger"),
            ]),
        ], id="admin-delete-modal", is_open=False),

        dbc.Modal([
            dbc.ModalHeader("Extender Suscripción"),
            dbc.ModalBody([
                html.P(id='admin-extend-modal-text'),
                dcc.DatePickerSingle(id='admin-extend-date-picker', min_date_allowed=today, initial_visible_month=today, date=one_month_later, display_format='YYYY-MM-DD', className="w-100"),
                dbc.Switch(id="admin-extend-no-expiry-switch", label="Sin vencimiento", value=False, className="my-2"),
            ]),
             dbc.ModalFooter([
                dbc.Button("Cancelar", id="admin-cancel-extend-button", color="secondary"),
                dbc.Button("Guardar", id="admin-confirm-extend-button", color="success"),
            ]),
        ], id="admin-extend-modal", is_open=False),

        # --- PESTAÑAS ---
        dbc.Tabs(id="admin-tabs", active_tab="tab-users", children=[
            
            # TAB 1: GESTIÓN
            dbc.Tab(label="Gestión de Usuarios", tab_id="tab-users", children=[
                html.Div(className="pt-4", children=[
                    dbc.Row([
                        # Crear
                        dbc.Col([
                            dbc.Card(className="shadow-sm border-0 h-100", children=[ 
                                dbc.CardHeader(html.H5("Crear Nuevo Usuario", className="m-0")),
                                dbc.CardBody([
                                    html.Div(id="admin-create-alert"),
                                    dbc.Label("Usuario:", className="fw-bold small"),
                                    dbc.Input(id="admin-new-username", type="text", className="mb-2", size="sm"),
                                    dbc.Label("Contraseña:", className="fw-bold small"),
                                    dbc.Input(id="admin-new-password", type="text", className="mb-2", size="sm"),
                                    dbc.Label("Vencimiento:", className="fw-bold small"),
                                    dcc.DatePickerSingle(id='admin-subscription-date-picker', min_date_allowed=today, initial_visible_month=today, date=one_month_later, display_format='YYYY-MM-DD', className="w-100 mb-2"),
                                    dbc.Switch(id="admin-no-expiry-switch", label="Sin vencimiento", value=False, className="small text-muted mb-1"),
                                    dbc.Switch(id="admin-is-test-switch", label="Es de Prueba?", value=False, className="small text-muted mb-1 text-info"), 
                                    dbc.Switch(id="admin-is-admin-switch", label="Es Admin?", value=False, className="small text-muted mb-3"),
                                    dbc.Button("Crear", id="admin-create-user-button", color="primary", className="w-100", size="sm")
                                ])
                            ])
                        ], xs=12, md=3, className="mb-4 mb-md-0"),
                        
                        # Grid
                        dbc.Col([
                            dbc.Card(className="shadow-sm border-0 h-100 bg-light", children=[
                                dbc.CardHeader([
                                    dbc.Row([
                                        dbc.Col(html.H5("Usuarios Registrados", className="m-0"), width=True),
                                        dbc.Col(dbc.Input(id="admin-search-input", placeholder="Buscar usuario...", size="sm", type="search"), width=4, className="pe-1"),
                                        dbc.Col(dcc.Dropdown(id="admin-status-filter", placeholder="Estado...", options=[{'label': 'Todos', 'value': 'all'}, {'label': '🟢 Activos', 'value': 'Activo'}, {'label': '🟡 Dormidos', 'value': 'Dormido'}, {'label': '⚫ Inactivos', 'value': 'Inactivo'}, {'label': '⚪ No Activos', 'value': 'No Activo'}, {'label': '🔴 Bloqueados', 'value': 'Bloqueado'}, {'label': '⚠️ Por Vencer', 'value': 'vence_pronto'}, {'label': '🚫 Vencidos', 'value': 'Vencido'}, {'label': '🧪 Prueba', 'value': 'prueba'}], clearable=True, style={"fontSize": "0.85rem"}), width=3)
                                    ], align="center")
                                ]),
                                dbc.CardBody([
                                    html.Div(id="admin-action-alert"),
                                    html.Div(id="admin-users-grid-container")
                                ], style={"overflowY": "auto", "maxHeight": "80vh"})
                            ])
                        ], xs=12, md=9)
                    ])
                ])
            ]),

            # TAB 2: ACTIVIDAD
            dbc.Tab(label="Inteligencia de Negocio", tab_id="tab-activity", children=[
                html.Div(className="pt-4", children=[
                    dbc.Alert("ℹ️ Los usuarios marcados como 'De Prueba' están excluidos de estas estadísticas.", color="info", className="small py-2"),
                    dbc.Card(className="shadow-sm border-0 p-3 mb-4", children=[html.H5("Usuarios Activos Diarios (DAU)", className="text-muted mb-3"), dcc.Graph(id="admin-chart-timeline", style={'height': '300px'})]),
                    dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id="admin-chart-top-users"), className="shadow-sm border-0 p-2 mb-4"), xs=12, lg=6),
                        dbc.Col(dbc.Card(dcc.Graph(id="admin-chart-money-users"), className="shadow-sm border-0 p-2 mb-4"), xs=12, lg=6),
                    ]),
                    dbc.Card([dbc.CardHeader("Métricas Acumuladas (Usuarios Reales)", className="fw-bold"), dbc.CardBody(dash_table.DataTable(id='admin-activity-table', columns=[{'name': 'Usuario', 'id': 'username'}, {'name': 'Ventas', 'id': 'total_ventas'}, {'name': 'Dinero', 'id': 'dinero_fmt'}, {'name': 'Última Actividad', 'id': 'ultima_venta'}], style_table={'overflowX': 'auto'}, style_cell={'textAlign': 'left', 'padding': '10px'}, style_header={'backgroundColor': '#f8f9fa', 'fontWeight': 'bold'}, page_size=15, sort_action='native'))], className="shadow-sm border-0")
                ])
            ])
        ])
    ])

def get_full_user_status_badge(user_row):
    is_blocked = user_row['is_blocked']
    sub_end = user_row['subscription_end_date']
    last_act = user_row['last_activity_date']
    today = date.today()
    if is_blocked: return "Bloqueado", "danger"
    if pd.notna(sub_end):
        days_left = (sub_end.date() - today).days
        if days_left < 0: return "Vencido", "secondary"
        elif days_left <= 7: return f"Vence en {days_left} días", "warning"
    if pd.isna(last_act): return "No Activo", "secondary"
    if isinstance(last_act, datetime): last_act = last_act.date()
    days_inactive = (today - last_act).days
    if days_inactive <= 15: return "Activo", "success"
    elif days_inactive <= 90: return "Dormido", "info"
    return "Inactivo", "dark"

def register_callbacks(app):

    # 1. RENDERIZAR GRID
    @app.callback(
        Output('admin-users-grid-container', 'children'), Output('admin-activity-table', 'data'),
        Output('admin-chart-top-users', 'figure'), Output('admin-chart-money-users', 'figure'), Output('admin-chart-timeline', 'figure'),
        [Input('store-data-signal', 'data'), Input('admin-tabs', 'active_tab'),
         Input('admin-search-input', 'value'), Input('admin-status-filter', 'value')]
    )
    def refresh_admin_all(signal, tab, search_term, status_filter):
        if not current_user.is_authenticated or not current_user.is_admin: return [], [], {}, {}, {}
        
        users_df = get_all_users()
        cards = []
        for i, row in users_df.iterrows():
            uid = row['id']; uname = row['username']
            is_test = row.get('is_test_user', False)
            st_txt, st_col = get_full_user_status_badge(row)
            
            show_card = True
            if search_term and search_term.lower() not in uname.lower(): show_card = False
            if show_card and status_filter and status_filter != 'all':
                if status_filter == 'prueba':
                    if not is_test: show_card = False
                elif status_filter == 'vence_pronto':
                    if "Vence en" not in st_txt: show_card = False
                elif st_txt != status_filter: show_card = False

            if show_card:
                badges = [dbc.Badge(st_txt, color=st_col, className="me-1")]
                if is_test: badges.append(dbc.Badge("PRUEBA", color="light", text_color="dark", className="me-1 border"))
                card = dbc.Col(html.Div([dbc.Card([dbc.CardBody([html.H5(uname, className="card-title text-truncate"), html.Div(badges, className="mb-2")])], class_name="h-100 shadow-sm hover-shadow border")], id={'type': 'admin-user-card', 'index': uid}, n_clicks=0, style={"cursor": "pointer", "height": "100%"}), xs=12, sm=6, lg=4, xl=3, className="mb-3")
                cards.append(card)
        
        if not cards: cards = html.P("No se encontraron usuarios.", className="text-muted text-center mt-4")
        else: cards = dbc.Row(cards)

        act_data = []; fig_vol = {}; fig_money = {}; fig_time = {}
        if tab == "tab-activity" or signal:
            df_act = get_user_activity_summary()
            if not df_act.empty:
                df_act['dinero_fmt'] = df_act['dinero_procesado'].apply(lambda x: f"${x:,.2f}")
                df_act['ultima_venta'] = pd.to_datetime(df_act['ultima_venta']).dt.strftime('%Y-%m-%d').fillna('-')
                act_data = df_act.to_dict('records')
                fig_vol = px.bar(df_act.head(10), x='total_ventas', y='username', orientation='h', title="Top Ventas").update_layout(yaxis={'categoryorder':'total ascending'}, plot_bgcolor='rgba(0,0,0,0)', margin=dict(l=0,r=0,t=30,b=0))
                fig_money = px.bar(df_act.sort_values('dinero_procesado', ascending=False).head(10), x='dinero_procesado', y='username', orientation='h', title="Top Dinero").update_layout(yaxis={'categoryorder':'total ascending'}, plot_bgcolor='rgba(0,0,0,0)', margin=dict(l=0,r=0,t=30,b=0))
                fig_money.update_traces(marker_color='#198754', texttemplate='$%{x:,.0f}')
            df_time = get_daily_active_users()
            if not df_time.empty:
                fig_time = px.area(df_time, x='fecha', y='usuarios_activos', markers=True).update_layout(plot_bgcolor='rgba(0,0,0,0)')
                fig_time.update_traces(line_color='#6f42c1', fillcolor='rgba(111, 66, 193, 0.2)')
        return cards, act_data, fig_vol, fig_money, fig_time

    # 2. ABRIR MODAL DETALLE
    @app.callback(
        Output('admin-detail-modal', 'is_open'), Output('admin-user-detail-body', 'children'),
        Output('admin-user-id-store', 'data'), Output('admin-username-store', 'data'),
        Output({'type': 'admin-action-switch', 'action': 'test-switch'}, 'value'), 
        Output('store-initial-test-status', 'data'),
        Input({'type': 'admin-user-card', 'index': ALL}, 'n_clicks'), prevent_initial_call=True
    )
    def open_user_detail(n_clicks):
        ctx = dash.callback_context
        if not ctx.triggered or not ctx.triggered[0]['value']: raise PreventUpdate
        try: user_id = json.loads(ctx.triggered[0]['prop_id'].split('.n_clicks')[0])['index']
        except: raise PreventUpdate
        
        users_df = get_all_users()
        u_row = users_df[users_df['id'] == user_id]
        if u_row.empty: raise PreventUpdate
        u = u_row.iloc[0]
        st_txt, st_col = get_full_user_status_badge(u)
        last = str(u['last_activity_date']).split(' ')[0] if pd.notna(u['last_activity_date']) else "Nunca"
        sub = str(u['subscription_end_date']).split(' ')[0] if pd.notna(u['subscription_end_date']) else "Permanente"
        
        body = html.Div([
            html.H4(u['username'], className="text-primary text-center mb-2"),
            html.Div(dbc.Badge(st_txt, color=st_col, className="mb-4 p-2 w-100"), className="text-center"),
            dbc.Row([dbc.Col([html.B("ID:"), html.P(str(user_id))], width=6), dbc.Col([html.B("Admin:"), html.P("Sí" if u['is_admin'] else "No")], width=6)]),
            dbc.Row([dbc.Col([html.B("Última Act:"), html.P(last)], width=6), dbc.Col([html.B("Vencimiento:"), html.P(sub)], width=6)])
        ])
        is_test = bool(u.get('is_test_user', False))
        return True, body, user_id, u['username'], is_test, is_test

    # 3. MANEJO UNIFICADO DE BOTONES Y SWITCH
    @app.callback(
        Output('admin-reset-modal', 'is_open'), Output('admin-extend-modal', 'is_open'), Output('admin-delete-modal', 'is_open'), Output('admin-purge-modal', 'is_open'),
        Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-detail-modal', 'is_open', allow_duplicate=True),
        Output('admin-reset-modal-text', 'children'), Output('admin-extend-modal-text', 'children'), Output('admin-delete-modal-text', 'children'), Output('admin-delete-instruction-label', 'children'),
        Output('admin-purge-title', 'children'), Output('admin-purge-instruction-label', 'children'), Output('store-purge-target-type', 'data'),
        Output('admin-action-alert', 'children', allow_duplicate=True),
        Output('admin-purge-confirm-input', 'value', allow_duplicate=True),
        
        Input({'type': 'admin-action-btn', 'action': ALL}, 'n_clicks'),
        Input({'type': 'admin-action-switch', 'action': ALL}, 'value'),
        
        State('admin-user-id-store', 'data'), State('admin-username-store', 'data'), State('store-data-signal', 'data'), State('store-initial-test-status', 'data'), State('admin-purge-dropdown', 'value'),
        prevent_initial_call=True
    )
    def handle_buttons(n_clicks_list, switch_vals, uid, uname, sig, init_test, purge_type):
        ctx = dash.callback_context
        if not ctx.triggered: raise PreventUpdate
        
        trigger_id_dict = ctx.triggered_id
        if not trigger_id_dict: raise PreventUpdate
        action = trigger_id_dict.get('action') 
        
        nou = no_update
        if not uid: raise PreventUpdate

        if action == 'test-switch':
            is_test = ctx.triggered[0]['value']
            if is_test == init_test: raise PreventUpdate 
            toggle_user_test_status(uid, is_test)
            msg = "Marcado como PRUEBA." if is_test else "Marcado como REAL."
            return False, False, False, False, (sig or 0)+1, True, nou, nou, nou, nou, nou, nou, nou, dbc.Alert(msg, color="info", dismissable=True, duration=3000), nou

        n_val = ctx.triggered[0]['value']
        if not n_val: raise PreventUpdate

        if action == 'purge':
            if not purge_type: return False, False, False, False, nou, True, nou, nou, nou, nou, nou, nou, nou, dbc.Alert("Selecciona qué borrar.", color="warning", duration=3000), nou
            return False, False, False, True, nou, True, nou, nou, nou, nou, f"Eliminar {purge_type} de: {uname}", f"Escribe: eliminar {purge_type} a {uname}", purge_type, nou, ""

        if action == 'block':
            users = get_all_users(); row = users[users['id'] == uid].iloc[0]
            set_user_block_status(uid, not row['is_blocked'])
            status = "bloqueado" if not row['is_blocked'] else "desbloqueado"
            return False, False, False, False, (sig or 0)+1, False, nou, nou, nou, nou, nou, nou, nou, dbc.Alert(f"Usuario {status}.", color="warning", dismissable=True, duration=5000), nou

        if action == 'reset': 
            # 1-4: Modales, 5: Signal, 6: Detail, 7: ResetText, 8-15: Resto en nou
            return True, False, False, False, nou, False, f"Resetear pass: {uname}", nou, nou, nou, nou, nou, nou, nou, nou

        if action == 'extend': 
            # 1-4: Modales, 5: Signal, 6: Detail, 7: ResetText, 8: ExtendText, 9-15: Resto en nou
            return False, True, False, False, nou, False, nou, f"Usuario: {uname}", nou, nou, nou, nou, nou, nou, nou
        if action == 'delete': return False, False, True, False, nou, False, nou, nou, f"Eliminar a: {uname}", f"Escribe: eliminar {uname}", nou, nou, nou, nou, nou
        
        return nou, nou, nou, nou, nou, nou, nou, nou, nou, nou, nou, nou, nou, nou, nou

    # 4. CREAR USUARIO
    @app.callback(
        Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-create-alert', 'children', allow_duplicate=True), Output('admin-new-username', 'value'), Output('admin-new-password', 'value'),
        Input('admin-create-user-button', 'n_clicks'),
        [State('admin-new-username', 'value'), State('admin-new-password', 'value'), State('admin-is-admin-switch', 'value'), State('admin-subscription-date-picker', 'date'), State('admin-no-expiry-switch', 'value'), State('admin-is-test-switch', 'value'), State('store-data-signal', 'data')],
        prevent_initial_call=True
    )
    def create_u(n, u, p, adm, date_val, no_exp, is_test, sig):
        if not n: raise PreventUpdate
        if not u or not p: return no_update, dbc.Alert("Datos incompletos", color="warning", duration=5000), u, p
        ok, msg = create_user(u, set_password(p), adm, None if no_exp else date_val, is_test_user=is_test)
        return (sig or 0)+1 if ok else no_update, dbc.Alert(msg, color="success" if ok else "danger", dismissable=True, duration=5000), "" if ok else u, "" if ok else p

    # 5. CONFIRMACIONES
    @app.callback(Output('admin-reset-modal', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-action-alert', 'children', allow_duplicate=True), Input('admin-confirm-reset-button', 'n_clicks'), [State('admin-user-id-store', 'data'), State('admin-new-temp-password', 'value'), State('store-data-signal', 'data')], prevent_initial_call=True)
    def conf_reset(n, uid, pwd, sig):
        if n and uid and pwd:
            reset_user_password(uid, set_password(pwd))
            return False, (sig or 0)+1, dbc.Alert("Password reseteado.", color="success", dismissable=True, duration=5000)
        raise PreventUpdate

    @app.callback(Output('admin-delete-modal', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-delete-modal-alert', 'children'), Output('admin-action-alert', 'children', allow_duplicate=True), Input('admin-confirm-delete-button', 'n_clicks'), [State('admin-user-id-store', 'data'), State('admin-username-store', 'data'), State('admin-delete-confirm-input', 'value'), State('store-data-signal', 'data')], prevent_initial_call=True)
    def conf_del(n, uid, uname, txt, sig):
        if n:
            if txt != f"eliminar {uname}": return True, no_update, dbc.Alert("Texto incorrecto", color="danger", duration=5000), no_update
            delete_user(uid)
            return False, (sig or 0)+1, None, dbc.Alert(f"Usuario {uname} eliminado.", color="success", dismissable=True, duration=5000)
        raise PreventUpdate

    @app.callback(Output('admin-extend-modal', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-action-alert', 'children', allow_duplicate=True), Input('admin-confirm-extend-button', 'n_clicks'), [State('admin-user-id-store', 'data'), State('admin-extend-date-picker', 'date'), State('admin-extend-no-expiry-switch', 'value'), State('store-data-signal', 'data')], prevent_initial_call=True)
    def conf_ext(n, uid, d, no_exp, sig):
        if n:
            extend_subscription(uid, None if no_exp else d)
            return False, (sig or 0)+1, dbc.Alert("Suscripción actualizada.", color="success", dismissable=True, duration=5000)
        raise PreventUpdate

    @app.callback(Output('admin-purge-modal', 'is_open', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Output('admin-action-alert', 'children', allow_duplicate=True), Output('admin-purge-confirm-input', 'value', allow_duplicate=True), Input('admin-confirm-purge', 'n_clicks'), [State('admin-user-id-store', 'data'), State('admin-username-store', 'data'), State('store-purge-target-type', 'data'), State('admin-purge-confirm-input', 'value'), State('store-data-signal', 'data')], prevent_initial_call=True)
    def conf_purge(n, uid, uname, ptype, txt, sig):
        if not n: raise PreventUpdate
        expected = f"eliminar {ptype} a {uname}"
        if txt != expected: return True, no_update, dbc.Alert(f"Texto incorrecto. Escribe: {expected}", color="danger", duration=5000), no_update
        ok, msg = purge_specific_user_data(uid, ptype)
        return False, (sig or 0)+1, dbc.Alert(msg, color="success" if ok else "danger", dismissable=True, duration=5000), ""

    # Helpers
    @app.callback(Output('admin-reset-modal', 'is_open', allow_duplicate=True), Output('admin-delete-modal', 'is_open', allow_duplicate=True), Output('admin-extend-modal', 'is_open', allow_duplicate=True), Output('admin-purge-modal', 'is_open', allow_duplicate=True), [Input('admin-cancel-reset-button', 'n_clicks'), Input('admin-cancel-delete-button', 'n_clicks'), Input('admin-cancel-extend-button', 'n_clicks'), Input('admin-cancel-purge', 'n_clicks')], prevent_initial_call=True)
    def close_all(n1, n2, n3, n4): return False, False, False, False
    @app.callback(Output('admin-subscription-date-picker', 'disabled'), Input('admin-no-expiry-switch', 'value'))
    def tog1(v): return v
    @app.callback(Output('admin-extend-date-picker', 'disabled'), Input('admin-extend-no-expiry-switch', 'value'))
    def tog2(v): return v