import dash_bootstrap_components as dbc
from dash import html, dcc

# Colores extraídos de tu identidad visual (index.py y login.py)
BRAND_GRADIENT = "linear-gradient(135deg, #32a852 0%, #2c3e50 100%)"
SIDEBAR_DARK = "#1e293b"
SUCCESS_GREEN = "#32a852"

def get_landing_layout():
    return html.Div([
        # --- NAVBAR (Estilo App index.py) ---
        dbc.Navbar(
            dbc.Container([
                html.A(
                    dbc.Row([
                        dbc.Col(html.Img(src="/assets/logo_blanco.png", height="40px")),
                        dbc.Col(dbc.NavbarBrand("Empren-D", className="ms-2 fw-bold text-white", style={"fontSize": "1.6rem"})),
                    ], align="center", className="g-0"),
                    href="/", style={"textDecoration": "none"}
                ),
                dbc.Nav([
                    dbc.Button(
                        "ENTRAR A MI PANEL", 
                        href="/login", 
                        className="ms-3 fw-bold px-4 shadow-sm btn-landing-cta", # Clase personalizada agregada
                        style={
                            "borderRadius": "30px", 
                            "fontSize": "0.9rem",
                            "backgroundColor": "white",      # Fondo inicial blanco
                            "color": "#32a852",              # Texto inicial verde
                   
                            "transition": "all 0.3s ease"    # Transición suave para el cambio de color
                        }
                    )
                ], className="ms-auto", navbar=True)
            ], fluid=True),
            style={"background": "linear-gradient(135deg, #32a852 0%, #0f172a 100%)", "zIndex": "1000"},
            className="py-2 sticky-top shadow-sm",
            dark=True
        ),

        # --- HERO SECTION (Impacto Directo) ---
        html.Div(
            style={
                "background": f"radial-gradient(circle at top left, #3d4e63, #0f172a)",
                "padding": "100px 0 160px 0",
                "color": "white",
                "position": "relative"
            },
            children=[
                dbc.Container([
                    dbc.Row([
                        dbc.Col([
                            # dbc.Badge("NUEVA VERSIÓN 3.0", className="mb-3 p-2 px-3 bg-success rounded-pill"),
                            html.H1([
                                "Toma el control total de tu ", 
                                html.Span("Producción y Finanzas", style={"color": SUCCESS_GREEN})
                            ], className="display-3 fw-bold mb-4", style={"color":"white","lineHeight": "1.1"}),
                            html.P(
                                "Tu inventario, tus pedidos y consignaciones, tus ventas y tu ganancia real. Todo en un mismo lugar, sin complicaciones.",
                                className="lead mb-5 opacity-75", style={"maxWidth": "550px"}
                            ),
                            # html.Div([
                            #     dbc.Button("Comenzar Ahora", href="/login", size="lg", className="me-3 px-5 fw-bold shadow", 
                            #                style={"backgroundColor": SUCCESS_GREEN, "border": "none", "borderRadius": "30px"}),
                            #     # dbc.Button("Ver Tutorial", color="light", outline=True, size="lg", className="px-4 fw-bold", 
                            #             #    style={"borderRadius": "30px", "color": "white", "borderColor": "rgba(255,255,255,0.3)"}),
                            # ])
                        ], lg=7, className="text-center text-lg-start"),
                        
                        dbc.Col([
                            # IMAGEN 1: Dashboard Mockup (Ver sugerencia abajo)
                            html.Div([
                                html.Img(src="/assets/landing/dashboard.jpg", className="img-fluid",
                                         style={"filter": "drop-shadow(0 30px 60px rgba(0,0,0,0.6))", "borderRadius": "15px"})
                            ], className="mt-5 mt-lg-0")
                        ], lg=5)
                    ])
                ])
            ]
        ),

        # --- SECCIÓN DE FUNCIONES (Basado en tus módulos reales) ---
        dbc.Container(id="features", style={"marginTop": "-100px"}, children=[
            dbc.Row([
                # Módulo 1: Producción y Recetas (BOM)
                render_feature_card(
                    "fas fa-boxes", "Recetas e Insumos", 
                    "Define cuánto gastas de cada material. El sistema te resta el stock de tus productos e insumos automáticamente al vender.",
                    "/assets/landing/inventario.jpg" # IMAGEN 2
                ),
                # Módulo 2: Finanzas P&L
                render_feature_card(
                    "fas fa-wallet", "Finanzas de Verdad", 
                    "Visualiza tu P&L real: Tus ingresos, Costos, Gastos, Mermas, Comisiones de Canales y Mas.",
                    "/assets/landing/finanzas.jpg" # IMAGEN 3
                ),
                # Módulo 3: Gestión de Pedidos
                render_feature_card(
                    "fas fa-clipboard-list", "Controla tus Pedidos", 
                    "Gestiona pedidos personalizados con fechas de entrega y estados de producción.",
                    "/assets/landing/pedidos.jpg" # IMAGEN 4
                ),
            ])
        ]),

        # --- SECCIÓN DETALLE: IMPORTACIÓN MASIVA (Lo último que trabajamos) ---
        html.Div(className="py-5 my-5 bg-light", children=[
            dbc.Container([
                dbc.Row(align="center", children=[
                    dbc.Col([
                        html.Img(src="/assets/landing/import.jpg", className="img-fluid rounded shadow-lg") # IMAGEN 5
                    ], md=6),
                    dbc.Col([
                        html.H2("Importación Inteligente.", className="fw-bold mb-4"),
                        html.P("¿Tienes cientos de ventas y gastos en Excel? Súbelas todas de una vez para tener todo tu historial en un mismo lugar.", className="lead"),
                        html.Ul([
                            html.Li("Validador automático de SKU y existencias."),
                            html.Li("Editor en pantalla para corregir errores antes de guardar."),
                        ], className="mt-3 text-muted"),
                        # dbc.Button("Probar Importador", href="/login", color="success", className="mt-3 fw-bold px-4 rounded-pill")
                    ], md=6, className="ps-md-5")
                ])
            ])
        ]),

        # --- SECCIÓN CRM Y CANALES ---
        dbc.Container(className="py-5 mb-5", children=[
            dbc.Row(align="center", children=[
                dbc.Col([
                    html.H2("Centraliza tus Canales de Venta", className="fw-bold mb-4 text-primary"),
                    html.P("Ya sea que vendas en Instagram, Ferias o Consignación, Empren-D calcula las comisiones de cada punto por ti.", className="text-muted"),
                    dbc.Row([
                        dbc.Col([
                            html.Div([
                                html.I(className="fas fa-store me-2 text-success"), 
                                html.B("Consignaciones"), 
                                html.P("Rastrea el stock que dejaste en tiendas aliadas.", className="small text-muted")
                            ])
                        ], width=6),
                        dbc.Col([
                            html.Div([
                                html.I(className="fas fa-address-book me-2 text-success"), 
                                html.B("Directorio de Clientes"), 
                                html.P("Historial de compras y contacto de tus clientes.", className="small text-muted")
                            ])
                        ], width=6),
                    ])
                ], md=6),
                dbc.Col([
                    # IMAGEN 6: CRM / Directorio
                    html.Img(src="/assets/landing/ventas.jpg", className="img-fluid rounded shadow-lg")
                ], md=6)
            ])
        ]),

        # --- FOOTER ---
        html.Footer(
            className="py-5 text-white", style={"background": "#0f172a"},
            children=dbc.Container([
                dbc.Row([
                    dbc.Col([
                        html.H4("Empren-D", className="fw-bold mb-4"),
                        html.P("La herramienta definitiva para el emprendedor moderno en El Salvador.", className="opacity-50 small")
                    ], md=6),
                    dbc.Col([
                        html.H6("Contáctanos", className="fw-bold mb-3 text-success"),
                        html.P("infoemprend.sv@gmail.com", className="small mb-1 opacity-75"),
                        html.P("+503 7223 9824", className="small opacity-75")
                    ], md=6, className="text-md-end"),
                ]),
                html.Hr(className="opacity-25"),
                html.P("© 2025 Empren-D SV.", className="text-center small opacity-50")
            ])
        )
    ], style={"fontFamily": "'Poppins', sans-serif", "backgroundColor": "#fff"})

def render_feature_card(icon, title, text, img_src):
    """Helper para crear las tarjetas de funciones."""
    return dbc.Col(dbc.Card([
        dbc.CardBody([
            html.Div(html.I(className=icon), className="mb-4", 
                     style={"fontSize": "2.2rem", "color": SUCCESS_GREEN}),
            html.H5(title, className="fw-bold mb-3"),
            html.P(text, className="text-muted small mb-4", style={"minHeight": "60px"}),
            html.Img(src=img_src, className="img-fluid rounded border")
        ])
    ], className="border-0 shadow p-2 h-100 text-center", style={"borderRadius": "25px"}), md=4, className="mb-4")