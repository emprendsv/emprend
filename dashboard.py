# dashboard.py
from dash import dcc, html
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output
from dash.exceptions import PreventUpdate
import plotly.express as px
import pandas as pd
from datetime import date
from flask_login import current_user
import plotly.graph_objects as go

from app import app
from database import load_products, load_categories, calculate_financials, load_raw_materials

today = date.today()
start_of_month = today.replace(day=1)

def get_layout():
    card_base = "shadow-sm border-0 h-100"
    
    return html.Div(className="p-2 p-md-4", children=[ 
        
        # --- FILTROS ---
        dbc.Row([
            dbc.Col([
                dbc.Row([
                    dbc.Col(dcc.DatePickerRange(
                        id='dashboard-date-picker', 
                        start_date=start_of_month, 
                        end_date=today,
                        display_format='YYYY-MM-DD', 
                        className="shadow-sm bg-white border rounded-2", 
                        persistence=True, 
                        persistence_type='session'
                    ), width="auto"),
                    
                    dbc.Col(dbc.Switch(
                        id="dashboard-see-all-switch", 
                        label="Ver Histórico", 
                        value=True, 
                        persistence=True, 
                        persistence_type='session', 
                        className="fw-bold text-muted pt-1"
                    ), width="auto")
                ], align="center", className="g-2 justify-content-start")
            ], width=12, lg=7)
            
        ], align="center", className="mb-4 pb-2 border-bottom"),

        dbc.Tabs(id="dashboard-tabs", active_tab="tab-sales", children=[
            
            # --- TAB 1: VENTAS ---
            dbc.Tab(label="Ventas y Tendencias", tab_id="tab-sales", children=[
                html.Div(className="pt-4", children=[
                    # 1. KPIs
                    dbc.Row([
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Ventas Netas", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-kpi-revenue", className="fw-bold text-primary")
                        ]), className=f"{card_base} border-top border-4 border-primary"), width=6, lg=3),
                        
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Ganancia Bruta", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-kpi-gross", className="fw-bold text-success")
                        ]), className=f"{card_base} border-top border-4 border-success"), width=6, lg=3),
                        
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Tickets / Ventas", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-kpi-orders", className="fw-bold text-dark")
                        ]), className=f"{card_base} border-top border-4 border-dark"), width=6, lg=3),
                        
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Unidades Vendidas", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-kpi-units", className="fw-bold text-info")
                        ]), className=f"{card_base} border-top border-4 border-info"), width=6, lg=3),
                    ], className="mb-4 g-3"),

                    # 2. Gráfico Mensual
                    dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id="dash-monthly-bar"), className=card_base + " p-2"), xs=12),
                    ], className="mb-4"),

                    # 3. Métodos de Pago y Canales (Pie Charts)
                    dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id="dash-payment-pie"), className=card_base + " p-2"), xs=12, md=6),
                        dbc.Col(dbc.Card(dcc.Graph(id="dash-channels-pie"), className=card_base + " p-2"), xs=12, md=6),
                    ], className="mb-4 g-3"),
                    
                    # 4. Clientes y Categorías
                     dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id="dash-top-clients-bar"), className=card_base + " p-2"), xs=12, lg=6),
                        dbc.Col(dbc.Card(dcc.Graph(id="dash-category-pie"), className=card_base + " p-2"), xs=12, lg=6),
                    ], className="mb-4 g-3"),

                    # 5. Top Productos
                    dbc.Row([
                        # --- NUEVO BLOQUE CON SCROLL ---
                        dbc.Col(dbc.Card([
                            dbc.CardHeader("Rendimiento por Producto (Todo el Catálogo)", className="bg-white fw-bold"),
                            html.Div(
                                dcc.Graph(id="dash-top-products-bar"),
                                style={"height": "500px", "overflowY": "auto", "overflowX": "hidden"}
                            )
                        ], className=card_base), xs=12),
                    ], className="mb-4"),

                    # 6. Tendencia Diaria
                    dbc.Row([
                        dbc.Col(dbc.Card([
                            dbc.CardHeader("Tendencia Diaria Detallada", className="bg-white fw-bold"),
                            dbc.CardBody(dcc.Graph(id="dash-sales-trend"))
                        ], className=card_base), xs=12),
                    ], className="mb-4"),
                ])
            ]),

            # --- TAB 2: INVENTARIO ---
            dbc.Tab(label="Inventario y Alertas", tab_id="tab-inventory", children=[
                html.Div(className="pt-4", children=[
                    # KPIs Inv
                    dbc.Row([
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Valor Inv. Productos", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-inv-prod-val", className="fw-bold text-dark")
                        ]), className=f"{card_base} border-top border-4 border-warning"), width=12, md=6),
                        
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Valor Inv. Insumos", className="text-muted small fw-bold text-uppercase"),
                            html.H3(id="dash-inv-mat-val", className="fw-bold text-secondary")
                        ]), className=f"{card_base} border-top border-4 border-secondary"), width=12, md=6),
                    ], className="mb-4 g-3"),

                    # Alertas
                    dbc.Row([
                        dbc.Col(dbc.Card([
                            dbc.CardHeader([html.I(className="bi bi-exclamation-triangle-fill me-2"), "Productos Bajos en Stock"], className="bg-warning text-dark fw-bold border-bottom-0"),
                            dbc.CardBody(html.Div(id="dash-alert-products", style={"maxHeight": "300px", "overflowY": "auto"}))
                        ], className=card_base), xs=12, md=6),
                        
                        dbc.Col(dbc.Card([
                            dbc.CardHeader([html.I(className="bi bi-exclamation-octagon-fill me-2"), "Insumos Bajos en Stock"], className="bg-danger text-white fw-bold border-bottom-0"),
                            dbc.CardBody(html.Div(id="dash-alert-materials", style={"maxHeight": "300px", "overflowY": "auto"}))
                        ], className=card_base), xs=12, md=6),
                    ], className="g-3")
                ])
            ]),
        ])
    ])

def register_callbacks(app):
    @app.callback(
        Output('dash-kpi-revenue', 'children'), 
        Output('dash-kpi-gross', 'children'),
        Output('dash-kpi-orders', 'children'),
        Output('dash-kpi-units', 'children'),
        Output('dash-monthly-bar', 'figure'),
        Output('dash-payment-pie', 'figure'), # Nuevo
        Output('dash-channels-pie', 'figure'),
        Output('dash-top-clients-bar', 'figure'),
        Output('dash-category-pie', 'figure'),
        Output('dash-top-products-bar', 'figure'),
        Output('dash-sales-trend', 'figure'),
        Output('dash-inv-prod-val', 'children'),   
        Output('dash-inv-mat-val', 'children'),  
        Output('dash-alert-products', 'children'), 
        Output('dash-alert-materials', 'children'),
        Output('dashboard-date-picker', 'disabled'),
        
        [Input('dashboard-date-picker', 'start_date'),
         Input('dashboard-date-picker', 'end_date'),
         Input('dashboard-see-all-switch', 'value'),
         Input('store-data-signal', 'data')]
    )
    def update_dashboard(start_date, end_date, see_all, signal):
        if not current_user.is_authenticated or not all([start_date, end_date]):
            raise PreventUpdate

        results = calculate_financials(start_date, end_date, current_user.id, see_all=see_all)
        merged_df = results['merged_df']
        
        kpi_rev = f"${results['net_revenue']:,.2f}"
        kpi_gross = f"${results['gross_profit']:,.2f}"
        kpi_orders = f"{results['num_sales']}"
        kpi_units = f"{results['unidades_vendidas']}"

        layout_style = dict(
            paper_bgcolor='rgba(0,0,0,0)', 
            plot_bgcolor='rgba(0,0,0,0)', 
            font=dict(family="Poppins, sans-serif", color="#333"),
            margin=dict(l=20, r=20, t=40, b=20)
        )
        
        # A. Combo Chart (Mensual)
        sales_df = results.get('sales_df', pd.DataFrame())
        fig_monthly = go.Figure()

        if not sales_df.empty:
            sales_df['month_period'] = sales_df['sale_date'].dt.to_period('M')
            monthly_data = sales_df.groupby('month_period').agg({'total_amount': 'sum', 'quantity': 'sum'}).sort_index()
            months_str = [str(m) for m in monthly_data.index]
            revenues = monthly_data['total_amount']
            units = monthly_data['quantity']

            fig_monthly.add_trace(go.Bar(x=months_str, y=revenues, name='Ingresos ($)', marker_color='#0d6efd', text=[f"${x:,.0f}" for x in revenues], textposition='auto', opacity=0.75))
            fig_monthly.add_trace(go.Scatter(x=months_str, y=units, name='Unidades', mode='lines+markers+text', yaxis='y2', line=dict(color='#fd7e14', width=3), marker=dict(size=8, color='#fd7e14'), text=[f"{int(x)}" for x in units], textposition='top center', textfont=dict(color='#fd7e14', weight='bold')))

            max_rev = revenues.max() if not revenues.empty else 0
            max_units = units.max() if not units.empty else 0
            
            fig_monthly.update_layout(
                title='Ingresos vs. Volumen', legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
                yaxis=dict(title=dict(text="Ingresos ($)", font=dict(color="#0d6efd")), tickfont=dict(color="#0d6efd"), range=[0, max_rev * 1.2], showgrid=True, gridcolor='#f0f0f0'),
                yaxis2=dict(title=dict(text="Unidades (#)", font=dict(color="#fd7e14")), tickfont=dict(color="#fd7e14"), range=[0, max_units * 1.25], overlaying='y', side='right', showgrid=False),
                **layout_style, height=350
            )
        else:
            fig_monthly = go.Figure().update_layout(title="Sin datos", **layout_style)

        # B. Top Clientes (Ahora en una fila compartida)
        fig_clients = go.Figure().update_layout(title="Top Clientes (Sin datos)", **layout_style)

        if not merged_df.empty:
            df_clients = merged_df.copy()
            df_clients['total_amount'] = pd.to_numeric(df_clients['total_amount'], errors='coerce')
            df_clients.dropna(subset=['total_amount'], inplace=True)
            df_clients['client_name'] = df_clients['client_name'].fillna("Consumidor Final")
            
            if not df_clients.empty:
                client_rev = df_clients.groupby('client_name')['total_amount'].sum().nlargest(5).sort_values(ascending=True).reset_index()
                fig_clients = px.bar(client_rev, x='total_amount', y='client_name', orientation='h', text='total_amount', title='Top Clientes', labels={'client_name': 'Cliente', 'total_amount': 'Ingresos'})
                max_cli = client_rev['total_amount'].max() if not client_rev.empty else 0
                fig_clients.update_layout(**layout_style, height=350, xaxis=dict(range=[0, max_cli * 1.25], showgrid=False))
                fig_clients.update_traces(marker_color='#6f42c1', textposition='outside', texttemplate='%{x:.2s}')

        # C. Canales
        if not merged_df.empty:
            df_chan = merged_df.copy()
            df_chan['channel_name'] = df_chan['channel_name'].fillna("Desconocido")
            chan_rev = df_chan.groupby('channel_name')['total_amount'].sum().reset_index()
            fig_channels = px.pie(chan_rev, values='total_amount', names='channel_name', title='Por Canal de Venta', hole=0.5)
            fig_channels.update_layout(**layout_style, height=350)
            fig_channels.update_traces(textposition='inside', textinfo='percent+label')
        else:
            fig_channels = px.pie(title="Sin datos").update_layout(**layout_style)

        # C.2 NUEVO: Método de Pago (Payment Method)
        if not merged_df.empty:
            df_pay = merged_df.copy()
            # Rellenar nulos con "Efectivo" (por compatibilidad con datos viejos)
            df_pay['payment_method'] = df_pay['payment_method'].fillna("Efectivo")
            pay_rev = df_pay.groupby('payment_method')['total_amount'].sum().reset_index()
            
            fig_pay = px.pie(pay_rev, values='total_amount', names='payment_method', title='Por Método de Pago', hole=0.5, color_discrete_sequence=px.colors.sequential.RdBu)
            fig_pay.update_layout(**layout_style, height=350)
            fig_pay.update_traces(textposition='inside', textinfo='percent+label')
        else:
            fig_pay = px.pie(title="Sin datos").update_layout(**layout_style)

        # D. Categorías
        if not merged_df.empty:
            cats = load_categories(current_user.id)
            df_cat = pd.merge(merged_df, cats, on='category_id', how='left')
            cat_rev = df_cat.groupby('name_y')['total_amount'].sum().reset_index()
            fig_pie = px.pie(cat_rev, values='total_amount', names='name_y', title='Por Categoría', hole=0.5)
            fig_pie.update_layout(**layout_style, height=350, showlegend=True)
            fig_pie.update_traces(textposition='inside', textinfo='percent+label')
        else:
            fig_pie = px.pie(title="Sin datos").update_layout(**layout_style)
            
        # E. Top Productos
        # E. Top Productos (SIN AGRUPACIÓN 'OTROS' Y CON ETIQUETAS LIMPIAS)
        if not merged_df.empty:
            # 1. Agrupamos todos los productos sin límite de 9
            prod_rev = merged_df.groupby('name')['total_amount'].sum().reset_index().sort_values(by='total_amount', ascending=True)
            
            # 2. Altura dinámica: 30px por cada barra
            dynamic_height = max(450, (len(prod_rev) * 30) + 50)

            # 3. Normalizamos etiquetas con el argumento 'labels'
            fig_bar = px.bar(
                prod_rev, 
                x='total_amount', 
                y='name', 
                orientation='h', 
                text='total_amount',
                labels={
                    'total_amount': 'Ingresos Totales ($)', 
                    'name': 'Nombre del Producto'
                },
                template="plotly_white"
            )
            
            # 4. Corregimos el error de "multiple values for margin"
            # Primero aplicamos el estilo base y LUEGO sobreescribimos el margen específico
            fig_bar.update_layout(**layout_style) 
            
            max_prod = prod_rev['total_amount'].max() if not prod_rev.empty else 0
            
            fig_bar.update_layout(
                height=dynamic_height, 
                xaxis=dict(range=[0, max_prod * 1.25], showgrid=False),
                yaxis=dict(title=None), # Quitamos el título del eje Y para ganar espacio
                margin=dict(l=10, r=30, t=10, b=10) # Sobreescribe el margen de layout_style
            )
            
            fig_bar.update_traces(
                marker_color='#20c997', 
                textposition='outside', 
                texttemplate='$%{x:,.2f}' # Formato de moneda en las barras
            )
        else:
            fig_bar = px.bar(title="Sin datos").update_layout(**layout_style)

        # F. Tendencia
        if not merged_df.empty:
            # 1. Agrupar por día y asegurar que no falten fechas (rellenar con 0)
            sales_by_day = merged_df.groupby(merged_df['sale_date'].dt.date)['total_amount'].sum().reset_index()
            sales_by_day.columns = ['fecha', 'venta']
            
            # 2. Calcular Media Móvil de 7 días para suavizar el "relajo"
            sales_by_day['tendencia'] = sales_by_day['venta'].rolling(window=7, min_periods=1).mean()

            # 3. Crear gráfico de área para la venta diaria y línea gruesa para la tendencia
            fig_trend = go.Figure()

            # Capa 1: El área (Venta diaria real con opacidad baja)
            fig_trend.add_trace(go.Scatter(
                x=sales_by_day['fecha'], y=sales_by_day['venta'],
                fill='tozeroy', name='Venta Diaria',
                line=dict(color='rgba(50, 168, 82, 0.2)', width=0.5),
                fillcolor='rgba(50, 168, 82, 0.1)'
            ))

            # Capa 2: La línea de tendencia (Media móvil, más gruesa y sólida)
            fig_trend.add_trace(go.Scatter(
                x=sales_by_day['fecha'], y=sales_by_day['tendencia'],
                mode='lines', name='Tendencia (Prom. 7 días)',
                line=dict(color='#32a852', width=3, shape='spline') # 'spline' suaviza las curvas
            ))

            fig_trend.update_layout(
                **layout_style,
                height=350,
                xaxis=dict(title="Fecha", showgrid=False),
                yaxis=dict(title="Monto ($)", gridcolor='#f0f0f0'),
                legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
                hovermode="x unified" # Muestra ambos valores al pasar el mouse
            )
        else:
            fig_trend = px.line(title="Sin datos").update_layout(**layout_style)

        # 4. INVENTARIO
        products_df = load_products(current_user.id)
        if not products_df.empty:
            active_prods = products_df[products_df['is_active'] == True]
            val_prods = (active_prods['price'] * active_prods['stock']).sum() 
            threshold_col = 'alert_threshold' if 'alert_threshold' in active_prods.columns else 'min_stock'
            low_stock_p = active_prods[active_prods['stock'] <= active_prods[threshold_col]]
            
            if low_stock_p.empty:
                alert_p_ui = html.Div([html.I(className="bi bi-check-circle-fill text-success me-2"), "Todo en orden"], className="text-success fw-bold")
            else:
                alert_p_ui = dbc.ListGroup([dbc.ListGroupItem([html.Div([html.Span(row['name'], className="fw-bold"), html.Span(f"{row['stock']}", className="badge bg-danger rounded-pill float-end")])], className="border-0 border-bottom") for _, row in low_stock_p.iterrows()], flush=True)
        else:
            val_prods = 0
            alert_p_ui = "Sin productos."

        raw_df = load_raw_materials(current_user.id)
        if not raw_df.empty:
            val_mats = (raw_df['current_stock'] * raw_df['average_cost']).sum()
            low_stock_m = raw_df[raw_df['current_stock'] <= raw_df['alert_threshold']]
            if low_stock_m.empty:
                alert_m_ui = html.Div([html.I(className="bi bi-check-circle-fill text-success me-2"), "Todo en orden"], className="text-success fw-bold")
            else:
                alert_m_ui = dbc.ListGroup([dbc.ListGroupItem([html.Div([html.Span(row['name'], className="fw-bold"), html.Span(f"{float(row['current_stock']):.2f}", className="badge bg-warning text-dark rounded-pill float-end")])], className="border-0 border-bottom") for _, row in low_stock_m.iterrows()], flush=True)
        else:
            val_mats = 0
            alert_m_ui = "Sin insumos."

        return (kpi_rev, kpi_gross, kpi_orders, kpi_units, fig_monthly, fig_pay, fig_channels, fig_clients, fig_pie, fig_bar, fig_trend, f"${val_prods:,.2f}", f"${val_mats:,.2f}", alert_p_ui, alert_m_ui, see_all)