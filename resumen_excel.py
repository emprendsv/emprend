# resumen_excel.py
import pandas as pd
import io
from datetime import date, timedelta
import dash_bootstrap_components as dbc
from dash import html, dcc, Input, Output, State, no_update

# Importar TODAS las funciones de base de datos necesarias
from database import (
    load_sales, load_expenses_detailed, load_products, load_categories,
    load_raw_materials, calculate_financials, get_orders, 
    get_clients, get_suppliers, get_channels
)

# Opciones de hojas disponibles
SHEET_OPTIONS = [
    {"label": "Estado de Resultados (SV)", "value": "resultados"},
    {"label": "Tendencia Mensual (P&L)", "value": "mensual"},
    {"label": "Detalle Transacciones", "value": "detalle"},
    {"label": "Historial Ventas", "value": "hist_ventas"},
    {"label": "Historial Gastos", "value": "hist_gastos"},
    {"label": "Historial Pedidos", "value": "hist_pedidos"},
    {"label": "Stock Productos", "value": "stock_prod"},
    {"label": "Stock Insumos", "value": "stock_mat"},
    {"label": "Análisis ABC", "value": "abc"},
    {"label": "Directorio Clientes", "value": "dir_clientes"},
    {"label": "Directorio Proveedores", "value": "dir_proveedores"},
    {"label": "Canales de Venta", "value": "dir_canales"},
]

# --- LAYOUT ---
def get_summary_layout():
    """Diseño de la pestaña para descargar el reporte Excel."""
    
    all_values = [opt["value"] for opt in SHEET_OPTIONS]

    return html.Div(className="p-2 p-md-4", children=[ 
        dbc.Row(justify="center", children=[
            dbc.Col(
                dbc.Card(className="shadow-sm", children=[
                    dbc.CardHeader(html.H3("Generar Reporte Gerencial", className="text-center m-0")),
                    dbc.CardBody([
                        html.P(
                            "Selecciona el periodo y las hojas deseadas para tu reporte.",
                            className="text-center text-muted mb-3 small"
                        ),
                        
                        # 1. FILTRO DE FECHAS
                        dbc.Row(justify="center", className="mb-3 g-2 align-items-center", children=[
                            dbc.Col(html.Label("Periodo Fiscal:", className="fw-bold small text-end pe-2 mb-0"), width="auto"),
                            dbc.Col(dcc.DatePickerRange(
                                    id='summary-date-picker',
                                    start_date=date.today().replace(day=1),
                                    end_date=date.today(),
                                    display_format='YYYY-MM-DD',
                                    className="compact-date-picker" 
                                ), width="auto"),
                            dbc.Col(dbc.Switch(
                                    id="summary-see-all-switch",
                                    label="Historial completo",
                                    value=False,
                                    className="fw-bold text-primary small ms-3 mb-0"
                                ), width="auto"),
                        ]),
                        
                        html.Hr(className="my-2"),

                        # 2. BOTÓN SELECCIONAR TODO
                        dbc.Row([
                            dbc.Col(html.Label("Hojas a incluir:", className="fw-bold small mb-0"), width=True, className="align-self-center"),
                            dbc.Col(
                                dbc.Button("Seleccionar / Deseleccionar Todo", 
                                           id="btn-summary-toggle-all", 
                                           color="primary", 
                                           outline=True,
                                           size="sm", 
                                           className="fw-bold"), 
                                width="auto"
                            )
                        ], className="mb-3"),
                        
                        # CHECKLIST
                        dbc.Checklist(
                            id="summary-sheet-selector",
                            options=SHEET_OPTIONS,
                            value=all_values,
                            switch=True,
                            style={
                                "display": "grid",
                                "gridTemplateColumns": "repeat(auto-fill, minmax(220px, 1fr))", 
                                "columnGap": "20px",
                                "rowGap": "10px",
                                "width": "100%"
                            },
                            className="mb-3 small"
                        ),
                        
                        html.Hr(className="my-2"),

                        # 3. BOTÓN DESCARGA
                        html.Div(
                            dcc.Loading(
                                dbc.Button(
                                    [html.I(className="fas fa-file-excel me-2"), "Descargar Excel"], 
                                    id="btn-download-summary-excel", 
                                    color="success", 
                                    size="lg",
                                    className="w-50 fw-bold shadow-sm"
                                ), type="circle"
                            ), className="text-center"
                        )
                    ])
                ]),
                xs=12, md=12, lg=11, xl=10
            )
        ])
    ])

# --- CALLBACKS ---
def register_callbacks(app):
    
    @app.callback(
        Output("summary-sheet-selector", "value"),
        Input("btn-summary-toggle-all", "n_clicks"),
        State("summary-sheet-selector", "value"),
        prevent_initial_call=True
    )
    def toggle_all_sheets(n, current_selection):
        if current_selection is None: current_selection = []
        all_vals = [opt["value"] for opt in SHEET_OPTIONS]
        
        if len(current_selection) == len(all_vals):
            return [] # Apagar todo
        else:
            return all_vals # Prender todo

# --- LÓGICA DE EXCEL ---

def create_estado_resultados_sv(writer, user_id, start_date=None, end_date=None):
    see_all_flag = False if (start_date and end_date) else True
    fin = calculate_financials(start_date, end_date, user_id, see_all=see_all_flag)
    periodo_txt = f"Del {start_date} al {end_date}" if (start_date and end_date) else "Histórico Completo"

    # Forzar recarga de financials para asegurar datos frescos si es necesario
    # (calculate_financials ya lo hace internamente)

    workbook = writer.book
    worksheet = workbook.add_worksheet('Estado de Resultados')
    writer.sheets['Estado de Resultados'] = worksheet

    fmt_title = workbook.add_format({'bold': True, 'font_size': 16, 'align': 'center'})
    fmt_subtitle = workbook.add_format({'bold': True, 'font_size': 12, 'align': 'center'})
    fmt_period = workbook.add_format({'italic': True, 'align': 'center'})
    fmt_header = workbook.add_format({'bold': True, 'bg_color': '#ECECEC', 'border': 1})
    fmt_money = workbook.add_format({'num_format': '_("$"* #,##0.00_);_("$"* (#,##0.00);_("$"* "-"??_);_(@_)'})
    fmt_money_bold = workbook.add_format({'num_format': '_("$"* #,##0.00_);_("$"* (#,##0.00);_("$"* "-"??_);_(@_)', 'bold': True, 'top': 1})

    worksheet.merge_range('A1:D1', "EMPREN-D - SISTEMA DE GESTIÓN", fmt_title)
    worksheet.merge_range('A2:D2', "ESTADO DE RESULTADOS", fmt_subtitle)
    worksheet.merge_range('A3:D3', periodo_txt, fmt_period)

    row = 6
    worksheet.write(row, 0, "INGRESOS", fmt_header); row += 1
    worksheet.write(row, 0, "Ventas Totales"); worksheet.write(row, 2, fin['total_revenue'], fmt_money); row += 1
    worksheet.write(row, 0, "(-) Descuentos"); worksheet.write(row, 2, fin['total_discounts'], fmt_money); row += 1
    worksheet.write(row, 0, "(=) VENTAS NETAS", workbook.add_format({'bold':True})); worksheet.write(row, 3, fin['net_revenue'], fmt_money_bold); row += 2

    worksheet.write(row, 0, "COSTOS", fmt_header); row += 1
    worksheet.write(row, 0, "(-) COGS"); worksheet.write(row, 3, fin['total_cogs'], fmt_money); row += 1
    worksheet.write(row, 0, "(=) UTILIDAD BRUTA", workbook.add_format({'bold':True})); worksheet.write(row, 3, fin['gross_profit'], fmt_money_bold); row += 2

    worksheet.write(row, 0, "GASTOS", fmt_header); row += 1
    worksheet.write(row, 0, "(-) Operativos"); worksheet.write(row, 2, fin['total_expenses'], fmt_money); row += 1
    worksheet.write(row, 0, "(-) Comisiones (Canales)"); worksheet.write(row, 2, fin['total_fees'], fmt_money); row += 1
    worksheet.write(row, 0, "(=) UTILIDAD NETA", workbook.add_format({'bold':True, 'bg_color':'#FFFFCC'})); worksheet.write(row, 3, fin['net_profit'], fmt_money_bold)
    worksheet.set_column('A:A', 40); worksheet.set_column('C:D', 15)

# --- GENERADOR PRINCIPAL ---

def generate_excel_summary(user_id, start_date=None, end_date=None, selected_sheets=None):
    if selected_sheets is None: selected_sheets = [opt["value"] for opt in SHEET_OPTIONS]

    # Cargar datos
    sales_df = load_sales(user_id, start_date, end_date)
    expenses_df = load_expenses_detailed(user_id, start_date, end_date)
    products_df = load_products(user_id)
    prod_cats_df = load_categories(user_id)
    # Insumos ya filtra inactivos por defecto en la función load_raw_materials(include_inactive=False)
    materials_df = load_raw_materials(user_id, include_inactive=False) 
    clients_df = get_clients(user_id)
    suppliers_df = get_suppliers(user_id)
    channels_df = get_channels(user_id)
    orders_df = get_orders(user_id)

    if start_date and end_date and not orders_df.empty:
        orders_df['order_date'] = pd.to_datetime(orders_df['order_date'])
        mask = (orders_df['order_date'] >= pd.to_datetime(start_date)) & (orders_df['order_date'] < pd.to_datetime(end_date) + timedelta(days=1))
        orders_df = orders_df.loc[mask]

    output = io.BytesIO()
    
    with pd.ExcelWriter(output, engine='xlsxwriter') as writer:
        
        if "resultados" in selected_sheets: create_estado_resultados_sv(writer, user_id, start_date, end_date)
        
        if "mensual" in selected_sheets:
            df_s = sales_df.copy(); df_e = expenses_df.copy()
            if not df_s.empty: df_s['M'] = df_s['sale_date'].dt.to_period('M')
            if not df_e.empty: df_e['M'] = df_e['expense_date'].dt.to_period('M')
            grp_s = df_s.groupby('M')[['total_amount', 'cogs_total', 'fee_amount', 'discount_amount']].sum() if not df_s.empty else pd.DataFrame()
            grp_e = df_e.groupby('M')['amount'].sum() if not df_e.empty else pd.Series()
            df = pd.DataFrame(index=sorted(list(set(grp_s.index) | set(grp_e.index))))
            df['Ingresos Brutos'] = grp_s['total_amount'] if 'total_amount' in grp_s else 0
            df['Descuentos'] = grp_s['discount_amount'] if 'discount_amount' in grp_s else 0
            df['Costo Ventas'] = grp_s['cogs_total'] if 'cogs_total' in grp_s else 0
            df['Gastos Op'] = grp_e
            df['Comisiones'] = grp_s['fee_amount'] if 'fee_amount' in grp_s else 0
            df.fillna(0, inplace=True)
            df['Utilidad Neta'] = (df['Ingresos Brutos'] - df['Descuentos']) - df['Costo Ventas'] - df['Gastos Op'] - df['Comisiones']
            df.index = [t.to_timestamp().date() for t in df.index]
            df.to_excel(writer, sheet_name='Tendencia Mensual')

        if "hist_ventas" in selected_sheets:
            if not sales_df.empty:
                cols_export = {
                    'sale_id': 'ID Interno', 'sale_date': 'Fecha', 'invoice_id': 'Nº Ticket',
                    'client_name': 'Cliente', 'channel_name': 'Canal de Venta', 'product_name': 'Producto',
                    'quantity': 'Cantidad', 'total_amount': 'Total Pagado ($)', 'cogs_total': 'Costo ($)',
                    'discount_amount': 'Descuento ($)', 'fee_amount': 'Comisión Canal ($)', 'notes': 'Notas'
                }
                for c in cols_export.keys():
                    if c not in sales_df.columns: sales_df[c] = None
                out_sales = sales_df[list(cols_export.keys())].rename(columns=cols_export)
                # Asegurar que la fecha se exporte sin milisegundos para limpieza
                out_sales['Fecha'] = pd.to_datetime(out_sales['Fecha']).dt.strftime('%Y-%m-%d %H:%M')
                out_sales.to_excel(writer, sheet_name='Historial Ventas', index=False)
            else:
                pd.DataFrame(columns=["Sin ventas"]).to_excel(writer, sheet_name='Historial Ventas')

        if "hist_gastos" in selected_sheets:
            if not expenses_df.empty:
                cols_export = {'expense_id': 'ID Gasto', 'expense_date': 'Fecha', 'categoria': 'Categoría', 'concepto': 'Concepto', 'amount': 'Monto ($)'}
                for c in cols_export.keys(): 
                    if c not in expenses_df.columns: expenses_df[c] = None
                out_exp = expenses_df[list(cols_export.keys())].rename(columns=cols_export)
                out_exp['Fecha'] = pd.to_datetime(out_exp['Fecha']).dt.strftime('%Y-%m-%d')
                out_exp.to_excel(writer, sheet_name='Historial Gastos', index=False)
            else:
                pd.DataFrame(columns=["Sin gastos"]).to_excel(writer, sheet_name='Historial Gastos')

        if "hist_pedidos" in selected_sheets:
            if not orders_df.empty:
                cols_ped = {'order_id': 'ID Pedido', 'order_date': 'Fecha Entrega', 'customer_name': 'Cliente', 'product_name': 'Producto', 'quantity': 'Cantidad', 'price': 'Precio Unitario', 'extra_charge': 'Cargo Extra', 'status': 'Estado', 'notes': 'Notas'}
                valid_cols = [c for c in cols_ped.keys() if c in orders_df.columns]
                out_ord = orders_df[valid_cols].rename(columns=cols_ped)
                out_ord.to_excel(writer, sheet_name='Historial Pedidos', index=False)
            else:
                pd.DataFrame(columns=["Sin pedidos"]).to_excel(writer, sheet_name='Historial Pedidos')

        if "detalle" in selected_sheets:
            v = sales_df.copy()
            v = v.rename(columns={'sale_date': 'Fecha', 'product_name': 'Detalle', 'quantity': 'Cant', 'total_amount': 'Ingreso', 'cogs_total': 'Costo', 'client_name': 'Cliente', 'channel_name': 'Canal'})
            v['Tipo'] = 'Venta'; v['Gasto'] = 0
            if 'Detalle' not in v.columns: v['Detalle'] = 'Venta'
            
            g = expenses_df.copy()
            g['Detalle'] = g['categoria'].fillna('') + ' - ' + g['concepto'].fillna('')
            g = g.rename(columns={'expense_date': 'Fecha', 'amount': 'Gasto'})
            g['Tipo'] = 'Gasto'; g['Cant'] = 0; g['Ingreso'] = 0; g['Costo'] = 0; g['Cliente'] = ''; g['Canal'] = ''
            
            cols = ['Fecha', 'Tipo', 'Cliente', 'Canal', 'Detalle', 'Cant', 'Ingreso', 'Costo', 'Gasto']
            for c in cols:
                if c not in v.columns: v[c] = '' if c in ['Cliente', 'Canal'] else 0
                if c not in g.columns: g[c] = '' if c in ['Cliente', 'Canal'] else 0
            
            full = pd.concat([v[cols], g[cols]], ignore_index=True)
            if not full.empty:
                full['Fecha'] = pd.to_datetime(full['Fecha'])
                full.sort_values('Fecha', inplace=True)
                full['Fecha'] = full['Fecha'].dt.strftime('%Y-%m-%d')
                full.to_excel(writer, sheet_name='Detalle Transacciones', index=False)

        if "stock_prod" in selected_sheets:
            if not products_df.empty:
                # --- CORRECCIÓN: FILTRAR SOLO ACTIVOS PARA EL REPORTE DE STOCK ---
                # Si la columna is_active existe, filtramos. Si no, mostramos todo.
                stock_df = products_df[products_df['is_active'] == True].copy() if 'is_active' in products_df.columns else products_df.copy()
                
                if not stock_df.empty:
                    s = pd.merge(stock_df, prod_cats_df, on='category_id', how='left')
                    s['Valor Inventario'] = s['cost'] * s['stock']
                    cols_prod = {'product_id': 'ID', 'name_x': 'Producto', 'name_y': 'Categoría', 'description': 'Descripción', 'stock': 'Stock Actual', 'alert_threshold': 'Min. Alerta', 'cost': 'Costo Unit', 'price': 'Precio Venta', 'Valor Inventario': 'Valor Total ($)'}
                    existing_cols = [c for c in cols_prod.keys() if c in s.columns]
                    s[existing_cols].rename(columns=cols_prod).to_excel(writer, sheet_name='Stock Productos', index=False)
                else:
                    pd.DataFrame(columns=["Sin productos activos"]).to_excel(writer, sheet_name='Stock Productos')
            else:
                pd.DataFrame(columns=["Sin productos"]).to_excel(writer, sheet_name='Stock Productos')

        if "stock_mat" in selected_sheets:
            if not materials_df.empty:
                m = materials_df.copy()
                m['Valor Total'] = m['current_stock'] * m['average_cost']
                
                cols_mat = {
                    'material_id': 'ID', 
                    'name': 'Insumo', 
                    'supplier_name': 'Proveedor',
                    'unit_measure': 'Unidad', 
                    'current_stock': 'Stock', 
                    'alert_threshold': 'Min. Alerta', 
                    'average_cost': 'Costo Promedio', 
                    'Valor Total': 'Valor Total ($)'
                }
                existing_cols = [c for c in cols_mat.keys() if c in m.columns]
                m[existing_cols].rename(columns=cols_mat).to_excel(writer, sheet_name='Stock Insumos', index=False)

        if "abc" in selected_sheets:
            if not sales_df.empty:
                sales_summary = sales_df.groupby('product_id')['total_amount'].sum().reset_index()
                # Aquí dejamos todos los productos (activos e inactivos) para que el histórico ABC sea real
                sales_summary = pd.merge(sales_summary, products_df[['product_id', 'name']], on='product_id', how='left')
                sales_summary = sales_summary.sort_values(by='total_amount', ascending=False)
                total = sales_summary['total_amount'].sum()
                if total > 0:
                    sales_summary['cumulative_percentage'] = (sales_summary['total_amount'].cumsum() / total) * 100
                    def classify(p): return 'A' if p <= 80 else 'B' if p <= 95 else 'C'
                    sales_summary['Clasificación ABC'] = sales_summary['cumulative_percentage'].apply(classify)
                    sales_summary[['name', 'total_amount', 'cumulative_percentage', 'Clasificación ABC']].rename(columns={'name': 'Producto', 'total_amount': 'Ingresos'}).to_excel(writer, sheet_name='Análisis ABC', index=False)

        if "dir_clientes" in selected_sheets:
            if not clients_df.empty: clients_df.rename(columns={'client_id': 'ID', 'name':'Nombre', 'phone':'Teléfono', 'email':'Email', 'instagram_user':'Instagram', 'notes':'Notas'}).to_excel(writer, sheet_name='Clientes', index=False)
        
        if "dir_proveedores" in selected_sheets:
            if not suppliers_df.empty: suppliers_df.rename(columns={'supplier_id':'ID', 'name':'Empresa', 'contact_name':'Contacto', 'phone':'Teléfono', 'notes':'Notas'}).to_excel(writer, sheet_name='Proveedores', index=False)
        
        if "dir_canales" in selected_sheets:
            if not channels_df.empty: channels_df.rename(columns={'channel_id':'ID', 'name':'Canal', 'commission_percent':'Comisión Variable', 'commission_fixed':'Comisión Fija'}).to_excel(writer, sheet_name='Canales', index=False)

    output.seek(0)
    return output



# --- En resumen_excel.py ---

def generate_sales_template():
    """Genera la plantilla para importación de ventas incluyendo SKU."""
    output = io.BytesIO()
    with pd.ExcelWriter(output, engine='xlsxwriter') as writer:
        # Añadimos 'sku' a las columnas. Ahora nombre y categoria son opcionales si hay SKU.
        cols = ['sku', 'categoria', 'nombre', 'cantidad', 'fecha', 'cliente', 'canal', 'descuento', 'comision', 'notas']
        pd.DataFrame(columns=cols).to_excel(writer, sheet_name='Plantilla', index=False)
        
        example_data = [{
            'sku': 'ART-001', 
            'categoria': 'Postres', 
            'nombre': 'Caja de Trufas', 
            'cantidad': 5, 
            'fecha': '2024-01-15', 
            'cliente': 'Ana Garcia', 
            'canal': 'Facebook', 
            'descuento': 2.00, 
            'comision': 1.50, 
            'notas': 'Venta por SKU'
        }]
        pd.DataFrame(example_data).to_excel(writer, sheet_name='Ejemplo', index=False)
    output.seek(0)
    return output

def generate_expenses_template():
    """Genera la plantilla para importación de gastos."""
    output = io.BytesIO()
    with pd.ExcelWriter(output, engine='xlsxwriter') as writer:
        # Hoja 1: Plantilla
        cols = ['Categoria', 'Concepto', 'Monto', 'Fecha']
        pd.DataFrame(columns=cols).to_excel(writer, sheet_name='Plantilla', index=False)
        
        # Hoja 2: Ejemplo
        example_data = [{
            'Categoria': 'Marketing', 'Concepto': 'Pauta Instagram', 
            'Monto': 50.00, 'Fecha': '2024-01-20'
        }]
        pd.DataFrame(example_data).to_excel(writer, sheet_name='Ejemplo', index=False)
    output.seek(0)
    return output
