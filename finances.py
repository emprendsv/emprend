# finances.py
from dash import dcc, html, dash_table
import dash_bootstrap_components as dbc
from dash.dependencies import Input, Output
from dash.exceptions import PreventUpdate
from dash.dash_table.Format import Format, Scheme, Symbol
import plotly.express as px
import plotly.graph_objects as go
import pandas as pd
from datetime import date, timedelta
from flask_login import current_user

from app import app
from database import calculate_financials, load_products

today = date.today()
start_of_this_month = today.replace(day=1)
end_of_last_month = start_of_this_month - timedelta(days=1)
start_of_last_month = end_of_last_month.replace(day=1)

def get_layout():
    # Estilos base
    card_base = "shadow-sm border-0 h-100"

    return html.Div(className="p-2 p-md-4", children=[
        
        # --- HEADER Y FILTROS ---
        dbc.Row([
                    dbc.Col(dcc.DatePickerRange(
                        id='finances-date-picker', 
                        start_date=start_of_this_month, 
                        end_date=today,
                        display_format='YYYY-MM-DD', 
                        className="shadow-sm bg-white border rounded-2", 
                        persistence=True, 
                        persistence_type='session'
                    ), width="auto"),
                    
                    dbc.Col(dbc.Switch(
                        id="finances-see-all-switch", 
                        label="Ver Histórico", 
                        value=True,
                        persistence=True, 
                        persistence_type='session', 
                        className="fw-bold text-muted pt-1"
                    ), width="auto")
                ], align="center", className="g-2 justify-content-start"),

        dbc.Tabs(id="finances-sub-tabs", active_tab="tab-pnl", children=[
            
            # --- TAB 1: RESULTADOS (P&L) ---
            dbc.Tab(label="Resultados (P&L)", tab_id="tab-pnl", children=[
                html.Div(className="pt-4", children=[
                    
                    # KPIs de Margen
                    dbc.Row([
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Margen Bruto", className="text-muted small text-uppercase fw-bold"),
                            html.H3(id="fin-kpi-gross-margin", className="fw-bold text-success"),
                            # --- NUEVA INFO SECUNDARIA ---
                            html.Small(id="fin-kpi-gross-info", className="text-muted small") 
                        ]), className=f"{card_base} border-top border-4 border-success"), width=12, md=4),
                        
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Margen Neto", className="text-muted small text-uppercase fw-bold"),
                            html.H3(id="fin-kpi-net-margin", className="fw-bold text-primary"),
                            # --- NUEVA INFO SECUNDARIA ---
                            html.Small(id="fin-kpi-net-info", className="text-muted small")
                        ]), className=f"{card_base} border-top border-4 border-primary"), width=12, md=4),
                        
                        # Ticket Promedio se mantiene igual
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Ticket Promedio", className="text-muted small text-uppercase fw-bold"),
                            html.H3(id="fin-kpi-ticket", className="fw-bold text-dark")
                        ]), className=f"{card_base} border-top border-4 border-dark"), width=12, md=4),
                    ], className="mb-4 g-3"),

                    # Waterfall y Tabla P&L
                    dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id="fin-waterfall-chart"), className=card_base + " p-2"), xs=12, lg=7),
                        dbc.Col(dbc.Card([
                            dbc.CardHeader("Estado de Resultados", className="bg-white fw-bold border-bottom-0"),
                            dbc.CardBody(dash_table.DataTable(
                                id='fin-pnl-table',
                                columns=[
                                    {"name": "Concepto", "id": "Concepto"}, 
                                    {"name": "Monto", "id": "Monto", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed, symbol=Symbol.yes, symbol_prefix='$')}
                                ],
                                style_as_list_view=True,
                                style_cell={'textAlign': 'left', 'fontFamily': 'sans-serif', 'padding': '10px'},
                                style_header={'backgroundColor': 'white', 'fontWeight': 'bold', 'borderBottom': '2px solid #eee'},
                                style_data_conditional=[
                                    {'if': {'row_index': 2}, 'fontWeight': 'bold', 'backgroundColor': '#f8f9fa'}, # Ingreso Neto
                                    {'if': {'row_index': 4}, 'fontWeight': 'bold', 'backgroundColor': '#e8f5e9', 'color': '#198754'}, # Ganancia Bruta
                                    {'if': {'row_index': 7}, 'fontWeight': 'bold', 'backgroundColor': '#d1e7dd', 'color': '#0f5132'} # Ganancia Neta
                                ]
                            ), className="p-0")
                        ], className=card_base), xs=12, lg=5),
                    ], className="mb-4 g-3"),

                    # --- NUEVA SECCIÓN: TABLA RENTABILIDAD POR PRODUCTO ---
                    dbc.Card([
                        dbc.CardHeader("Detalle de Rentabilidad por Producto", className="bg-white fw-bold text-primary"),
                        dbc.CardBody([
                            dash_table.DataTable(
                                id='fin-product-performance-table',
                                columns=[
                                    {"name": "Producto", "id": "name"},
                                    {"name": "Unidades", "id": "quantity"},
                                    {"name": "Ingresos ($)", "id": "total_amount", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed, symbol=Symbol.yes)},
                                    {"name": "Costo Total ($)", "id": "cogs_total", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed, symbol=Symbol.yes)},
                                    {"name": "Ganancia Bruta ($)", "id": "gross_profit", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed, symbol=Symbol.yes)},
                                    {"name": "Margen (%)", "id": "margin_pct", 'type': 'numeric', 'format': Format(precision=1, scheme=Scheme.fixed, symbol=Symbol.yes, symbol_suffix='%')},
                                ],
                                style_as_list_view=True,
                                sort_action='native',
                                page_size=10,
                                style_cell={'textAlign': 'left', 'padding': '10px', 'fontSize': '0.9rem'},
                                style_header={'fontWeight': 'bold', 'backgroundColor': '#f8f9fa'},
                                style_data_conditional=[
                                    {'if': {'column_id': 'gross_profit', 'filter_query': '{gross_profit} < 0'}, 'color': 'red', 'fontWeight': 'bold'},
                                    {'if': {'column_id': 'margin_pct', 'filter_query': '{margin_pct} > 50'}, 'color': 'green', 'fontWeight': 'bold'}
                                ]
                            )
                        ])
                    ], className=card_base + " mt-4")
                ])
            ]),

            # --- TAB 2: HISTÓRICO MENSUAL ---
            dbc.Tab(label="Histórico Mensual", tab_id="tab-monthly", children=[
                html.Div(className="pt-4", children=[
                    dbc.Card(dcc.Graph(id="fin-monthly-chart"), className=card_base + " p-3")
                ])
            ]),

            # --- TAB 3: GASTOS ---
            dbc.Tab(label="Análisis de Gastos", tab_id="tab-expenses", children=[
                html.Div(className="pt-4", children=[
                     dbc.Row([
                        dbc.Col(dbc.Card(dcc.Graph(id='fin-expense-pie'), className=card_base + " p-2"), xs=12, md=6),
                        dbc.Col(dbc.Card([
                            dbc.CardHeader("Detalle de Gastos", className="bg-white fw-bold"),
                            dbc.CardBody(dash_table.DataTable(
                                id='fin-expense-table',
                                columns=[{"name": "Categoría", "id": "Categoría"}, {"name": "Concepto", "id": "Concepto"}, {"name": "Monto", "id": "Monto", 'type': 'numeric', 'format': Format(precision=2, scheme=Scheme.fixed, symbol=Symbol.yes)}],
                                style_cell={'textAlign': 'left', 'padding': '10px'},
                                style_as_list_view=True,
                                style_header={'fontWeight': 'bold', 'backgroundColor': 'white'},
                                page_size=10, sort_action='native'
                            ))
                        ], className=card_base), xs=12, md=6),
                    ], className="g-3"),
                    dbc.Row([
                        dbc.Col(dbc.Card([
                            dbc.CardHeader("💸 Pérdidas de Inventario (Mermas y Regalos)", className="bg-white fw-bold text-danger"),
                            dbc.CardBody(
                                dcc.Loading(
                                    html.Div(id="fin-losses-container") # <--- NUEVO TARGET ID
                                )
                            )
                        ], className=card_base), xs=12),
                    ], className="mb-4 mt-4"),
                ])
            ]),

             # --- TAB 4: COMPARACIÓN ---
            dbc.Tab(label="Comparación", tab_id="sub-tab-comparison", children=[
                dbc.Container([
                    # 1. Selectores de Fecha
                    dbc.Row([
                        dbc.Col([html.H6("Período A (Anterior)", className="fw-bold text-muted"), dcc.DatePickerRange(id='comparison-date-picker-a', start_date=start_of_last_month, end_date=end_of_last_month, display_format='YYYY-MM-DD', className="w-100 shadow-sm")], xs=12, md=6, className="mb-3 mb-md-0"),
                        dbc.Col([html.H6("Período B (Actual)", className="fw-bold text-primary"), dcc.DatePickerRange(id='comparison-date-picker-b', start_date=start_of_this_month, end_date=today, display_format='YYYY-MM-DD', className="w-100 shadow-sm")], xs=12, md=6)
                    ], className="mb-4 mt-4"),
                    
                    # 2. Rejilla de Comparación (4 Columnas)
                    html.Div(id='comparison-grid-container', className="mb-5"),
                    
                    # 3. Sección de Productos
                    html.Div(className="border-top pt-4", children=[
                        html.H5("COMPARATIVA DE PRODUCTOS (TOP 5 INGRESOS)", className="mb-4 text-center text-muted fw-bold small"),
                        dbc.Row([
                            dbc.Col(dbc.Card(dcc.Graph(id='top-products-a', style={'height': '350px'}), className=card_base + " p-2"), xs=12, lg=6, className="mb-4 mb-lg-0"),
                            dbc.Col(dbc.Card(dcc.Graph(id='top-products-b', style={'height': '350px'}), className=card_base + " p-2"), xs=12, lg=6)
                        ])
                    ])
                ], fluid=True, className="px-0 pb-5")
            ])
        ])
    ])

def register_callbacks(app):
    @app.callback(
        Output('fin-kpi-gross-margin', 'children'),
        Output('fin-kpi-gross-info', 'children'), # NUEVO
        Output('fin-kpi-net-margin', 'children'),
        Output('fin-kpi-net-info', 'children'),   # NUEVO
        Output('fin-kpi-ticket', 'children'),
        Output('fin-waterfall-chart', 'figure'),
        Output('fin-pnl-table', 'data'),
        Output('fin-product-performance-table', 'data'), # <--- Nuevo Output
        Output('fin-monthly-chart', 'figure'),
        Output('fin-expense-pie', 'figure'),
        Output('fin-expense-table', 'data'),
        Output('finances-date-picker', 'disabled'),
        Output('fin-losses-container', 'children'),
        
        [Input('finances-sub-tabs', 'active_tab'),
         Input('finances-date-picker', 'start_date'),
         Input('finances-date-picker', 'end_date'),
         Input('finances-see-all-switch', 'value'),
         Input('store-data-signal', 'data')]
    )
    def update_finances_main(tab, start, end, see_all, signal):
        if not current_user.is_authenticated or not all([start, end]):
            raise PreventUpdate

    # --- INICIALIZAR VARIABLES SIEMPRE AL PRINCIPIO ---
        losses_ui = html.Div()
        res = calculate_financials(start, end, current_user.id, see_all=see_all)
        
        # KPIs
        kpi_gm = f"{res['gross_margin']:.1f}%"
        kpi_nm = f"{res['net_margin']:.1f}%"
        kpi_tk = f"${res['avg_ticket']:.2f}"

        kpi_gross_info = f"${res['gross_profit']:,.2f}"
        kpi_net_info = f"${res['net_profit']:,.2f}"

        layout_style = dict(
            paper_bgcolor='rgba(0,0,0,0)', plot_bgcolor='rgba(0,0,0,0)',
            font=dict(family="Poppins, sans-serif", color="#333"),
            margin=dict(l=20, r=20, t=40, b=20)
        )

        # Waterfall
        water_x = ["Ingresos", "Dctos", "COGS", "Gastos", "Comisiones", "Gan. Neta"]
        water_y = [res['total_revenue'], -res['total_discounts'], -res['total_cogs'], -res['total_expenses'], -res['total_fees'], res['net_profit']]
        net_color = "#198754" if res['net_profit'] >= 0 else "#dc3545"

        fig_water = go.Figure(go.Waterfall(
            name="P&L", orientation="v",
            measure=["absolute", "relative", "relative", "relative", "relative", "total"],
            x=water_x, y=water_y,
            text=[f"${x:,.0f}" for x in water_y], textposition="outside",
            connector={"line": {"color": "#adb5bd"}},
            increasing={"marker": {"color": "#0d6efd"}},
            decreasing={"marker": {"color": "#fd7e14"}}, 
            totals={"marker": {"color": net_color}}
        ))
        max_val = max(res['total_revenue'], abs(res['net_profit']))
        fig_water.update_layout(**layout_style, title="Flujo de Rentabilidad", height=400,
                                yaxis=dict(range=[min(0, res['net_profit']) - max_val*0.15, max_val * 1.2], showgrid=False))

        # Tabla P&L
        pnl_data = [
            {"Concepto": "(+) Ingresos Brutos", "Monto": res['total_revenue']},
            {"Concepto": "(-) Descuentos", "Monto": -res['total_discounts']},
            {"Concepto": "(=) INGRESOS NETOS", "Monto": res['net_revenue']},
            {"Concepto": "(-) Costo Productos (COGS)", "Monto": -res['total_cogs']},
            {"Concepto": "(=) GANANCIA BRUTA", "Monto": res['gross_profit']},
            {"Concepto": "(-) Gastos Operativos", "Monto": -res['total_expenses']},
            {"Concepto": "(-) Comisiones", "Monto": -res['total_fees']},
            {"Concepto": "(=) GANANCIA NETA", "Monto": res['net_profit']}
        ]

        # --- NUEVA LÓGICA: TABLA DE RENTABILIDAD POR PRODUCTO ---
        product_perf_data = []
        merged_df = res['merged_df']
        
        if not merged_df.empty:
            # Agrupar por nombre de producto
            grp = merged_df.groupby('name').agg({
                'quantity': 'sum',
                'total_amount': 'sum', # Ingreso (Neto de descuentos si apply logic, or raw)
                'cogs_total': 'sum'
            }).reset_index()
            
            # Calcular métricas
            grp['gross_profit'] = grp['total_amount'] - grp['cogs_total']
            grp['margin_pct'] = (grp['gross_profit'] / grp['total_amount'] * 100).fillna(0)
            
            # Ordenar por ganancia
            grp = grp.sort_values(by='gross_profit', ascending=False)
            product_perf_data = grp.to_dict('records')

        # Mensual
        # ... (dentro de update_finances_main en finances.py) ...

        # --- GRAFICO MENSUAL (RELATIVE: INGRESOS POSITIVOS vs PÉRDIDA NEGATIVA) ---
        sales_df = res['sales_df']
        expenses_df = res['expenses_df']
        
        fig_month = go.Figure()
        
        if not sales_df.empty or not expenses_df.empty:
            # 1. Agrupar Ventas
            m_sales = pd.DataFrame()
            if not sales_df.empty:
                sales_df['sale_date'] = pd.to_datetime(sales_df['sale_date'])
                sales_df['M'] = sales_df['sale_date'].dt.to_period('M')
                m_sales = sales_df.groupby('M').agg({
                    'total_amount': 'sum', 
                    'discount_amount': 'sum',
                    'cogs_total': 'sum',
                    'fee_amount': 'sum'
                })
            
            # 2. Agrupar Gastos
            m_expenses = pd.Series(dtype=float)
            if not expenses_df.empty:
                expenses_df['expense_date'] = pd.to_datetime(expenses_df['expense_date'])
                expenses_df['M'] = expenses_df['expense_date'].dt.to_period('M')
                m_expenses = expenses_df.groupby('M')['amount'].sum()
            

            # --- EN finances.py, dentro de la función `update_finances_main` ---

# ... [CÓDIGO ANTERIOR: Lógica del gráfico mensual (fig_month)] ...


            # G. LÓGICA DE PÉRDIDAS (MERMAS) - Ejecutar siempre
            losses_df = res.get('losses_df', pd.DataFrame()) 
            total_losses = res['total_losses'] 
            losses_ui = html.Div() 

            if total_losses > 0 and not losses_df.empty:
                
                # 1. Preparar datos de las Razones
                losses_df['total_loss'] = pd.to_numeric(losses_df['total_loss'], errors='coerce').fillna(0)
                
                try:
                    from database import get_loss_reasons
                    reasons_map = {r['value']: r['label'] for r in get_loss_reasons(current_user.id)}
                    losses_df['reason_name'] = losses_df['reason_id'].map(reasons_map).fillna("Razón Eliminada")
                except:
                    losses_df['reason_name'] = "Razón (Desconocida)"


                # 2. Generar Gráfico de Distribución por Razón
                reason_group = losses_df.groupby('reason_name')['total_loss'].sum().reset_index()
                fig_reason_pie = px.pie(
                    reason_group, values='total_loss', names='reason_name', 
                    title=None, hole=0.7, 
                    color_discrete_sequence=px.colors.sequential.Plasma_r
                )
                # Estilos del gráfico para caber en la tarjeta
                fig_reason_pie.update_traces(hovertemplate="%{label}<br>$%{value:,.2f}<extra></extra>")
                fig_reason_pie.update_layout(
                    paper_bgcolor='rgba(0,0,0,0)', plot_bgcolor='rgba(0,0,0,0)', 
                    margin=dict(l=0, r=0, t=0, b=0), height=150, 
                    showlegend=False, font=dict(size=10) # Reducimos el tamaño para el espacio
                )

                # 3. Cálculos para KPIs
                type_group = losses_df.groupby('item_type')['total_loss'].sum().reset_index()
                prod_loss = type_group[type_group['item_type'] == 'product']['total_loss'].sum()
                mat_loss = type_group[type_group['item_type'] == 'material']['total_loss'].sum()
                total_items = losses_df['quantity'].sum()
                
                # 4. Generar la Interfaz (4 KPI Cards)
                losses_ui = html.Div(children=[
                    dbc.Row([
                        # KPI 1: Pérdida Total
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Pérdida Total", className="text-muted small text-uppercase fw-bold"),
                            html.H3(f"${total_losses:,.2f}", className="fw-bold text-danger")
                        ]), className="shadow-sm border-0 border-top border-4 border-danger h-100"), xs=12, md=3),
                        
                        # KPI 2: Distribución por Tipo
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Pérdida por Tipo", className="text-muted small text-uppercase fw-bold"),
                            html.P(f"Productos: ${prod_loss:,.2f}", className="mb-1 fw-bold small"),
                            html.P(f"Insumos: ${mat_loss:,.2f}", className="mb-0 fw-bold small"),
                        ]), className="shadow-sm border-0 h-100 d-flex flex-column justify-content-center"), xs=12, md=3),

                        # KPI 3: Gráfico de Distribución (Razón)
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Distribución por Razón", className="text-muted small text-uppercase fw-bold mb-0"),
                            dcc.Graph(figure=fig_reason_pie, config={'displayModeBar': False}, style={'height': '150px'})
                        ]), className="shadow-sm border-0 h-100 p-2"), xs=12, md=3),
                        
                        # KPI 4: Cantidad de Ítems
                        dbc.Col(dbc.Card(dbc.CardBody([
                            html.H6("Total Ítems Descartados", className="text-muted small text-uppercase fw-bold"),
                            html.H3(f"{total_items:g}", className="fw-bold text-dark")
                        ]), className="shadow-sm border-0 border-top border-4 border-dark h-100"), xs=12, md=3),

                    ], className="g-3 mb-4"),
                ])
            else:
                losses_ui = dbc.Alert("🎉 ¡No se registraron pérdidas de inventario en este período!", color="success")
                
            # ... [El resto de la función `update_finances_main` (sin cambios)] ...
            # 2. Agrupar Gastos Operacionales (Original)
            m_expenses = pd.Series(dtype=float)
            if not expenses_df.empty:
                expenses_df['expense_date'] = pd.to_datetime(expenses_df['expense_date'])
                expenses_df['M'] = expenses_df['expense_date'].dt.to_period('M')
                m_expenses = expenses_df.groupby('M')['amount'].sum()
            
            # 2b. Agrupar Pérdidas de Inventario (Mermas)
            m_losses = pd.Series(dtype=float)
            if not losses_df.empty:
                losses_df['loss_date'] = pd.to_datetime(losses_df['loss_date'])
                losses_df['M'] = losses_df['loss_date'].dt.to_period('M')
                m_losses = losses_df.groupby('M')['total_loss'].sum()
            
            # 2c. Combinar todas las deducciones (Gastos Operacionales + Mermas)
            # Utilizamos .add(fill_value=0) para sumar los valores con el mismo índice (mes)
            m_all_deductibles = m_expenses.add(m_losses, fill_value=0)


            # 3. Unificar
            all_months = sorted(list(set(m_sales.index) | set(m_all_deductibles.index)))
            x_axis = [str(m) for m in all_months]
            
            y_base_gray = []   # Barra Gris (Costos cubiertos o Deducibles)
            y_profit = []      # Barra Verde (Ganancia positiva)
            y_loss = []        # Barra Roja (Pérdida negativa, hacia abajo)
            custom_data = []   
            
            for m in all_months:
                s = m_sales.loc[m] if m in m_sales.index else pd.Series(dtype=float)
                gross_rev = s.get('total_amount', 0)
                disc = s.get('discount_amount', 0)
                cogs = s.get('cogs_total', 0)
                fees = s.get('fee_amount', 0)
                exp = m_expenses.loc[m] if m in m_expenses.index else 0
                
                total_deductibles = disc + cogs + fees + exp
                net_profit = gross_rev - total_deductibles
                
                tooltip_txt = (
                    f"<b>Mes: {m}</b><br>"
                    f"Ingresos: ${gross_rev:,.2f}<br>"
                    f"Total Egresos: ${total_deductibles:,.2f}<br>"
                    f"<b>{'GANANCIA' if net_profit >=0 else 'PÉRDIDA'}: ${net_profit:,.2f}</b>"
                )
                custom_data.append(tooltip_txt)

                if net_profit >= 0:
                    # CASO GANANCIA:
                    # Gris = Costos (Deducibles)
                    # Verde = Ganancia (Lo que sobra arriba)
                    y_base_gray.append(total_deductibles)
                    y_profit.append(net_profit)
                    y_loss.append(0)
                else:
                    # CASO PÉRDIDA:
                    # Gris = Ingresos (Todo el ingreso se fue en costos)
                    # Rojo (Negativo) = La diferencia que faltó (Pérdida real)
                    y_base_gray.append(gross_rev) 
                    y_profit.append(0)
                    y_loss.append(net_profit) # Valor negativo, irá hacia abajo

            # Trazado 1: Base Gris (Deducibles cubiertos)
            fig_month.add_trace(go.Bar(
                x=x_axis, y=y_base_gray, name='Gastos / Costos',
                marker_color='#adb5bd', # Gris
                hovertemplate='%{customdata}<extra></extra>', customdata=custom_data
            ))
            
            # Trazado 2: Ganancia (Verde - Arriba)
            fig_month.add_trace(go.Bar(
                x=x_axis, y=y_profit, name='Ganancia Neta',
                marker_color='#198754', # Verde
                text=[f"${x:,.0f}" if x>0 else "" for x in y_profit],
                textposition='auto',
                hovertemplate='%{customdata}<extra></extra>', customdata=custom_data
            ))
            
            # Trazado 3: Pérdida (Rojo - Abajo)
            fig_month.add_trace(go.Bar(
                x=x_axis, y=y_loss, name='Pérdida Neta',
                marker_color='#dc3545', # Rojo
                text=[f"-${abs(x):,.0f}" if x<0 else "" for x in y_loss],
                textposition='outside', # Para que se vea bien abajo de la barra
                hovertemplate='%{customdata}<extra></extra>', customdata=custom_data
            ))

            fig_month.update_layout(
                barmode='relative', # CLAVE: Permite apilar positivos arriba y negativos abajo
                title="Rentabilidad Real (Pérdidas hacia abajo)",
                yaxis_title="Monto ($)",
                # Dibujamos una línea en el 0 para separar ganancias de pérdidas claramente
                shapes=[dict(type='line', xref='paper', x0=0, x1=1, yref='y', y0=0, y1=0, line=dict(color='black', width=1))],
                legend=dict(orientation="h", yanchor="bottom", y=1.02, xanchor="right", x=1),
                **layout_style
            )
        else:
            fig_month = px.bar(title="Sin datos").update_layout(**layout_style)

        # Gastos
        if not expenses_df.empty:
            # 1. Agrupamos por Categoría y Concepto para asegurar consistencia
            sunburst_df = expenses_df.groupby(['categoria', 'concepto'])['amount'].sum().reset_index()

            # 2. Creamos el gráfico Sunburst
            fig_exp_pie = px.sunburst(
                sunburst_df,
                path=['categoria', 'concepto'], # Define la jerarquía
                values='amount',
                title="Distribución: Categoría > Concepto",
                color='categoria', # Opcional: colorea los segmentos por categoría
                color_discrete_sequence=px.colors.qualitative.Pastel
            )

            # 3. Estilizamos para que combine con el dashboard
            fig_exp_pie.update_layout(**layout_style)
            fig_exp_pie.update_traces(
                textinfo="label+percent entry",
                hovertemplate='<b>%{label}</b><br>Monto: $%{value:,.2f}<br>% del total: %{percentRoot:.1%}',
                marker=dict(
                    line=dict(color='#dedede', width=1.5) # Color gris oscuro y grosor de 1.5px
                )
            )

            # La tabla de detalle se mantiene igual para complementar el gráfico
            tbl_exp = expenses_df.groupby(['categoria', 'concepto'])['amount'].sum().reset_index().sort_values(by='amount', ascending=False)
            data_exp = tbl_exp.rename(columns={'categoria': 'Categoría', 'concepto': 'Concepto', 'amount': 'Monto'}).to_dict('records')
        else:
            # Fallback si no hay datos
            fig_exp_pie = px.sunburst(title="Sin gastos registrados").update_layout(**layout_style)
            data_exp = []

        return (
            kpi_gm, kpi_gross_info, 
            kpi_nm, kpi_net_info, 
            kpi_tk, 
            fig_water, pnl_data, product_perf_data, fig_month, fig_exp_pie, data_exp, see_all, losses_ui
        )






    # --- CALLBACK DE COMPARACIÓN (CORREGIDO) ---
    @app.callback(
        [Output('comparison-grid-container', 'children'),
         Output('top-products-a', 'figure'),
         Output('top-products-b', 'figure')],
        [Input('finances-sub-tabs', 'active_tab'),
         Input('comparison-date-picker-a', 'start_date'), Input('comparison-date-picker-a', 'end_date'),
         Input('comparison-date-picker-b', 'start_date'), Input('comparison-date-picker-b', 'end_date')]
    )
    def update_comparison(tab, s_a, e_a, s_b, e_b):
        if tab != 'sub-tab-comparison' or not all([s_a, e_a, s_b, e_b]): raise PreventUpdate
        
        uid = current_user.id
        dA = calculate_financials(s_a, e_a, uid)
        dB = calculate_financials(s_b, e_b, uid)
        
        # Helper para tarjetas
        def create_comparison_card(title, val_a, val_b, format_str, invert_logic=False):
            diff = val_b - val_a
            
            # 1. Lógica de beneficio
            if invert_logic: is_beneficial = diff <= 0
            else: is_beneficial = diff >= 0

            text_color = "success" if is_beneficial else "danger"
            
            # 2. Texto de porcentaje
            pct_str = "(=)"
            if val_a == 0 and val_b != 0: 
                pct_str = "(Nuevo)"
                text_color = "success" if not invert_logic else "danger"
            elif val_a != 0 and val_b == 0: 
                pct_str = "(▼ 100%)"
                text_color = "danger" if not invert_logic else "success"
            elif val_a != 0:
                pct = (diff / abs(val_a)) * 100
                symbol = "▲" if diff > 0 else "▼"
                pct_str = f"({symbol} {abs(pct):.1f}%)"

            # 3. Color Barra
            bar_color = "warning" if invert_logic else "success" 
            if title == "Ingresos Netos": bar_color = "primary"

            label_a = format_str.format(val_a)
            label_b = format_str.format(val_b)
            
            max_val = max(abs(val_a), abs(val_b))
            pct_a = (abs(val_a)/max_val*100) if max_val else 0
            pct_b = (abs(val_b)/max_val*100) if max_val else 0

            # CORRECCIÓN AQUÍ: width=12 para que llene su columna padre
            return dbc.Col(dbc.Card([
                dbc.CardHeader(title, className="fw-bold small text-uppercase bg-light py-2 text-center"),
                dbc.CardBody([
                    html.Div([html.Span("Período A", className="small text-muted"), html.Span(label_a, className="float-end small fw-bold text-muted")], className="mb-1"),
                    dbc.Progress(value=pct_a, color="secondary", style={"height": "4px"}, className="mb-3"),
                    html.Div([html.Span("Período B", className="small fw-bold"), html.Span(label_b, className="float-end small fw-bold")], className="mb-1"),
                    dbc.Progress(value=pct_b, color=bar_color, style={"height": "4px"}),
                    html.Div(html.Small(pct_str, className=f"text-{text_color} fw-bold d-block text-end mt-2"))
                ], className="p-3")
            ], className="shadow-sm border border-0 h-100"), width=12, className="mb-3")

        # --- CONSTRUCCIÓN DEL GRID DE 4 COLUMNAS ---
        col_style = {"xs": 12, "md": 6, "xl": 3}
        
        grid = dbc.Row([
            # 1. VOLUMEN
            dbc.Col([
                html.H6("VOLUMEN", className="text-center text-muted fw-bold mb-3 small border-bottom pb-2"),
                dbc.Row([
                    create_comparison_card("Ventas (#)", dA['num_sales'], dB['num_sales'], "{:,.0f}"),
                    create_comparison_card("Unidades", dA['unidades_vendidas'], dB['unidades_vendidas'], "{:,.0f}")
                ])
            ], **col_style),

            # 2. COSTOS
            dbc.Col([
                html.H6("COSTOS", className="text-center text-muted fw-bold mb-3 small border-bottom pb-2"),
                dbc.Row([
                    create_comparison_card("Costo Prod. (COGS)", dA['total_cogs'], dB['total_cogs'], "${:,.2f}", invert_logic=True),
                    create_comparison_card("Gastos Operativos", dA['total_expenses'], dB['total_expenses'], "${:,.2f}", invert_logic=True)
                ])
            ], **col_style),

            # 3. GANANCIAS
            dbc.Col([
                html.H6("GANANCIAS", className="text-center text-muted fw-bold mb-3 small border-bottom pb-2"),
                dbc.Row([
                    create_comparison_card("Ganancia Bruta", dA['gross_profit'], dB['gross_profit'], "${:,.2f}"),
                    create_comparison_card("Ganancia Neta", dA['net_profit'], dB['net_profit'], "${:,.2f}")
                ])
            ], **col_style),

            # 4. DEDUCCIONES
            dbc.Col([
                html.H6("DEDUCCIONES", className="text-center text-muted fw-bold mb-3 small border-bottom pb-2"),
                dbc.Row([
                    create_comparison_card("Descuentos", dA['total_discounts'], dB['total_discounts'], "${:,.2f}", invert_logic=True),
                    create_comparison_card("Comisiones (Fees)", dA['total_fees'], dB['total_fees'], "${:,.2f}", invert_logic=True)
                ])
            ], **col_style),
        ])

        # Gráficos de Productos
        def get_fig(df, title, color):
            layout = dict(paper_bgcolor='rgba(0,0,0,0)', plot_bgcolor='rgba(0,0,0,0)', margin=dict(l=20,r=20,t=40,b=20))
            if df.empty: return px.bar(title=title + " (Sin datos)").update_layout(**layout)
            
            top = df.groupby('name')['total_amount'].sum().nlargest(5).sort_values(ascending=True).reset_index()
            fig = px.bar(top, x='total_amount', y='name', orientation='h', text='total_amount', title=title)
            fig.update_layout(**layout, xaxis=dict(showgrid=False))
            fig.update_traces(marker_color=color, texttemplate='%{x:.2s}', textposition='outside')
            return fig

        fig_a = get_fig(dA['merged_df'], "Top Productos (A)", "#6c757d")
        fig_b = get_fig(dB['merged_df'], "Top Productos (B)", "#198754")

        return grid, fig_a, fig_b