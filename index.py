# index.py
import dash_bootstrap_components as dbc
from dash import html, dcc, ctx
from dash.dependencies import Input, Output, State
from dash.exceptions import PreventUpdate
from flask_login import logout_user, current_user
import dash
from datetime import date, timedelta
from dotenv import load_dotenv
# Importar la landing page
from landing import get_landing_layout

# Importar la app, server y layouts/callbacks
from app import app, server
from auth import User, login_manager
from database import record_first_login, change_username, change_user_password, update_user_display_name
from resumen_excel import generate_excel_summary, get_summary_layout, register_callbacks as register_summary_callbacks

# Importar layouts de módulos
from dashboard import get_layout as get_dashboard_layout, register_callbacks as register_dashboard_callbacks
from finances import get_layout as get_finanzas_layout, register_callbacks as register_finanzas_callbacks
from sales import get_layout as get_sales_layout, register_callbacks as register_sales_callbacks
from expenses import get_layout as get_expenses_layout, register_callbacks as register_expenses_callbacks
from products import get_layout as get_products_layout, register_callbacks as register_products_callbacks
from login import get_login_layout, get_change_password_layout, register_login_callbacks
from admin import get_layout as get_admin_layout, register_callbacks as register_admin_callbacks
from materia_prima import get_layout as get_material_layout, register_callbacks as register_material_callbacks 
from pedidos import get_layout as get_orders_layout, register_callbacks as register_orders_callbacks
from directorio import get_layout as get_dir_layout, register_callbacks as register_dir_callbacks

from ui_helper import get_notification_layout, register_notification_callbacks

app.config.suppress_callback_exceptions = True

load_dotenv(override=True)

# --- Configuración de Flask-Login ---
login_manager.init_app(server)
login_manager.login_view = '/login'

@login_manager.user_loader
def load_user(user_id):
    return User.get(user_id)


def get_main_app_layout():
    """Genera el layout principal con Sidebar y Navbar."""
    
    display_name = current_user.display_name if current_user.is_authenticated else "Usuario"
    real_username = current_user.username if current_user.is_authenticated else ""
    
    common_link_style = {
        "cursor": "pointer", 
        "color": "rgba(255,255,255,0.8)", 
        "marginBottom": "2px", 
        "fontSize": "0.95rem",
        "paddingTop": "6px",
        "paddingBottom": "6px"
    }
    
    admin_link_style = common_link_style.copy()
    if not (current_user.is_authenticated and current_user.is_admin):
        admin_link_style = {"display": "none"} 
    
    # --- SIDEBAR (OFFCANVAS) ---
    sidebar_content = dbc.Offcanvas(
        children=[
            # 1. HEADER SIDEBAR CON LOGO
            html.Div(
                [
                    html.Img(src="/assets/logo_blanco.png", height="50px", className="me-2"),
                    # html.H4("Empren-D", className="d-inline-block align-middle fw-bold m-0 text-white")
                ],
                className="text-center mb-4 mt-2"
            ),
            
            # 2. MENU PRINCIPAL
            html.Div([
                dbc.Nav(
                    [
                        dbc.NavLink([html.I(className="fas fa-home me-3"), "Dashboard"], href="/dashboard", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-wallet me-3"), "Finanzas"], href="/finanzas", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-cash-register me-3"), "Ventas"], href="/ventas", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-money-bill-wave me-3"), "Gastos"], href="/gastos", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-boxes me-3"), "Productos"], href="/productos", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-cubes me-3"), "Insumos"], href="/insumos", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-clipboard-list me-3"), "Pedidos"], href="/pedidos", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-address-book me-3"), "Directorio"], href="/directorio", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-file-excel me-3"), "Reportes"], href="/reportes", active="exact", style=common_link_style, className="sidebar-link"),
                        dbc.NavLink([html.I(className="fas fa-user-shield me-3"), "Admin"], href="/admin", active="exact", style=admin_link_style, className="sidebar-link"),
                    ],
                    vertical=True, pills=True, className="lead"
                )
            ], className="flex-grow-1"),

            # 3. FOOTER SIDEBAR
            html.Div([
                html.Hr(className="text-secondary my-2"),
                dbc.Nav([
                    dbc.NavLink([html.I(className="fas fa-cog me-3"), "Ajustes"], id="sidebar-btn-settings", n_clicks=0, style=common_link_style, className="sidebar-link"),
                    dbc.NavLink([html.I(className="fas fa-sign-out-alt me-3"), "Cerrar Sesión"], href="/logout", style={**common_link_style, "color": "#ef4444"}, className="sidebar-link"),
                ], vertical=True, pills=True, className="lead"),
                html.Small("v3.0 Oficial", className="text-muted d-block text-center mt-2", style={"fontSize": "0.7rem"})
            ], className="mt-auto")
        ],
        id="sidebar-menu", is_open=False, placement="start",
        style={
            "width": "260px",
            "background": "linear-gradient(180deg, #1e293b 0%, #0f172a 100%)",
            "color": "white",
            "borderRight": "1px solid #334155",
            "display": "flex",
            "flexDirection": "column"
        }
    )

    profile_modal = dbc.Modal([
        dbc.ModalHeader("Ajustes de Cuenta"),
        dbc.ModalBody([
            html.Div(id="profile-alert"),
            dbc.Label("Usuario (Login):", className="fw-bold small text-muted mb-0"),
            dbc.Input(value=real_username, disabled=True, className="mb-2 bg-light", size="sm"),
            dbc.Label("Nombre a Mostrar:", className="fw-bold small mb-0"),
            dbc.Input(id="profile-display-name", value=display_name, className="mb-3", size="sm"),
            html.Hr(className="my-2"),
            dbc.Label("Cambiar Contraseña:", className="fw-bold small mb-1"),
            dbc.Input(id="profile-old-pass", type="password", placeholder="Contraseña Actual", className="mb-2", size="sm"),
            dbc.Input(id="profile-new-pass", type="password", placeholder="Nueva Contraseña", className="mb-2", size="sm"),
            dbc.Input(id="profile-confirm-pass", type="password", placeholder="Confirmar Nueva Contraseña", className="mb-2", size="sm"),
            html.Hr(className="my-2"),
            dbc.Label("Suscripción:", className="fw-bold small mb-0"),
            html.P(id="profile-sub-info", className="text-muted small")
        ], style={"maxHeight": "55vh", "overflowY": "auto", "overflowX": "hidden", "paddingRight": "10px"}),
        dbc.ModalFooter([
            dbc.Button("Cerrar", id="close-profile-modal", color="secondary", size="sm"),
            dbc.Button("Guardar Cambios", id="save-profile-button", color="primary", size="sm")
        ])
    ], id="profile-modal", is_open=False)

    return html.Div([ 
        dcc.Store(id='store-data-signal'),
        dcc.Download(id="download-sales-excel"),
        dcc.Download(id="download-expenses-excel"),
        dcc.Download(id="download-summary-excel"), 
        dcc.Download(id="download-orders-excel"),
        get_notification_layout(),
        profile_modal, 
        sidebar_content,

        # --- NAVBAR SUPERIOR CON LOGO ---
        dbc.Navbar(
            dbc.Container([
                dbc.Row([
                    dbc.Col(
                        dbc.Button(html.I(className="fas fa-bars"), id="btn-open-sidebar", color="transparent", className="text-white border-0 me-3", style={"fontSize": "1.4rem"}), width="auto"
                    ),
                    dbc.Col(
                        dbc.NavbarBrand([
                            html.Img(src="/assets/logo_blanco.png", height="35px", className="me-2"),
                            "Empren-D"
                        ], className="fw-bold me-4 d-flex align-items-center", style={"fontSize": "1.5rem"}), 
                        width="auto", className="d-none d-md-block"
                    ),
                ], align="center", className="g-0"),
                
                dbc.Nav([
                    html.Span(f"Hola, {display_name}", className="text-white me-3 align-self-center fw-bold"),
                ], className="ms-auto", navbar=True),
            ], fluid=True),
            dark=True,
            className="mb-3 shadow-sm sticky-top",
            style={"background": "linear-gradient(135deg, #32a852 0%, #2c3e50 100%)", "minHeight": "60px"}
        ),

        dbc.Container([
            html.Div(html.H2(id="page-header-title", children="Dashboard General", className="fw-bold text-secondary"), className="mb-4 px-2 px-md-0"),
            html.Div(id='subscription-alert', className="mb-3"),
            html.Div(id="tab-content", className="p-0 fade-in-animation") 
        ], fluid=True, className="px-0 px-md-4")
        
    ], style={"backgroundColor": "#f4f6f8", "minHeight": "100vh"})

app.layout = html.Div([
    dcc.Location(id='url', refresh="callback-nav"), 
    html.Div(id='page-content')
])

# --- CALLBACKS ---
@app.callback(Output('page-content', 'children'), Input('url', 'pathname'))
def display_page(pathname):
    # 1. Lógica para usuarios NO autenticados
    if not current_user.is_authenticated:
        if pathname == '/login':
            return get_login_layout()
        # Cualquier otra ruta (incluyendo '/') muestra la Landing
        return get_landing_layout()

    # 2. Lógica para Logout
    if pathname == '/logout':
        logout_user()
        return get_landing_layout()

    # 3. Lógica para cambio de contraseña obligatorio
    if current_user.must_change_password:
        return get_change_password_layout() if pathname == '/change-password' else dcc.Location(pathname="/change-password", id="redirect-force-change")

    # 4. Si el usuario está logueado e intenta ir a login o landing, lo mandamos al home de la app
    if pathname == '/login' or pathname == '/change-password':
        return dcc.Location(pathname="/", id="redirect-to-home")

    # 5. Para cualquier otra ruta estando logueado, mostrar el layout con Sidebar/Navbar
    return get_main_app_layout()

@app.callback(
    Output("sidebar-menu", "is_open"),
    [Input("btn-open-sidebar", "n_clicks"), Input("sidebar-btn-settings", "n_clicks"), Input("url", "pathname")], 
    State("sidebar-menu", "is_open"),
    prevent_initial_call=True
)
def toggle_sidebar(n_open, n_settings, pathname, is_open):
    ctx_id = dash.callback_context.triggered[0]['prop_id'].split('.')[0]
    if ctx_id == "btn-open-sidebar": return not is_open
    return False

@app.callback(Output('tab-content', 'children'), Output('page-header-title', 'children'), Input('url', 'pathname'))
def render_content_by_url(pathname):
    if not current_user.is_authenticated: 
        return html.P(""), "" # No renderiza nada si no hay sesión
    
    if current_user.is_admin:
        if pathname == '/logout': return html.Div(), "" 
        return get_admin_layout(), "Administración de Usuarios"

    # Si la ruta es la raíz o dashboard, mostrar el dashboard
    if pathname == "/" or pathname == "/dashboard": 
        return get_dashboard_layout(), "Dashboard General"
    elif pathname == "/finanzas": return get_finanzas_layout(), "Análisis Financiero"
    elif pathname == "/ventas": return get_sales_layout(), "Gestión de Ventas"
    elif pathname == "/gastos": return get_expenses_layout(), "Control de Gastos"
    elif pathname == "/productos": return get_products_layout(), "Inventario de Productos"
    elif pathname == "/insumos": return get_material_layout(), "Inventario de Insumos"
    elif pathname == "/pedidos": return get_orders_layout(), "Gestión de Pedidos"
    elif pathname == "/directorio": return get_dir_layout(), "Directorio y Contactos"
    elif pathname == "/reportes": return get_summary_layout(), "Reportes y Exportación"
    return get_dashboard_layout(), "Dashboard General"

@app.callback(Output('subscription-alert', 'children'), Input('url', 'pathname'))
def display_subscription_warning(pathname):
    if current_user.is_authenticated and not current_user.is_admin and pathname not in ['/login', '/logout', '/change-password']:
        today = date.today()
        if hasattr(current_user, 'subscription_end_date') and current_user.subscription_end_date:
            sub_end = current_user.subscription_end_date
            if isinstance(sub_end, str):
                 try: sub_end = date.fromisoformat(sub_end)
                 except: return None 
            if isinstance(sub_end, date):
                if today <= sub_end <= today + timedelta(days=5):
                    days = (sub_end - today).days
                    msg = "hoy" if days == 0 else f"en {days} días"
                    return dbc.Alert(f"⚠️ Tu suscripción vence {msg} ({sub_end}).", color="warning", dismissable=True) 
    return None

@app.callback(Output('summary-date-picker', 'disabled'), Input('summary-see-all-switch', 'value'))
def toggle_summary_date_picker(see_all): return see_all

@app.callback(Output('download-summary-excel', 'data'), Input('btn-download-summary-excel', 'n_clicks'), [State('summary-date-picker', 'start_date'), State('summary-date-picker', 'end_date'), State('summary-see-all-switch', 'value'), State('summary-sheet-selector', 'value')], prevent_initial_call=True)
def download_full_summary(n, start, end, see_all, selected_sheets):
    if n is None: raise PreventUpdate
    user_id = int(current_user.id)
    excel_bytes = generate_excel_summary(user_id, start if not see_all else None, end if not see_all else None, selected_sheets or ["resultados"])
    return dcc.send_bytes(excel_bytes.getvalue(), f"Resumen_Empren-D_{'HISTORICO' if see_all else date.today().strftime('%Y-%m-%d')}.xlsx")

@app.callback(
    Output('profile-modal', 'is_open'), Output('profile-display-name', 'value'), Output('profile-sub-info', 'children'), Output('profile-alert', 'children'), Output('profile-old-pass', 'value'), Output('profile-new-pass', 'value'), Output('profile-confirm-pass', 'value'),
    [Input('sidebar-btn-settings', 'n_clicks'), Input('close-profile-modal', 'n_clicks')], State('profile-modal', 'is_open'), prevent_initial_call=True
)
def toggle_profile_modal(n_open, n_close, is_open):
    if (n_open is None or n_open == 0) and (n_close is None or n_close == 0): raise PreventUpdate
    if is_open: return False, dash.no_update, dash.no_update, None, "", "", ""
    sub_info = f"Vence el: {current_user.subscription_end_date.strftime('%Y-%m-%d')}" if hasattr(current_user, 'subscription_end_date') and current_user.subscription_end_date else "Sin vencimiento"
    return True, current_user.display_name, sub_info, None, "", "", ""

@app.callback(Output('profile-alert', 'children', allow_duplicate=True), Output('store-data-signal', 'data', allow_duplicate=True), Input('save-profile-button', 'n_clicks'), [State('profile-display-name', 'value'), State('profile-old-pass', 'value'), State('profile-new-pass', 'value'), State('profile-confirm-pass', 'value'), State('store-data-signal', 'data')], prevent_initial_call=True)
def save_profile_changes(n, new_display, old_p, new_p, conf_p, sig):
    if not n: raise PreventUpdate
    uid = int(current_user.id)
    alerts = []; signal_upd = dash.no_update
    if new_display and new_display.strip() != current_user.display_name:
        try: update_user_display_name(uid, new_display); alerts.append(dbc.Alert("Nombre actualizado.", color="success")); signal_upd = (sig or 0) + 1
        except Exception as e: alerts.append(dbc.Alert(f"Error nombre: {e}", color="danger"))
    if old_p and new_p:
        if new_p != conf_p: alerts.append(dbc.Alert("Contraseñas no coinciden.", color="danger"))
        else:
            try: change_user_password(uid, old_p, new_p); alerts.append(dbc.Alert("Contraseña actualizada.", color="success"))
            except Exception as e: alerts.append(dbc.Alert(f"Error pass: {e}", color="danger"))
    elif old_p or new_p: alerts.append(dbc.Alert("Llena todos los campos de contraseña.", color="warning"))
    return alerts or dbc.Alert("Sin cambios.", color="info"), signal_upd

register_dashboard_callbacks(app)
register_finanzas_callbacks(app)
register_sales_callbacks(app)
register_expenses_callbacks(app)
register_products_callbacks(app)
register_login_callbacks(app)
register_admin_callbacks(app)
register_material_callbacks(app)
register_orders_callbacks(app)
register_dir_callbacks(app)
register_summary_callbacks(app)
register_notification_callbacks(app)

if __name__ == '__main__':
    app.run(debug=True)