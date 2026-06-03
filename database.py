# database.py
import pandas as pd
from sqlalchemy import create_engine, text, QueuePool
from datetime import datetime, timedelta, date 
import os
from dotenv import load_dotenv  # <--- AGREGAR ESTO

# 1. CARGA AUTOMÁTICA DEL ARCHIVO .ENV
# override=True fuerza a recargar el archivo por si la terminal tiene basura vieja
load_dotenv(override=True)

# 2. LEER URL
DATABASE_URL = os.environ.get('DATABASE_URL')

# Validación de seguridad
if not DATABASE_URL or "PEGAR_AQUI" in DATABASE_URL:
    raise ValueError("ERROR: No se pudo leer la DATABASE_URL del archivo .env")

# 3. CORRECCIONES AUTOMÁTICAS
# Quitar espacios
DATABASE_URL = DATABASE_URL.strip()

# Corregir protocolo para SQLAlchemy
if DATABASE_URL.startswith("postgres://"):
    DATABASE_URL = DATABASE_URL.replace("postgres://", "postgresql://", 1)

# Forzar SSL para Render
if "sslmode" not in DATABASE_URL:
    separator = "&" if "?" in DATABASE_URL else "?"
    DATABASE_URL += f"{separator}sslmode=require"

# --- MOTOR BLINDADO (KEEPALIVE) ---
connect_args = {
    "keepalives": 1,
    "keepalives_idle": 30,
    "keepalives_interval": 10,
    "keepalives_count": 5,
    "connect_timeout": 10 
}

engine = create_engine(
    DATABASE_URL,
    connect_args=connect_args,
    poolclass=QueuePool,
    pool_size=2,          
    max_overflow=3,
    pool_timeout=30,      
    pool_recycle=60,      
    pool_pre_ping=True    
)
# --- FUNCIONES DE CARGA ---
def load_products(user_id):
    """Carga todos los productos (activos e inactivos) para un usuario."""
    query = text("SELECT * FROM products WHERE user_id = :user_id")
    # parse_dates informa a Pandas sobre columnas de fecha/hora si existen (aunque no hay en products)
    return pd.read_sql(query, engine, params={"user_id": int(user_id)})

def load_categories(user_id):
    """Carga todas las categorías de productos (activas e inactivas) para un usuario."""
    query = text("SELECT * FROM categories WHERE user_id = :user_id")
    return pd.read_sql(query, engine, params={"user_id": int(user_id)})

def load_expense_categories(user_id):
    """Carga todas las categorías de gastos (activas e inactivas) para un usuario."""
    query = text("SELECT * FROM expense_categories WHERE user_id = :user_id")
    return pd.read_sql(query, engine, params={"user_id": int(user_id)})


def load_expenses(user_id, start_date=None, end_date=None):
    """Carga gastos para un usuario, opcionalmente filtrados por fecha."""
    params = {"user_id": int(user_id)}
    sql = "SELECT * FROM expenses WHERE user_id = :user_id"
    if start_date and end_date:
        # Filtra entre start_date (inclusive) y el día SIGUIENTE a end_date (exclusivo)
        sql += " AND expense_date >= :start_date AND expense_date < :end_date_plus_one"
        params["start_date"] = start_date
        try:
            # Asegura que end_date sea un objeto fecha/hora antes de sumar
            end_date_dt = pd.to_datetime(end_date).normalize() # Normalizar a medianoche
            params["end_date_plus_one"] = end_date_dt + timedelta(days=1)
        except (TypeError, ValueError):
             print(f"Advertencia: Formato inválido de end_date '{end_date}' en load_expenses. Cargando todos los gastos.")
             sql = "SELECT * FROM expenses WHERE user_id = :user_id" # Fallback
             params = {"user_id": int(user_id)}

    query = text(sql)
    # Informar a Pandas que 'expense_date' es fecha/hora
    return pd.read_sql(query, engine, params=params, parse_dates=['expense_date'])


# --- FUNCIONES DE ACTUALIZACIÓN Y BORRADO ---
def update_stock(product_id, new_stock, user_id):
    with engine.connect() as connection:
        query = text("UPDATE products SET stock = :stock WHERE product_id = :product_id AND user_id = :user_id")
        connection.execute(query, {"stock": int(new_stock), "product_id": int(product_id), "user_id": int(user_id)})
        connection.commit()

# EN database.py: REEMPLAZA esta función

# --- EN database.py ---

def migrate_products_sku():
    """Agrega la columna sku a la tabla products si no existe."""
    sql = "ALTER TABLE products ADD COLUMN IF NOT EXISTS sku TEXT;"
    try:
        with engine.connect() as conn:
            with conn.begin():
                conn.execute(text(sql))
    except Exception as e:
        print(f"Nota migración SKU: {e}")

# Ejecutar migración al importar el archivo
try:
    migrate_products_sku()
except:
    pass

# --- ACTUALIZA LA FUNCIÓN update_product ---
def update_product(connection, product_id, data, user_id):
    """Actualiza un producto incluyendo el SKU."""
    query = text("""
        UPDATE products SET name = :name, description = :description, category_id = :category_id,
        price = :price, cost = :cost, stock = :stock, alert_threshold = :alert_threshold, sku = :sku
        WHERE product_id = :product_id AND user_id = :user_id
    """)
    # Asegúrate de pasar 'sku' en el diccionario data
    data['product_id'] = int(product_id)
    data['user_id'] = int(user_id)
    connection.execute(query, data)

def delete_product(product_id, user_id):
    """Borrado suave de producto."""
    with engine.connect() as connection:
        query = text("UPDATE products SET is_active = FALSE WHERE product_id = :product_id AND user_id = :user_id")
        connection.execute(query, {"product_id": int(product_id), "user_id": int(user_id)})
        connection.commit()

def update_category(category_id, data, user_id):
    with engine.connect() as connection:
        query = text("UPDATE categories SET name = :name WHERE category_id = :category_id AND user_id = :user_id")
        data['category_id'] = int(category_id)
        data['user_id'] = int(user_id)
        connection.execute(query, data)
        connection.commit()

def delete_category(category_id, user_id):
    """Borrado suave de categoría de producto."""
    with engine.connect() as connection:
        # Desvincular productos de esta categoría
        update_products_query = text("UPDATE products SET category_id = NULL WHERE category_id = :category_id AND user_id = :user_id")
        connection.execute(update_products_query, {"category_id": int(category_id), "user_id": int(user_id)})
        # Marcar categoría como inactiva
        query = text("UPDATE categories SET is_active = FALSE WHERE category_id = :category_id AND user_id = :user_id")
        connection.execute(query, {"category_id": int(category_id), "user_id": int(user_id)})
        connection.commit()

def update_sale(sale_id, data, user_id):
    with engine.connect() as connection:
        # Asegurarse que la fecha esté en formato correcto para TIMESTAMP
        if 'sale_date' in data:
            if isinstance(data['sale_date'], str):
                 data['sale_date'] = pd.to_datetime(data['sale_date']).to_pydatetime()
            elif isinstance(data['sale_date'], date) and not isinstance(data['sale_date'], datetime):
                 data['sale_date'] = datetime.combine(data['sale_date'], datetime.min.time())

        query = text("""
            UPDATE sales SET product_id = :product_id, quantity = :quantity,
            total_amount = :total_amount, sale_date = :sale_date, cogs_total = :cogs_total
            WHERE sale_id = :sale_id AND user_id = :user_id
        """)
        # Asegurarse que los valores numéricos sean correctos
        data['total_amount'] = float(data.get('total_amount', 0))
        data['cogs_total'] = float(data.get('cogs_total', 0))
        data['quantity'] = int(data.get('quantity', 0))
        data['product_id'] = data.get('product_id') # Puede ser None si se eliminó
        data['sale_id'] = int(sale_id)
        data['user_id'] = int(user_id)
        connection.execute(query, data)
        connection.commit()

def delete_sale(sale_id, user_id):
    """Elimina permanentemente un registro de venta."""
    with engine.connect() as connection:
        query = text("DELETE FROM sales WHERE sale_id = :sale_id AND user_id = :user_id")
        connection.execute(query, {"sale_id": int(sale_id), "user_id": int(user_id)})
        connection.commit()

def update_expense(expense_id, data, user_id):
     with engine.connect() as connection:
        # Asegurarse que la fecha esté en formato correcto para TIMESTAMP
        if 'expense_date' in data:
             if isinstance(data['expense_date'], str):
                  data['expense_date'] = pd.to_datetime(data['expense_date']).to_pydatetime()
             elif isinstance(data['expense_date'], date) and not isinstance(data['expense_date'], datetime):
                  data['expense_date'] = datetime.combine(data['expense_date'], datetime.min.time())

        query = text("""
            UPDATE expenses SET expense_category_id = :expense_category_id, amount = :amount, expense_date = :expense_date
            WHERE expense_id = :expense_id AND user_id = :user_id
        """)
        # Asegurarse que los valores numéricos sean correctos
        data['amount'] = float(data.get('amount', 0))
        data['expense_category_id'] = data.get('expense_category_id') # Puede ser None
        data['expense_id'] = int(expense_id)
        data['user_id'] = int(user_id)
        connection.execute(query, data)
        connection.commit()

def delete_expense(expense_id, user_id):
    """Elimina permanentemente un registro de gasto."""
    with engine.connect() as connection:
        query = text("DELETE FROM expenses WHERE expense_id = :expense_id AND user_id = :user_id")
        connection.execute(query, {"expense_id": int(expense_id), "user_id": int(user_id)})
        connection.commit()

def update_expense_category(category_id, data, user_id):
     with engine.connect() as connection:
        query = text("UPDATE expense_categories SET name = :name WHERE expense_category_id = :category_id AND user_id = :user_id")
        data['category_id'] = int(category_id)
        data['user_id'] = int(user_id)
        connection.execute(query, data)
        connection.commit()

def delete_expense_category(category_id, user_id):
    """Borrado suave de categoría de gasto."""
    with engine.connect() as connection:
        # Desvincular gastos de esta categoría
        update_expenses_query = text("UPDATE expenses SET expense_category_id = NULL WHERE expense_category_id = :category_id AND user_id = :user_id")
        connection.execute(update_expenses_query, {"category_id": int(category_id), "user_id": int(user_id)})
        # Marcar categoría como inactiva
        query = text("UPDATE expense_categories SET is_active = FALSE WHERE expense_category_id = :category_id AND user_id = :user_id")
        connection.execute(query, {"category_id": int(category_id), "user_id": int(user_id)})
        connection.commit()

def update_user_password(user_id, new_password_hash):
    """Actualiza la contraseña y marca que ya no necesita cambio forzado."""
    with engine.connect() as connection:
        query = text("""
            UPDATE users SET password = :password, must_change_password = FALSE
            WHERE id = :user_id
        """)
        connection.execute(query, {"password": new_password_hash, "user_id": int(user_id)})
        connection.commit()

# --- FUNCIONES PARA DROPDOWNS ---
# --- BUSCA Y REEMPLAZA ESTA FUNCIÓN EN database.py ---

# --- BUSCA Y REEMPLAZA ESTA FUNCIÓN EN database.py ---

def get_product_options(user_id):
    """Obtiene productos con stock > 0 y precio para el cálculo."""
    try:
        query = text("""
            SELECT product_id as value, 
                   name || ' (Stock: ' || stock || ')' as label,
                   price 
            FROM products 
            WHERE user_id = :user_id AND is_active = TRUE AND stock > 0
            ORDER BY name
        """)
        df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
        
        if not df.empty:
            # Aseguramos que el precio sea float y el ID sea int para el frontend
            df['price'] = pd.to_numeric(df['price'], errors='coerce').fillna(0).astype(float)
            df['value'] = df['value'].astype(int)
            
        return df.to_dict('records')
    except Exception as e:
        print(f"Error en get_product_options: {e}")
        return []
    

def get_category_options(user_id):
    """Obtiene categorías de producto activas para dropdowns."""
    try:
        query = text("SELECT category_id as value, name as label FROM categories WHERE user_id = :user_id AND is_active = TRUE ORDER BY name")
        categories_df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
        return categories_df.to_dict('records')
    except Exception as e:
        print(f"Error en get_category_options: {e}")
        return []

def get_expense_category_options(user_id):
    """Obtiene categorías de gasto activas para dropdowns."""
    try:
        query = text("SELECT expense_category_id as value, name as label FROM expense_categories WHERE user_id = :user_id AND is_active = TRUE ORDER BY name")
        expense_cat_df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
        return expense_cat_df.to_dict('records')
    except Exception as e:
        print(f"Error en get_expense_category_options: {e}")
        return []
# 2. ACTUALIZA LOAD_SALES PARA TRAER NOMBRES (JOINS)
def load_sales(user_id, start_date=None, end_date=None):
    """Carga ventas con JOINS para obtener nombres de productos, clientes y canales."""
    params = {"user_id": int(user_id)}
    
    # Query base con JOINS
    sql = """
        SELECT 
            s.*, 
            p.name as product_name, 
            c.name as client_name, 
            ch.name as channel_name
        FROM sales s
        LEFT JOIN products p ON s.product_id = p.product_id
        LEFT JOIN clients c ON s.client_id = c.client_id
        LEFT JOIN channels ch ON s.channel_id = ch.channel_id
        WHERE s.user_id = :user_id
    """

    if start_date and end_date:
        # Usamos ::date para ignorar la hora y AT TIME ZONE para ajustar a El Salvador
        sql += """ 
            AND (s.sale_date AT TIME ZONE 'UTC' AT TIME ZONE 'CST')::date 
            BETWEEN :start_date AND :end_date
        """
        params["start_date"] = start_date
        params["end_date"] = end_date

    query = text(sql)
    return pd.read_sql(query, engine, params=params, parse_dates=['sale_date'])


# ### FUNCIONES DE ADMINISTRACIÓN ###
def record_first_login(user_id):
    """Registra la fecha y hora del primer login de un usuario."""
    with engine.connect() as connection:
        query = text("UPDATE users SET first_login = NOW() WHERE id = :user_id AND first_login IS NULL")
        connection.execute(query, {"user_id": int(user_id)})
        connection.commit()

def set_user_block_status(user_id, is_blocked):
    """Bloquea o desbloquea un usuario y registra la fecha del cambio."""
    with engine.connect() as connection:
        query = text("""
            UPDATE users
            SET is_blocked = :status, last_block_change = NOW()
            WHERE id = :user_id
        """)
        connection.execute(query, {"status": is_blocked, "user_id": int(user_id)})
        connection.commit()

def reset_user_password(user_id, new_hashed_password):
    """Resetea la contraseña de un usuario y lo fuerza a cambiarla."""
    with engine.connect() as connection:
        query = text("UPDATE users SET password = :password, must_change_password = TRUE WHERE id = :user_id")
        connection.execute(query, {"password": new_hashed_password, "user_id": int(user_id)})
        connection.commit()

# En database.py

def delete_user(user_id):
    """
    Elimina permanentemente un usuario y TODOS sus datos asociados en todas las tablas.
    Realiza una limpieza manual para asegurar que no quede info fantasma.
    """
    uid = int(user_id)
    
    # Lista de tablas que tienen columna 'user_id' y datos del usuario
    # El orden es importante: primero las que dependen de otras (ej: sales depende de products)
    tables_to_clean = [
        "sales", "orders", "product_materials", "material_purchases", 
        "expenses", "expense_concepts", "expense_categories", 
        "consignment_stock", # <--- AGREGAR ESTA
        "inventory_losses",  # <--- AGREGAR ESTA
        "loss_reasons",      # <--- AGREGAR ESTA
        "products", "categories", "raw_materials", "clients", "suppliers", "channels"
    ]

    try:
        with engine.connect() as connection:
            with connection.begin(): # Inicia transacción única
                
                # 1. Borrar datos de todas las tablas satélite
                for table in tables_to_clean:
                    # Usamos SQL dinámico seguro (el nombre de la tabla es interno, no input de usuario)
                    sql = text(f"DELETE FROM {table} WHERE user_id = :uid")
                    connection.execute(sql, {"uid": uid})
                
                # 2. Finalmente, borrar al usuario
                connection.execute(text("DELETE FROM users WHERE id = :uid"), {"uid": uid})
                
        print(f"Usuario {uid} y todos sus datos han sido eliminados correctamente.")
        return True
        
    except Exception as e:
        print(f"Error crítico al eliminar usuario {uid}: {e}")
        raise e # Re-lanzar el error para que la interfaz lo note
    

def extend_subscription(user_id, new_end_date):
    """Actualiza la fecha de fin de suscripción para un usuario (puede ser None)."""
    with engine.connect() as connection:
        query = text("UPDATE users SET subscription_end_date = :end_date WHERE id = :user_id")
        # Pasar None directamente si new_end_date es None
        connection.execute(query, {"end_date": new_end_date, "user_id": int(user_id)})
        connection.commit()


# --- FUNCIONES DE REACTIVACIÓN ---
def reactivate_product_category(category_id, user_id):
    """Reactiva una categoría de producto."""
    with engine.connect() as connection:
        query = text("UPDATE categories SET is_active = TRUE WHERE category_id = :category_id AND user_id = :user_id")
        connection.execute(query, {"category_id": int(category_id), "user_id": int(user_id)})
        connection.commit()

def reactivate_expense_category(category_id, user_id):
    """Reactiva una categoría de gasto."""
    with engine.connect() as connection:
        query = text("UPDATE expense_categories SET is_active = TRUE WHERE expense_category_id = :category_id AND user_id = :user_id")
        connection.execute(query, {"category_id": int(category_id), "user_id": int(user_id)})
        connection.commit()

# --- FUNCIÓN ATÓMICA PARA STOCK ---
def attempt_stock_deduction(product_id, quantity, user_id):
    """Intenta deducir stock de forma atómica. Devuelve True si tuvo éxito."""
    with engine.connect() as connection:
        with connection.begin(): # Usar transacción explícita
            query = text("""
                UPDATE products
                SET stock = stock - :quantity
                WHERE product_id = :product_id
                  AND user_id = :user_id
                  AND stock >= :quantity
            """)
            result = connection.execute(query, {
                "quantity": int(quantity),
                "product_id": int(product_id),
                "user_id": int(user_id)
            })
            # El commit es automático al salir del 'with connection.begin()' si no hay error
            return result.rowcount == 1 # True si 1 fila fue afectada (éxito)

# --- En database.py ---

def migrate_orders_payment_info():
    """Agrega columnas de pago a la tabla de pedidos."""
    queries = [
        "ALTER TABLE orders ADD COLUMN IF NOT EXISTS payment_method TEXT DEFAULT 'Efectivo'",
        "ALTER TABLE orders ADD COLUMN IF NOT EXISTS cash_received NUMERIC DEFAULT 0",
    ]
    try:
        with engine.connect() as conn:
            with conn.begin():
                for q in queries:
                    conn.execute(text(q))
    except Exception as e:
        print(f"Nota migración pedidos: {e}")

# Ejecutar al final del archivo
try: migrate_orders_payment_info()
except: pass

# --- NUEVAS FUNCIONES DE CARGA DE MATERIA PRIMA ---
# database.py
# ... (existing imports and functions) ...

# --- NUEVAS FUNCIONES CRUD PARA MATERIA PRIMA ---

# --- NUEVAS FUNCIONES DE CARGA DE MATERIA PRIMA ---
# --- NUEVAS FUNCIONES DE CARGA DE MATERIA PRIMA ---

def get_raw_material_options(user_id):
    """Obtiene materias primas activas con su stock visible en el nombre."""
    try:
        # CAMBIO: Concatenamos el stock y unidad al nombre
        query = text("""
            SELECT material_id as value, 
                   name || ' (Stock: ' || TRIM(TO_CHAR(current_stock, '999999.99')) || ' ' || unit_measure || ')' as label
            FROM raw_materials
            WHERE user_id = :user_id AND is_active = TRUE
            ORDER BY name
        """)
        materials_df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
        return materials_df.to_dict('records')
    except Exception as e:
        print(f"Error en get_raw_material_options: {e}")
        return []

# --- NUEVAS FUNCIONES DE ACTUALIZACIÓN DE MATERIA PRIMA ---

def add_material_purchase(data, user_id):
    """Registra una compra de materia prima y actualiza stock/costo promedio."""
    user_id = int(user_id)
    material_id = int(data['material_id'])
    quantity_purchased = float(data['quantity_purchased'])
    total_cost = float(data['total_cost'])
    purchase_date = data['purchase_date'] # Debe ser datetime

    if quantity_purchased <= 0 or total_cost < 0:
        return False, "Cantidad comprada debe ser positiva y costo total no puede ser negativo."

    cost_per_unit_purchased = total_cost / quantity_purchased if quantity_purchased > 0 else 0

    try:
        with engine.connect() as connection:
            with connection.begin(): # Usar transacción
                # 1. Obtener stock y costo promedio actual (bloquear fila)
                get_material_query = text("""
                    SELECT current_stock, average_cost FROM raw_materials
                    WHERE material_id = :material_id AND user_id = :user_id FOR UPDATE
                """)
                current_material = connection.execute(
                    get_material_query,
                    {"material_id": material_id, "user_id": user_id}
                ).fetchone()

                if not current_material:
                    raise ValueError(f"No se encontró el insumo con ID {material_id}.")

                current_stock = float(current_material[0])
                current_average_cost = float(current_material[1])

                # 2. Calcular nuevo stock y nuevo costo promedio ponderado
                new_stock = current_stock + quantity_purchased
                if new_stock > 0:
                    new_average_cost = ((current_stock * current_average_cost) + total_cost) / new_stock
                else:
                    new_average_cost = cost_per_unit_purchased

                # 3. Actualizar stock y costo promedio en raw_materials
                update_material_query = text("""
                    UPDATE raw_materials
                    SET current_stock = :new_stock, average_cost = :new_average_cost
                    WHERE material_id = :material_id AND user_id = :user_id
                """)
                connection.execute(update_material_query, {
                    "new_stock": new_stock,
                    "new_average_cost": new_average_cost,
                    "material_id": material_id,
                    "user_id": user_id
                })

                # 4. Insertar el registro de la compra
                insert_purchase_query = text("""
                    INSERT INTO material_purchases
                    (material_id, quantity_purchased, total_cost, purchase_date, supplier, notes, user_id)
                    VALUES
                    (:material_id, :quantity_purchased, :total_cost, :purchase_date, :supplier, :notes, :user_id)
                """)
                connection.execute(insert_purchase_query, {
                    "material_id": material_id,
                    "quantity_purchased": quantity_purchased,
                    "total_cost": total_cost,
                    "purchase_date": purchase_date,
                    "supplier": data.get('supplier'),
                    "notes": data.get('notes'),
                    "user_id": user_id
                })
                # Commit automático

            return True, "Compra registrada y stock actualizado exitosamente."

    except ValueError as ve:
         print(f"Error en add_material_purchase: {ve}")
         return False, str(ve)
    except Exception as e:
        print(f"Error general en add_material_purchase: {e}")
        return False, "Error al registrar la compra en la base de datos."

# EN database.py: REEMPLAZA LA FUNCIÓN COMPLETA

# EN database.py: REEMPLAZA LA FUNCIÓN COMPLETA

def delete_raw_material(material_id, user_id):
    """Borrado suave de materia prima."""
    with engine.connect() as connection:
        query = text("UPDATE raw_materials SET is_active = FALSE WHERE material_id = :material_id AND user_id = :user_id")
        connection.execute(query, {"material_id": int(material_id), "user_id": int(user_id)})
        connection.commit()

def reactivate_raw_material(material_id, user_id):
    """Reactiva una materia prima marcada como inactiva."""
    with engine.connect() as connection:
        query = text("UPDATE raw_materials SET is_active = TRUE WHERE material_id = :material_id AND user_id = :user_id")
        connection.execute(query, {"material_id": int(material_id), "user_id": int(user_id)})
        connection.commit()

# database.py
# ... (importaciones y código existente) ...

# --- NUEVAS FUNCIONES: VINCULACIÓN PRODUCTOS <-> MATERIALES ---
# database.py
# ... (importaciones y código existente) ...

# --- NUEVAS FUNCIONES: VINCULACIÓN PRODUCTOS <-> MATERIALES ---

# EN database.py: REEMPLAZA esta función

def get_linked_material_quantities(connection, product_id, user_id):
    """
    Devuelve un diccionario {material_id: quantity_used}
    para un producto específico, USANDO UNA CONEXIÓN EXISTENTE.
    """
    query = text("""
        SELECT pm.material_id, pm.quantity_used
        FROM product_materials pm
        JOIN raw_materials rm ON pm.material_id = rm.material_id
        WHERE pm.product_id = :product_id AND pm.user_id = :user_id
          AND rm.is_active = TRUE
    """)
    params = {"product_id": int(product_id), "user_id": int(user_id)}
    linked_materials = {}
    try:
        # Ya no usa 'with engine.connect()', usa la conexión pasada
        result = connection.execute(query, params).fetchall()
        linked_materials = {int(row[0]): float(row[1]) for row in result}
    except Exception as e:
        print(f"Error en get_linked_material_quantities para product_id {product_id}: {e}")
    return linked_materials # Devuelve diccionario vacío si hay error o no hay links
# EN database.py: REEMPLAZA esta función

def save_product_materials(connection, product_id, material_data_dict, user_id):
    """
    Guarda la relación entre un producto y sus materiales/cantidades.
    ASUME que se ejecuta dentro de una transacción en la 'connection' dada.
    Elevará una excepción si falla, para que la transacción haga rollback.
    """
    product_id = int(product_id)
    user_id = int(user_id)

    # Validar
    if any(qty <= 0 for qty in material_data_dict.values()):
        raise ValueError("Las cantidades de insumos deben ser positivas.")

    try:
        # 1. Borrar vinculaciones antiguas
        delete_query = text("DELETE FROM product_materials WHERE product_id = :product_id AND user_id = :user_id")
        connection.execute(delete_query, {"product_id": product_id, "user_id": user_id})

        # 2. Insertar nuevas vinculaciones
        if material_data_dict:
            insert_query = text("""
                INSERT INTO product_materials (product_id, material_id, quantity_used, user_id)
                VALUES (:product_id, :material_id, :quantity_used, :user_id)
            """)
            insert_params = [{"product_id": product_id, "material_id": int(mat_id), "quantity_used": float(qty), "user_id": user_id}
                             for mat_id, qty in material_data_dict.items()]
            connection.execute(insert_query, insert_params)
        
        # Devolver éxito si todo fue bien
        return True, "Vinculación de insumos guardada."

    except Exception as e:
        print(f"Error en save_product_materials (interno) para product_id {product_id}: {e}")
        # Devolver Falso y el mensaje de error
        return False, f"Error al guardar la vinculación de insumos: {e}"
# --- Opcional: Función para calcular costo total de materiales ---
def calculate_material_cost_for_product(product_id, user_id):
    """Calcula el costo total de los materiales vinculados a un producto."""
    linked_mats = get_linked_material_quantities(product_id, user_id)
    if not linked_mats:
        return 0.0 # Si no hay materiales vinculados, el costo de material es 0

    material_ids = list(linked_mats.keys())
    if not material_ids: return 0.0

    # Obtener costos promedio de los materiales necesarios
    cost_query = text("SELECT material_id, average_cost FROM raw_materials WHERE material_id = ANY(:ids) AND user_id = :user_id")
    params = {"ids": material_ids, "user_id": int(user_id)}
    total_material_cost = 0.0
    try:
        with engine.connect() as connection:
            cost_results = connection.execute(cost_query, params).fetchall()
            costs_map = {int(row[0]): float(row[1]) for row in cost_results}

            # Calcular costo total sumando (cantidad_usada * costo_promedio)
            for mat_id, quantity_used in linked_mats.items():
                avg_cost = costs_map.get(mat_id, 0.0) # Usar 0 si el material no se encontró (raro)
                total_material_cost += quantity_used * avg_cost
    except Exception as e:
         print(f"Error calculando costo material para product {product_id}: {e}")
         return 0.0 # Devolver 0 en caso de error

    return total_material_cost

# --- AÑADIR ESTA NUEVA FUNCIÓN EN database.py ---

def get_material_costs_map(user_id, material_ids):
    """
    Devuelve un diccionario {material_id: average_cost} para una lista de IDs.
    """
    if not material_ids:
        return {}
    
    # Asegurarse que los IDs sean enteros
    ids_int = [int(i) for i in material_ids]
    
    query = text("SELECT material_id, average_cost FROM raw_materials WHERE material_id = ANY(:ids) AND user_id = :user_id")
    params = {"ids": ids_int, "user_id": int(user_id)}
    costs_map = {}
    try:
        with engine.connect() as connection:
            result = connection.execute(query, params).fetchall()
            costs_map = {int(row[0]): float(row[1]) for row in result}
    except Exception as e:
        print(f"Error en get_material_costs_map: {e}")
    return costs_map

# --- AÑADIR ESTA NUEVA FUNCIÓN AL FINAL DE database.py ---

def deduct_materials_for_production(connection, product_id, quantity_produced, user_id):
    """
    Intenta deducir los insumos necesarios para 'quantity_produced' de un 'product_id'.
    Debe ejecutarse DENTRO de una transacción existente.
    Devuelve (True, "Éxito") o (False, "Mensaje de Error").
    """
    user_id = int(user_id)
    product_id = int(product_id)
    quantity_produced = float(quantity_produced)

    
    # 1. Obtener los insumos y cantidades necesarias para 1 producto
    linked_mats = get_linked_material_quantities(connection, product_id, user_id)
    if not linked_mats:
        return True, "El producto no tiene insumos vinculados." # Éxito, nada que hacer

    material_ids = list(linked_mats.keys())
    
    # 2. Obtener el stock actual de esos insumos, BLOQUEANDO las filas
    stock_query = text("""
        SELECT material_id, name, current_stock 
        FROM raw_materials 
        WHERE material_id = ANY(:ids) AND user_id = :user_id 
        FOR UPDATE
    """)
    stock_results = connection.execute(stock_query, {"ids": material_ids, "user_id": user_id}).fetchall()
    stock_map = {int(row[0]): (row[1], float(row[2])) for row in stock_results} # {id: (nombre, stock)}

    # 3. Comprobar si hay stock suficiente para TODO
    updates_to_make = []
    for mat_id, qty_used_per_product in linked_mats.items():
        total_needed = qty_used_per_product * quantity_produced
        
        if mat_id not in stock_map:
            return False, f"Error: El insumo ID {mat_id} no fue encontrado."
        
        mat_name, available_stock = stock_map[mat_id]
        
        if total_needed > available_stock:
            return False, f"Stock insuficiente para '{mat_name}'. Necesario: {total_needed}, Disponible: {available_stock}"
        
        updates_to_make.append({'material_id': mat_id, 'new_stock': available_stock - total_needed})
    
    # 4. Si todas las comprobaciones pasan, ejecutar las actualizaciones
    if not updates_to_make:
        return True, "No se necesitaron actualizaciones de insumos."

    update_query = text("""
        UPDATE raw_materials SET current_stock = :new_stock 
        WHERE material_id = :material_id AND user_id = :user_id
    """)
    
    # Añadir user_id a cada diccionario de parámetros
    final_params = [{**upd, 'user_id': user_id} for upd in updates_to_make]
    
    connection.execute(update_query, final_params)
    return True, "Stock de insumos deducido exitosamente."

# --- INICIO DEL NUEVO BLOQUE: FUNCIONES DE BORRADO MASIVO ---

def delete_sales_bulk(sale_ids, user_id):
    """
    Borra masivamente las ventas y restaura el stock de los productos correspondientes.
    Ejecuta todo en una sola transacción.
    """
    if not sale_ids:
        return True, "No se seleccionó ninguna venta."
    
    sale_ids_int = [int(sid) for sid in sale_ids]
    
    with engine.connect() as connection:
        with connection.begin(): # Inicia la transacción
            
            # 1. Obtener los productos y cantidades a restaurar ANTES de borrar
            restore_query = text("""
                SELECT product_id, SUM(quantity) as total_to_restore
                FROM sales
                WHERE sale_id = ANY(:sale_ids) AND user_id = :user_id AND product_id IS NOT NULL
                GROUP BY product_id
            """)
            items_to_restore = connection.execute(restore_query, {"sale_ids": sale_ids_int, "user_id": int(user_id)}).fetchall()

            # 2. Restaurar el stock para cada producto
            if items_to_restore:
                update_stock_query = text("""
                    UPDATE products SET stock = stock + :quantity
                    WHERE product_id = :product_id AND user_id = :user_id
                """)
                restore_params = [
                    {"quantity": item.total_to_restore, "product_id": item.product_id, "user_id": int(user_id)}
                    for item in items_to_restore
                ]
                connection.execute(update_stock_query, restore_params)

            # 3. Borrar las ventas
            delete_query = text("DELETE FROM sales WHERE sale_id = ANY(:sale_ids) AND user_id = :user_id")
            connection.execute(delete_query, {"sale_ids": sale_ids_int, "user_id": int(user_id)})
            
            # El commit es automático si no hay errores
    return True, f"{len(sale_ids_int)} ventas eliminadas y stock restaurado."


def delete_expenses_bulk(expense_ids, user_id):
    """Borra masivamente los gastos."""
    if not expense_ids:
        return True, "No se seleccionó ningún gasto."
    
    expense_ids_int = [int(eid) for eid in expense_ids]
    
    with engine.connect() as connection:
        query = text("DELETE FROM expenses WHERE expense_id = ANY(:expense_ids) AND user_id = :user_id")
        connection.execute(query, {"expense_ids": expense_ids_int, "user_id": int(user_id)})
        connection.commit()
    return True, f"{len(expense_ids_int)} gastos eliminados."


def delete_products_bulk(product_ids, user_id):
    """Borrado suave masivo de productos."""
    if not product_ids:
        return True, "No se seleccionó ningún producto."
        
    product_ids_int = [int(pid) for pid in product_ids]

    with engine.connect() as connection:
        query = text("UPDATE products SET is_active = FALSE WHERE product_id = ANY(:product_ids) AND user_id = :user_id")
        connection.execute(query, {"product_ids": product_ids_int, "user_id": int(user_id)})
        connection.commit()
    return True, f"{len(product_ids_int)} productos marcados como inactivos."


def delete_materials_bulk(material_ids, user_id):
    """Borrado suave masivo de materias primas."""
    if not material_ids:
        return True, "No se seleccionó ningún insumo."

    material_ids_int = [int(mid) for mid in material_ids]

    with engine.connect() as connection:
        query = text("UPDATE raw_materials SET is_active = FALSE WHERE material_id = ANY(:material_ids) AND user_id = :user_id")
        connection.execute(query, {"material_ids": material_ids_int, "user_id": int(user_id)})
        connection.commit()
    return True, f"{len(material_ids_int)} insumos marcados como inactivos."

# ... (Imports y configuración existente en database.py) ...

# --- NUEVAS FUNCIONES PARA CONCEPTOS DE GASTO ---

def load_expense_concepts(user_id):
    query = text("""
        SELECT c.concept_id, c.name as concept_name, cat.name as category_name, 
               c.expense_category_id, c.is_active -- <--- Asegúrate que esté aquí
        FROM expense_concepts c
        JOIN expense_categories cat ON c.expense_category_id = cat.expense_category_id
        WHERE c.user_id = :user_id 
        ORDER BY cat.name, c.name
    """)
    return pd.read_sql(query, engine, params={"user_id": int(user_id)})

def get_expense_concept_options(user_id):
    """Opciones para el dropdown de Añadir Gasto (Agrupado visualmente)."""
    df = load_expense_concepts(user_id)
    if df.empty: return []
    return [{'label': f"{row['category_name']} - {row['concept_name']}", 'value': row['concept_id']} for _, row in df.iterrows()]

def add_expense_concept(name, category_id, user_id):
    """Agrega un concepto validando duplicados (case insensitive + trim)."""
    clean_name = " ".join(name.strip().split()) # Quita espacios extra intermedios y laterales
    user_id = int(user_id)
    category_id = int(category_id)
    
    with engine.connect() as connection:
        with connection.begin():
            # Validación estricta: Busca nombre igual ignorando mayúsculas en la misma categoría
            check_sql = text("""
                SELECT concept_id, is_active FROM expense_concepts 
                WHERE user_id = :uid 
                AND expense_category_id = :cid
                AND LOWER(name) = LOWER(:name)
            """)
            existing = connection.execute(check_sql, {"uid": user_id, "cid": category_id, "name": clean_name}).fetchone()
            
            if existing:
                if existing.is_active:
                    return False, f"El concepto '{clean_name}' ya existe en esta categoría."
                else:
                    # Reactivar si estaba borrado
                    connection.execute(text("UPDATE expense_concepts SET is_active = TRUE, name = :name WHERE concept_id = :id"), {"name": clean_name, "id": existing.concept_id})
                    return True, f"Concepto '{clean_name}' reactivado exitosamente."
            
            # Crear nuevo
            connection.execute(text("""
                INSERT INTO expense_concepts (name, expense_category_id, user_id, is_active)
                VALUES (:name, :cid, :uid, TRUE)
            """), {"name": clean_name, "cid": category_id, "uid": user_id})
            
            return True, f"Concepto '{clean_name}' creado exitosamente."

def delete_expense_concept(concept_id, user_id):
    with engine.connect() as connection:
        connection.execute(text("UPDATE expense_concepts SET is_active = FALSE WHERE concept_id = :id AND user_id = :uid"), {"id": int(concept_id), "uid": int(user_id)})
        connection.commit()

# --- ACTUALIZAR FUNCIONES EXISTENTES ---

# Modificar add_expense_category para usar la misma validación estricta
def add_expense_category_strict(name, user_id):
    clean_name = " ".join(name.strip().split())
    user_id = int(user_id)
    
    with engine.connect() as connection:
        with connection.begin():
            check_sql = text("SELECT expense_category_id, is_active FROM expense_categories WHERE user_id = :uid AND LOWER(name) = LOWER(:name)")
            existing = connection.execute(check_sql, {"uid": user_id, "name": clean_name}).fetchone()
            
            if existing:
                if existing.is_active: return False, f"La categoría '{clean_name}' ya existe."
                else:
                    connection.execute(text("UPDATE expense_categories SET is_active = TRUE, name = :name WHERE expense_category_id = :id"), {"name": clean_name, "id": existing.expense_category_id})
                    return True, f"Categoría '{clean_name}' reactivada."
            
            connection.execute(text("INSERT INTO expense_categories (name, user_id, is_active) VALUES (:name, :uid, TRUE)"), {"name": clean_name, "uid": user_id})
            return True, f"Categoría '{clean_name}' creada."

# Modificar load_expenses para traer el nombre del concepto
def load_expenses_detailed(user_id, start_date=None, end_date=None):
    params = {"user_id": int(user_id)}
    sql = """
        SELECT e.expense_id, e.amount, e.expense_date, 
               COALESCE(con.name, 'Gasto Antiguo') as concepto, 
               COALESCE(cat.name, 'Sin Categoría') as categoria,
               e.expense_concept_id
        FROM expenses e
        LEFT JOIN expense_concepts con ON e.expense_concept_id = con.concept_id
        LEFT JOIN expense_categories cat ON con.expense_category_id = cat.expense_category_id
        OR e.expense_category_id = cat.expense_category_id -- Fallback para gastos viejos
        WHERE e.user_id = :user_id
    """
    if start_date and end_date:
        sql += """ 
            AND (e.expense_date AT TIME ZONE 'UTC' AT TIME ZONE 'CST')::date 
            BETWEEN :start_date AND :end_date
        """
        params["start_date"] = start_date
        params["end_date"] = end_date
    
    sql += " ORDER BY e.expense_date DESC"
    return pd.read_sql(text(sql), engine, params=params, parse_dates=['expense_date'])

# --- AGREGAR AL FINAL DE database.py ---

def update_expense_concept(concept_id, new_name, new_category_id, user_id):
    """Actualiza nombre y categoría de un concepto, validando duplicados."""
    clean_name = " ".join(new_name.strip().split())
    user_id = int(user_id)
    concept_id = int(concept_id)
    new_category_id = int(new_category_id)

    with engine.connect() as connection:
        with connection.begin():
            # Verificar duplicados (mismo nombre en misma categoría, pero diferente ID)
            check_sql = text("""
                SELECT concept_id FROM expense_concepts 
                WHERE user_id = :uid 
                AND expense_category_id = :cid
                AND LOWER(name) = LOWER(:name)
                AND concept_id != :id
                AND is_active = TRUE
            """)
            existing = connection.execute(check_sql, {
                "uid": user_id, "cid": new_category_id, 
                "name": clean_name, "id": concept_id
            }).fetchone()
            
            if existing:
                raise ValueError(f"El concepto '{clean_name}' ya existe en esa categoría.")

            connection.execute(text("""
                UPDATE expense_concepts 
                SET name = :name, expense_category_id = :cid
                WHERE concept_id = :id AND user_id = :uid
            """), {"name": clean_name, "cid": new_category_id, "id": concept_id, "uid": user_id})

def update_expense_category_strict(category_id, new_name, user_id):
    """Actualiza nombre de categoría validando duplicados."""
    clean_name = " ".join(new_name.strip().split())
    user_id = int(user_id)
    category_id = int(category_id)

    with engine.connect() as connection:
        with connection.begin():
            check_sql = text("""
                SELECT expense_category_id FROM expense_categories 
                WHERE user_id = :uid 
                AND LOWER(name) = LOWER(:name)
                AND expense_category_id != :id
                AND is_active = TRUE
            """)
            existing = connection.execute(check_sql, {"uid": user_id, "name": clean_name, "id": category_id}).fetchone()
            
            if existing:
                raise ValueError(f"La categoría '{clean_name}' ya existe.")

            connection.execute(text("""
                UPDATE expense_categories SET name = :name 
                WHERE expense_category_id = :id AND user_id = :uid
            """), {"name": clean_name, "id": category_id, "uid": user_id})

# --- AGREGAR AL FINAL DE database.py ---

def add_product_category_strict(name, user_id):
    """Agrega una categoría de producto con validación estricta (trim + case insensitive)."""
    clean_name = " ".join(name.strip().split()) # Limpieza de espacios
    user_id = int(user_id)
    
    with engine.connect() as connection:
        with connection.begin():
            # Verificar si existe (activo o inactivo)
            check_sql = text("""
                SELECT category_id, is_active FROM categories 
                WHERE user_id = :uid AND LOWER(name) = LOWER(:name)
            """)
            existing = connection.execute(check_sql, {"uid": user_id, "name": clean_name}).fetchone()
            
            if existing:
                if existing.is_active:
                    return False, f"La categoría '{clean_name}' ya existe."
                else:
                    # Reactivar
                    connection.execute(text("UPDATE categories SET is_active = TRUE, name = :name WHERE category_id = :id"), {"name": clean_name, "id": existing.category_id})
                    return True, f"Categoría '{clean_name}' reactivada exitosamente."
            
            # Crear nueva
            connection.execute(text("INSERT INTO categories (name, user_id, is_active) VALUES (:name, :uid, TRUE)"), {"name": clean_name, "uid": user_id})
            return True, f"Categoría '{clean_name}' creada exitosamente."

# --- AGREGAR AL FINAL DE database.py ---
from werkzeug.security import check_password_hash # Importar esto arriba del todo si no está

def change_username(user_id, new_username):
    """Actualiza el nombre de usuario, validando duplicados."""
    clean_name = " ".join(new_username.strip().split())
    uid = int(user_id)
    
    if not clean_name:
        raise ValueError("El nombre de usuario no puede estar vacío.")

    with engine.connect() as conn:
        with conn.begin():
            # 1. Verificar que el nuevo nombre no esté en uso
            check = conn.execute(text("SELECT id FROM users WHERE LOWER(username) = LOWER(:name) AND id != :uid"),
                                  {"name": clean_name, "uid": uid}).fetchone()
            if check:
                raise ValueError(f"El nombre de usuario '{clean_name}' ya está en uso.")
            
            # 2. Actualizar
            conn.execute(text("UPDATE users SET username = :name WHERE id = :uid"),
                         {"name": clean_name, "uid": uid})

def change_user_password(user_id, old_password, new_password):
    """Actualiza la contraseña del usuario, validando la contraseña antigua."""
    uid = int(user_id)
    
    with engine.connect() as conn:
        with conn.begin():
            # 1. Obtener hash de la contraseña actual
            current = conn.execute(text("SELECT password FROM users WHERE id = :uid"), {"uid": uid}).fetchone()
            if not current:
                raise ValueError("Usuario no encontrado.")

            # 2. Verificar que la contraseña antigua sea correcta
            if not check_password_hash(current.password, old_password):
                raise ValueError("La contraseña actual es incorrecta.")
                
            # 3. Guardar la nueva contraseña hasheada
            from auth import set_password # Importar localmente para evitar error circular
            new_hash = set_password(new_password)
            conn.execute(text("UPDATE users SET password = :hash WHERE id = :uid"),
                         {"hash": new_hash, "uid": uid})

def update_user_display_name(user_id, new_display_name):
    """Actualiza solo el nombre visible del usuario."""
    name_to_save = new_display_name.strip()
    if not name_to_save:
        raise ValueError("El nombre no puede estar vacío.")
        
    with engine.connect() as conn:
        conn.execute(text("UPDATE users SET display_name = :name WHERE id = :uid"), 
                     {"name": name_to_save, "uid": int(user_id)})
        conn.commit()

# --- AGREGAR AL FINAL DE database.py ---

def create_orders_table_if_not_exists():
    """Crea la tabla de pedidos si no existe."""
    sql = """
    CREATE TABLE IF NOT EXISTS orders (
        order_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        customer_name TEXT,
        order_date TIMESTAMP,
        quantity INTEGER,
        extra_charge NUMERIC DEFAULT 0,
        status TEXT DEFAULT 'Pendiente',
        notes TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );
    """
    with engine.connect() as conn:
        conn.execute(text(sql))
        conn.commit()

# Llamamos a esta función una vez para asegurar que la tabla exista
try:
    create_orders_table_if_not_exists()
except Exception as e:
    print(f"Nota: Verificación de tabla orders: {e}")


def get_orders(user_id):
    """Obtiene todos los pedidos pendientes/en proceso."""
    sql = text("""
        SELECT o.*, p.name as product_name, p.price 
        FROM orders o
        LEFT JOIN products p ON o.product_id = p.product_id
        WHERE o.user_id = :uid
        ORDER BY o.order_date ASC
    """)
    return pd.read_sql(sql, engine, params={"uid": int(user_id)})

# --- En database.py ---

def add_order(data, user_id):
    """Crea un nuevo pedido incluyendo información de pago."""
    try:
        with engine.connect() as conn:
            sql = text("""
                INSERT INTO orders (user_id, product_id, customer_name, order_date, quantity, extra_charge, status, notes, payment_method, cash_received)
                VALUES (:uid, :pid, :cust, :date, :qty, :extra, :status, :notes, :pm, :cr)
            """)
            conn.execute(sql, {
                "uid": int(user_id),
                "pid": int(data['product_id']),
                "cust": data['customer_name'],
                "date": data['order_date'],
                "qty": int(data['quantity']),
                "extra": float(data.get('extra_charge', 0)),
                "status": data.get('status', 'Pendiente'),
                "notes": data.get('notes', ''),
                "pm": data.get('payment_method', 'Efectivo'), # <--- NUEVO
                "cr": float(data.get('cash_received', 0))     # <--- NUEVO
            })
            conn.commit()
        return True, "Pedido creado exitosamente."
    except Exception as e:
        return False, f"Error al crear pedido: {e}"

def get_all_product_options_for_orders(user_id):
    """Obtiene TODOS los productos activos (con y sin stock) exclusivamente para el módulo de Pedidos."""
    try:
        query = text("""
            SELECT product_id as value, 
                   name || ' (Stock: ' || stock || ')' as label,
                   price 
            FROM products 
            WHERE user_id = :user_id AND is_active = TRUE
            ORDER BY name
        """)
        df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
        
        if not df.empty:
            df['price'] = pd.to_numeric(df['price'], errors='coerce').fillna(0).astype(float)
            df['value'] = df['value'].astype(int)
            
        return df.to_dict('records')
    except Exception as e:
        print(f"Error en get_all_product_options_for_orders: {e}")
        return []

# --- AGREGAR ESTA FUNCIÓN DE APOYO EN database.py ---

def get_product_stock_level(product_id):
    """Devuelve el stock actual de un producto."""
    try:
        with engine.connect() as conn:
            result = conn.execute(
                text("SELECT stock FROM products WHERE product_id = :pid"), 
                {"pid": int(product_id)}
            ).scalar()
            return int(result or 0)
    except:
        return 0

# --- ASEGÚRATE DE QUE SOLO HAYA UNA FUNCIÓN update_order ---
# Borra las versiones anteriores y deja esta versión limpia que no bloquea por stock:

def update_order(order_id, data, user_id):
    """Actualiza un pedido existente sin validar stock (la validación se hace en la UI)."""
    try:
        with engine.connect() as conn:
            sql = text("""
                UPDATE orders 
                SET product_id = :pid, customer_name = :cust, order_date = :date, 
                    quantity = :qty, extra_charge = :extra, status = :status, notes = :notes,
                    payment_method = :pm, cash_received = :cr
                WHERE order_id = :oid AND user_id = :uid
            """)
            conn.execute(sql, {
                "pid": int(data['product_id']),
                "cust": data['customer_name'],
                "date": data['order_date'],
                "qty": int(data['quantity']),
                "extra": float(data.get('extra_charge', 0)),
                "status": data.get('status'),
                "notes": data.get('notes', ''),
                "pm": data.get('payment_method', 'Efectivo'),
                "cr": float(data.get('cash_received', 0)),
                "oid": int(order_id),
                "uid": int(user_id)
            })
            conn.commit()
        return True, "Pedido actualizado correctamente."
    except Exception as e:
        return False, f"Error al actualizar: {e}"
    

def delete_order(order_id, user_id):
    """
    Elimina un pedido. 
    Si estaba FINALIZADO, restaura el stock y elimina la venta asociada (reverso financiero).
    """
    try:
        with engine.connect() as conn:
            with conn.begin(): # Iniciar transacción
                
                # 1. Obtener datos del pedido antes de borrar
                order = conn.execute(
                    text("SELECT * FROM orders WHERE order_id = :oid AND user_id = :uid"), 
                    {"oid": int(order_id), "uid": int(user_id)}
                ).mappings().fetchone()
                
                if not order:
                    return False

                # 2. Si el pedido ya se había convertido en venta (Finalizado/Entregado)
                if order['status'] in ['Finalizado', 'Entregado']:
                    pid = order['product_id']
                    qty = order['quantity']
                    
                    # A. RESTAURAR STOCK
                    conn.execute(
                        text("UPDATE products SET stock = stock + :q WHERE product_id = :p"), 
                        {"q": qty, "p": pid}
                    )
                    
                    # B. ELIMINAR LA VENTA GENERADA (Reverso de dinero)
                    # Buscamos la venta más reciente que coincida con el producto y cantidad para este usuario.
                    # (Es una heurística, ya que no guardamos el ID de venta exacto, pero funciona para cuadrar caja)
                    conn.execute(text("""
                        DELETE FROM sales 
                        WHERE sale_id = (
                            SELECT sale_id FROM sales 
                            WHERE product_id = :pid AND quantity = :qty AND user_id = :uid
                            ORDER BY sale_date DESC 
                            LIMIT 1
                        )
                    """), {"pid": pid, "qty": qty, "uid": int(user_id)})

                # 3. Borrar el pedido
                conn.execute(
                    text("DELETE FROM orders WHERE order_id = :oid AND user_id = :uid"), 
                    {"oid": int(order_id), "uid": int(user_id)}
                )
                
        return True # Éxito
    except Exception as e:
        print(f"Error deleting order: {e}")
        return False

# database.py - REEMPLAZAR esta función
# --- database.py: FUNCIÓN ACTUALIZADA ---
def convert_order_to_sale(order_id, user_id, payment_data=None):
    """
    Convierte pedido en venta. El descuento reduce el ingreso y las comisiones/recargos 
    absorbidos se registran como GASTOS (fee_amount).
    """
    try:
        with engine.connect() as conn:
            with conn.begin():
                order = conn.execute(text("SELECT * FROM orders WHERE order_id = :oid AND user_id = :uid"), 
                                    {"oid": order_id, "uid": user_id}).mappings().fetchone()
                if not order: raise ValueError("Pedido no encontrado.")
                
                pid = order['product_id']
                qty = order['quantity']
                
                prod = conn.execute(text("SELECT price, cost, stock FROM products WHERE product_id = :pid"), {"pid": pid}).mappings().fetchone()
                if prod['stock'] < qty: raise ValueError("Stock insuficiente.")

                # --- LÓGICA FINANCIERA IGUAL A SALES.PY ---
                discount_amt = float(payment_data.get('discount_amount', 0))
                surcharge_pct = float(payment_data.get('surcharge_pct', 0)) / 100
                absorb_fees = payment_data.get('absorb_fees', False)
                
                # 1. Valor base: (Precio * Cantidad) + Extra
                raw_sale_value = (float(prod['price']) * qty) + float(order['extra_charge'] or 0)
                
                # 2. Base imponible tras descuento
                base_taxable = max(0, raw_sale_value - discount_amt)
                
                # 3. Calcular Recargo de Pago
                surcharge_val = base_taxable * surcharge_pct
                
                # 4. Lo que ingresa a Caja (Total Amount)
                total_to_customer = base_taxable if absorb_fees else (base_taxable + surcharge_val)
                
                # 5. Calcular Gastos (Comisión Canal + Recargo Absorbido)
                fee_internal = surcharge_val if absorb_fees else 0
                chan_id = payment_data.get('channel_id')
                chan_fee = 0
                if chan_id:
                    chan = conn.execute(text("SELECT commission_percent, commission_fixed FROM channels WHERE channel_id = :cid"), {"cid": chan_id}).fetchone()
                    if chan:
                        chan_fee = (total_to_customer * float(chan[0] or 0)) + float(chan[1] or 0)

                # Este valor 'total_fees' es lo que el Dashboard restará de tu ganancia bruta
                total_fees_final = chan_fee + fee_internal

                # --- EJECUTAR ---
                conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id = :p"), {"q": qty, "p": pid})

                conn.execute(text("""
                    INSERT INTO sales (user_id, product_id, client_id, channel_id, invoice_id, 
                                     quantity, total_amount, cogs_total, sale_date, 
                                     discount_amount, fee_amount, payment_method, cash_received, notes)
                    VALUES (:uid, :pid, (SELECT client_id FROM clients WHERE name = :cname LIMIT 1), 
                            :chan, :inv, :qty, :total, :cogs, :date, :disc, :fee, :pm, :cr, :notes)
                """), {
                    "uid": user_id, "pid": pid, "cname": order['customer_name'],
                    "chan": chan_id, "inv": f"P-{order_id}", "qty": qty,
                    "total": total_to_customer, "cogs": float(prod['cost']) * qty,
                    "date": datetime.now(), "disc": discount_amt, "fee": total_fees_final, 
                    "pm": payment_data.get('payment_method', 'Efectivo'),
                    "cr": float(payment_data.get('cash_received', 0)),
                    "notes": f"Pedido #{order_id}. " + (payment_data.get('notes') or "")
                })
                
                conn.execute(text("UPDATE orders SET status = 'Finalizado' WHERE order_id = :oid"), {"oid": order_id})
                
        return True, "¡Pedido finalizado y ticket generado correctamente!"
    except Exception as e:
        return False, str(e)
def delete_orders_bulk(order_ids, user_id):
    """
    Borra masivamente pedidos. 
    Si alguno estaba finalizado, restaura stock y dinero.
    """
    if not order_ids:
        return True, "No se seleccionó ningún pedido."
    
    ids_int = [int(oid) for oid in order_ids]
    user_id = int(user_id)
    count_restored = 0
    
    try:
        with engine.connect() as conn:
            with conn.begin():
                # Iteramos uno por uno para aplicar la lógica de reverso si es necesario
                for oid in ids_int:
                    # 1. Obtener info
                    order = conn.execute(
                        text("SELECT * FROM orders WHERE order_id = :oid AND user_id = :uid"), 
                        {"oid": oid, "uid": user_id}
                    ).mappings().fetchone()
                    
                    if order:
                        # 2. Si era finalizado, restaurar
                        if order['status'] in ['Finalizado', 'Entregado']:
                            pid = order['product_id']
                            qty = order['quantity']
                            
                            # Restaurar Stock
                            conn.execute(text("UPDATE products SET stock = stock + :q WHERE product_id = :p"), {"q": qty, "p": pid})
                            
                            # Borrar Venta (Dinero)
                            conn.execute(text("""
                                DELETE FROM sales 
                                WHERE sale_id = (
                                    SELECT sale_id FROM sales 
                                    WHERE product_id = :pid AND quantity = :qty AND user_id = :uid
                                    ORDER BY sale_date DESC LIMIT 1
                                )
                            """), {"pid": pid, "qty": qty, "uid": user_id})
                            
                            count_restored += 1

                        # 3. Borrar Pedido
                        conn.execute(text("DELETE FROM orders WHERE order_id = :oid"), {"oid": oid})
                        
        msg = f"{len(ids_int)} pedidos eliminados."
        if count_restored > 0:
            msg += f" (Se restauró stock/dinero de {count_restored} pedidos finalizados)."
            
        return True, msg
        
    except Exception as e:
        return False, f"Error al borrar: {e}"
    
# ... (imports y configuración previos igual) ...

# --- AGREGAR ESTA FUNCIÓN ---
def update_user_display_name(user_id, new_display_name):
    """Actualiza solo el nombre visual (display_name) del usuario."""
    clean_name = " ".join(new_display_name.strip().split())
    uid = int(user_id)
    
    if not clean_name:
        raise ValueError("El nombre a mostrar no puede estar vacío.")

    with engine.connect() as conn:
        with conn.begin():
            conn.execute(text("UPDATE users SET display_name = :name WHERE id = :uid"),
                         {"name": clean_name, "uid": uid})

# ... (resto de funciones igual, puedes mantener change_username por si un admin lo necesita, pero no se usará en el perfil) ...
# --- AGREGAR AL FINAL DE database.py ---

def create_directory_tables_if_not_exists():
    """Crea las tablas para el módulo Directorio (CRM)."""
    sql = """
    -- TABLA CLIENTES
    CREATE TABLE IF NOT EXISTS clients (
        client_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        instagram_user TEXT,
        notes TEXT,
        created_at TIMESTAMP DEFAULT NOW(),
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    -- TABLA CANALES (Lugares de venta)
    CREATE TABLE IF NOT EXISTS channels (
        channel_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        commission_percent NUMERIC DEFAULT 0, -- Ej: 0.10 para 10%
        commission_fixed NUMERIC DEFAULT 0,   -- Ej: $50 por stand
        is_active BOOLEAN DEFAULT TRUE,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    -- TABLA PROVEEDORES
    CREATE TABLE IF NOT EXISTS suppliers (
        supplier_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        contact_name TEXT,
        phone TEXT,
        notes TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );
    """
    with engine.connect() as conn:
        conn.execute(text(sql))
        conn.commit()

# Ejecutar creación de tablas al importar
try:
    create_directory_tables_if_not_exists()
except Exception as e:
    print(f"Nota: Verificación de tablas directorio: {e}")


# ---------------------------------------------------------
# FUNCIONES DE DIRECTORIO (CLIENTES, PROVEEDORES, CANALES)
# ---------------------------------------------------------

# --- 1. CLIENTES ---
def get_clients(user_id):
    # Importante: Seleccionamos client_id explícitamente
    query = text("SELECT client_id, name, phone, email, instagram_user, notes FROM clients WHERE user_id = :uid ORDER BY name")
    return pd.read_sql(query, engine, params={"uid": int(user_id)})

def add_client(data, user_id):
    query = text("""
        INSERT INTO clients (user_id, name, phone, email, instagram_user, notes) 
        VALUES (:uid, :nm, :ph, :em, :ig, :nt)
    """)
    params = {
        "uid": int(user_id), 
        "nm": data['name'], 
        "ph": data.get('phone', ''), 
        "em": data.get('email', ''), 
        "ig": data.get('instagram_user', ''), 
        "nt": data.get('notes', '')
    }
    with engine.begin() as conn:
        conn.execute(query, params)

def update_client(client_id, data, user_id):
    query = text("""
        UPDATE clients 
        SET name=:nm, phone=:ph, email=:em, instagram_user=:ig, notes=:nt
        WHERE client_id=:cid AND user_id=:uid
    """)
    params = {
        "nm": data['name'], "ph": data.get('phone'), "em": data.get('email'), 
        "ig": data.get('instagram_user'), "nt": data.get('notes'), 
        "cid": int(client_id), "uid": int(user_id)
    }
    with engine.begin() as conn:
        conn.execute(query, params)

def delete_client(client_id, user_id):
    query = text("DELETE FROM clients WHERE client_id=:cid AND user_id=:uid")
    with engine.begin() as conn:
        conn.execute(query, {"cid": int(client_id), "uid": int(user_id)})


# --- 2. PROVEEDORES ---
def get_suppliers(user_id):
    query = text("SELECT supplier_id, name, contact_name, phone, notes FROM suppliers WHERE user_id = :uid ORDER BY name")
    return pd.read_sql(query, engine, params={"uid": int(user_id)})

def add_supplier(data, user_id):
    query = text("""
        INSERT INTO suppliers (user_id, name, contact_name, phone, notes) 
        VALUES (:uid, :nm, :cn, :ph, :nt)
    """)
    params = {
        "uid": int(user_id), "nm": data['nm'], 
        "cn": data.get('cn', ''), "ph": data.get('ph', ''), "nt": data.get('nt', '')
    }
    with engine.begin() as conn:
        conn.execute(query, params)

def update_supplier(supp_id, data, user_id):
    query = text("""
        UPDATE suppliers 
        SET name=:nm, contact_name=:cn, phone=:ph, notes=:nt
        WHERE supplier_id=:sid AND user_id=:uid
    """)
    params = {
        "nm": data['nm'], "cn": data.get('cn'), "ph": data.get('ph'), 
        "nt": data.get('nt'), "sid": int(supp_id), "uid": int(user_id)
    }
    with engine.begin() as conn:
        conn.execute(query, params)

def delete_supplier(supp_id, user_id):
    query = text("DELETE FROM suppliers WHERE supplier_id=:sid AND user_id=:uid")
    with engine.begin() as conn:
        conn.execute(query, {"sid": int(supp_id), "uid": int(user_id)})


# --- 3. CANALES DE VENTA ---
# --- En database.py ---

def get_channels(user_id):
    """Carga canales incluyendo la columna is_physical."""
    query = text("""
        SELECT channel_id, name, commission_percent, commission_fixed, is_physical, is_active 
        FROM channels 
        WHERE user_id = :uid 
        ORDER BY is_physical DESC, name ASC
    """)
    return pd.read_sql(query, engine, params={"uid": int(user_id)})

def add_channel(data, user_id):
    """Crea un canal digital (Instagram, WhatsApp, etc)."""
    query = text("""
        INSERT INTO channels (user_id, name, commission_percent, commission_fixed, is_physical, is_active) 
        VALUES (:uid, :nm, :cp, :cf, FALSE, TRUE)
    """)
    params = {
        "uid": int(user_id), "nm": data['name'], 
        "cp": float(data.get('commission_percent', 0)), 
        "cf": float(data.get('commission_fixed', 0))
    }
    with engine.begin() as conn:
        conn.execute(query, params)

def add_channel_consignment(data, user_id):
    """Crea un punto físico de consignación."""
    query = text("""
        INSERT INTO channels (user_id, name, commission_percent, commission_fixed, is_physical, is_active) 
        VALUES (:uid, :nm, :cp, :cf, TRUE, TRUE)
    """)
    params = {
        "uid": int(user_id), "nm": data['name'], 
        "cp": float(data.get('commission_percent', 0)), 
        "cf": float(data.get('commission_fixed', 0))
    }
    with engine.begin() as conn:
        conn.execute(query, params)
def update_channel(channel_id, data, user_id):
    query = text("""
        UPDATE channels 
        SET name=:nm, commission_percent=:cp, commission_fixed=:cf
        WHERE channel_id=:cid AND user_id=:uid
    """)
    params = {
        "nm": data['name'], 
        "cp": float(data.get('commission_percent', 0)), 
        "cf": float(data.get('commission_fixed', 0)), 
        "cid": int(channel_id), "uid": int(user_id)
    }
    with engine.begin() as conn:
        conn.execute(query, params)

# --- En database.py ---

def delete_channel(channel_id, user_id):
    """
    Realiza un borrado lógico del canal o punto de consignación.
    Si tiene ventas asociadas, no dará error de base de datos.
    """
    try:
        with engine.begin() as conn:
            # En lugar de DELETE, usamos UPDATE
            query = text("""
                UPDATE channels 
                SET is_active = FALSE 
                WHERE channel_id = :cid AND user_id = :uid
            """)
            conn.execute(query, {"cid": int(channel_id), "uid": int(user_id)})
        return True, "Eliminado correctamente de la vista activa."
    except Exception as e:
        return False, f"No se pudo ocultar el canal: {str(e)}"

import uuid # Necesario para generar ID único de factura

# EN database.py
# 1. ACTUALIZA ESTA FUNCIÓN (Añadí la columna 'notes')
def migrate_sales_table_structure():
    """
    Agrega las columnas client_id, channel_id, invoice_id y notes a la tabla sales si no existen.
    """
    queries = [
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS client_id INTEGER REFERENCES clients(client_id)",
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS channel_id INTEGER REFERENCES channels(channel_id)",
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS invoice_id TEXT",
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS notes TEXT" 
    ]
    
    try:
        with engine.connect() as conn:
            with conn.begin():
                for q in queries:
                    conn.execute(text(q))
        # print("✅ Tabla 'sales' actualizada con nuevas columnas.")
    except Exception as e:
        print(f"Nota sobre migración: {e}")

# Asegúrate de ejecutar esto al final del archivo:
try:
    migrate_sales_table_structure()
except:
    pass



# database.py

# ... (imports y código anterior) ...

# 3. ACTUALIZA REGISTER_SALE (Con lógica de Absorber Costo)
# database.py - REEMPLAZAR ESTA FUNCIÓN

def register_sale(user_id, client_id, channel_id, items_list, global_discount=0, payment_surcharge_pct=0, global_notes="", absorb_fees=False, payment_method="Efectivo", cash_rec=0, change_ret=0, custom_date=None):
    """
    Registra venta con soporte para consignaciones, método de pago y cambio.
    """
    if not items_list: return False, "Carrito vacío."

    # 1. Obtener comisión del Canal (si existe)
    channel_commission_pct = 0.0
    channel_fixed_fee = 0.0
    try:
        if channel_id:
            with engine.connect() as conn:
                res = conn.execute(text("SELECT commission_percent, commission_fixed FROM channels WHERE channel_id = :cid"), {"cid": channel_id}).fetchone()
                if res:
                    channel_commission_pct = float(res.commission_percent or 0)
                    channel_fixed_fee = float(res.commission_fixed or 0)
    except Exception as e:
        print(f"Error consultando canal: {e}")

    # 2. Preparar datos generales
    raw_subtotal = sum([item['quantity'] * item['price'] for item in items_list])
    import uuid
    invoice_id = str(uuid.uuid4())[:8] # ID corto de ticket
    import pytz
    sv_tz = pytz.timezone('America/El_Salvador')
    sale_date = custom_date if custom_date else datetime.now(sv_tz)

    try:
        with engine.connect() as conn:
            with conn.begin():
                accumulated_discount = 0
                accumulated_channel_fee = 0 
                
                for i, item in enumerate(items_list):
                    pid = item['product_id']
                    qty = item['quantity']
                    price = float(item['price']) 
                    cost = float(item['cost'])
                    
                    line_gross = price * qty
                    weight = (line_gross / raw_subtotal) if raw_subtotal > 0 else 0
                    is_last = (i == len(items_list) - 1)
                    
                    # A. Distribución del Descuento Global
                    if is_last: item_disc = float(global_discount) - accumulated_discount
                    else: item_disc = float(global_discount) * weight; accumulated_discount += item_disc
                    
                    # B. Cálculo del Recargo (Surcharge)
                    line_base = line_gross - item_disc 
                    if line_base < 0: line_base = 0
                    
                    line_surcharge_val = line_base * float(payment_surcharge_pct)
                    
                    # LOGICA DE ABSORCIÓN (Si el negocio asume el costo o lo cobra al cliente)
                    if absorb_fees:
                        line_final_amount = line_base 
                        extra_fee_cost = line_surcharge_val 
                    else:
                        line_final_amount = line_base + line_surcharge_val
                        extra_fee_cost = 0 

                    # C. Cálculo de Comisión del Canal 
                    line_channel_variable = line_final_amount * channel_commission_pct
                    
                    if is_last: item_fixed_channel = channel_fixed_fee - accumulated_channel_fee
                    else: item_fixed_channel = channel_fixed_fee * weight; accumulated_channel_fee += item_fixed_channel
                    
                    total_fees_cost = line_channel_variable + item_fixed_channel + extra_fee_cost
                    total_cogs = cost * qty

                    # D. Verificación y Actualización de Stock (Lógica Consignación vs Bodega)
                    stock_deducted_from_channel = False

                    # 1. Intentar descontar de CONSIGNACIÓN (solo si hay canal seleccionado)
                    if channel_id:
                        cons_stock = conn.execute(text("SELECT quantity FROM consignment_stock WHERE product_id=:p AND channel_id=:c FOR UPDATE"), {"p": pid, "c": channel_id}).scalar()
                        
                        if cons_stock is not None and cons_stock >= qty:
                            # Descontar de consignación
                            conn.execute(text("UPDATE consignment_stock SET quantity = quantity - :q WHERE product_id=:p AND channel_id=:c"), {"q": qty, "p": pid, "c": channel_id})
                            stock_deducted_from_channel = True
                    
                    # 2. Si no se descontó del canal, descontar de BODEGA PRINCIPAL
                    if not stock_deducted_from_channel:
                        stock_check = conn.execute(text("SELECT stock FROM products WHERE product_id = :pid FOR UPDATE"), {"pid": pid}).scalar()
                        if stock_check < qty: 
                            raise ValueError(f"Stock insuficiente en Bodega: {item.get('name', 'Producto')} (Tienes {stock_check}, intentas vender {qty}). Si es consignación, verifica que hayas transferido primero.")
                        
                        conn.execute(text("UPDATE products SET stock = stock - :qty WHERE product_id = :pid"), {"qty": qty, "pid": pid})

                    # E. Insertar Venta
                    insert_query = text("""
                        INSERT INTO sales 
                        (user_id, product_id, client_id, channel_id, invoice_id, 
                         quantity, total_amount, cogs_total, 
                         sale_date, discount_amount, fee_amount, notes,
                         payment_method, cash_received, change_returned)
                        VALUES 
                        (:uid, :pid, :cli, :chan, :inv, 
                         :qty, :total, :cogs, 
                         :date, :disc, :fee, :notes,
                         :pm, :cr, :chg)
                    """)
                    conn.execute(insert_query, {
                        "uid": user_id, "pid": pid, "cli": client_id, "chan": channel_id, "inv": invoice_id,
                        "qty": qty, "total": line_final_amount, "cogs": total_cogs, "date": sale_date,
                        "disc": item_disc, "fee": total_fees_cost, "notes": global_notes,
                        "pm": payment_method, "cr": float(cash_rec), "chg": float(change_ret)
                    })

        return True, f"Venta registrada. Ticket #{invoice_id}"

    except Exception as e:
        print(f"Error register_sale: {e}")
        return False, f"Error: {e}"
    
# 4. NUEVA FUNCIÓN: BORRAR TICKET COMPLETO
# database.py - REEMPLAZAR esta función
def delete_ticket(invoice_id, user_id):
    """Borra todas las ventas asociadas a un invoice_id, restaura stock y devuelve pedidos a 'Listo'."""
    try:
        with engine.connect() as conn:
            with conn.begin():
                # 1. Obtener items para restaurar stock
                items = conn.execute(text("""
                    SELECT product_id, quantity FROM sales 
                    WHERE invoice_id = :inv AND user_id = :uid
                """), {"inv": invoice_id, "uid": user_id}).fetchall()
                
                if not items: return False, f"Ticket '{invoice_id}' no encontrado."

                # 2. Restaurar stock de productos
                for pid, qty in items:
                    conn.execute(text("UPDATE products SET stock = stock + :q WHERE product_id = :p"), {"q": qty, "p": pid})
                
                # 3. LÓGICA DE REVERSIÓN DE PEDIDOS
                # Si el ID empieza con P-, extraemos el ID del pedido (ej: P-125 -> 125)
                if str(invoice_id).startswith("P-"):
                    try:
                        order_id_str = str(invoice_id).replace("P-", "")
                        order_id = int(order_id_str)
                        
                        # Regresar el pedido al estado 'Listo'
                        conn.execute(text("""
                            UPDATE orders SET status = 'Listo' 
                            WHERE order_id = :oid AND user_id = :uid
                        """), {"oid": order_id, "uid": user_id})
                    except Exception as ex:
                        pass
                # 4. Borrar las filas de la venta
                conn.execute(text("DELETE FROM sales WHERE invoice_id = :inv AND user_id = :uid"), {"inv": invoice_id, "uid": user_id})
        
        return True, "Venta anulada. Stock restaurado y pedido regresado a 'Listo'."
    except Exception as e:
        print(f"Error al anular ticket: {e}")
        return False, f"Error al anular: {e}"

def update_ticket_sale(invoice_id, user_id, payment_method, cash_received, notes, 
                       sale_date, client_id, channel_id, items_updates):
    """
    Actualiza la información COMPLETA de un ticket.
    items_updates: [{'sale_id': 1, 'new_qty': 5, 'new_disc': 10}, ...]
    """
    try:
        with engine.connect() as conn:
            with conn.begin():
                # 1. Preparar fecha
                if isinstance(sale_date, str):
                    sale_date = pd.to_datetime(sale_date).to_pydatetime()
                
                # Obtener info del canal para recalcular comisiones
                chan_pct, chan_fixed = 0, 0
                if channel_id:
                    res_chan = conn.execute(text("SELECT commission_percent, commission_fixed FROM channels WHERE channel_id = :cid"), {"cid": channel_id}).fetchone()
                    if res_chan:
                        chan_pct, chan_fixed = float(res_chan[0] or 0) / 100, float(res_chan[1] or 0)

                # 2. Actualizar ítems individuales
                for update in items_updates:
                    sid = update['sale_id']
                    new_q = float(update['new_qty'])
                    new_disc = float(update.get('new_disc', 0))
                    
                    # Info actual para stock y precio base
                    res = conn.execute(text("""
                        SELECT product_id, channel_id, quantity, total_amount, cogs_total, discount_amount
                        FROM sales WHERE sale_id = :sid AND user_id = :uid 
                        FOR UPDATE
                    """), {"sid": sid, "uid": user_id}).fetchone()
                    
                    if not res: continue
                    pid, old_chan_id, old_q, old_total, old_cogs, old_disc = res
                    
                    # Precio base original = (total + disc) / q
                    unit_price = (float(old_total) + float(old_disc)) / float(old_q) if old_q > 0 else 0
                    unit_cost = float(old_cogs) / float(old_q) if old_q > 0 else 0
                    
                    new_total = (unit_price * new_q) - new_disc
                    new_cogs = unit_cost * new_q
                    new_fee = (new_total * chan_pct) + chan_fixed if new_total > 0 else 0
                    
                    # Actualizar fila
                    conn.execute(text("""
                        UPDATE sales 
                        SET quantity = :nq, total_amount = :ntot, cogs_total = :ncogs, 
                            discount_amount = :ndisc, fee_amount = :nfee,
                            sale_date = :sdate, client_id = :clid, channel_id = :chid
                        WHERE sale_id = :sid
                    """), {
                        "nq": new_q, "ntot": new_total, "ncogs": new_cogs, "nfee": new_fee,
                        "ndisc": new_disc, "sdate": sale_date,
                        "clid": client_id, "chid": channel_id, "sid": sid
                    })
                    
                    # AJUSTE DE STOCK
                    # Caso A: Mismo canal
                    if old_chan_id == channel_id:
                        diff_q = new_q - float(old_q)
                        if diff_q != 0:
                            is_phys = conn.execute(text("SELECT is_physical FROM channels WHERE channel_id = :cid"), {"cid": channel_id}).scalar() if channel_id else False
                            if is_phys:
                                conn.execute(text("UPDATE consignment_stock SET quantity = quantity - :diff WHERE product_id = :pid AND channel_id = :cid"), {"diff": diff_q, "pid": pid, "cid": channel_id})
                            else:
                                conn.execute(text("UPDATE products SET stock = stock - :diff WHERE product_id = :pid"), {"diff": diff_q, "pid": pid})
                    # Caso B: Cambio de canal (Movimiento de stock entre ubicaciones si aplica)
                    else:
                        # Regresar stock al origen viejo
                        is_old_phys = conn.execute(text("SELECT is_physical FROM channels WHERE channel_id = :cid"), {"cid": old_chan_id}).scalar() if old_chan_id else False
                        if is_old_phys:
                            conn.execute(text("UPDATE consignment_stock SET quantity = quantity + :q WHERE product_id = :pid AND channel_id = :cid"), {"q": old_q, "pid": pid, "cid": old_chan_id})
                        else:
                            conn.execute(text("UPDATE products SET stock = stock + :q WHERE product_id = :pid"), {"q": old_q, "pid": pid})
                        
                        # Quitar stock del nuevo destino
                        is_new_phys = conn.execute(text("SELECT is_physical FROM channels WHERE channel_id = :cid"), {"cid": channel_id}).scalar() if channel_id else False
                        if is_new_phys:
                            conn.execute(text("UPDATE consignment_stock SET quantity = quantity - :q WHERE product_id = :pid AND channel_id = :cid"), {"q": new_q, "pid": pid, "cid": channel_id})
                        else:
                            conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id = :pid"), {"q": new_q, "pid": pid})

                # 3. Recalcular metadatos globales del ticket
                ticket_total = conn.execute(text("SELECT SUM(total_amount) FROM sales WHERE invoice_id = :inv"), {"inv": invoice_id}).scalar() or 0
                new_change = max(0, float(cash_received) - float(ticket_total)) if payment_method == "Efectivo" else 0

                conn.execute(text("""
                    UPDATE sales 
                    SET payment_method = :pm, cash_received = :cr, change_returned = :chg,
                        notes = :nt, sale_date = :sd, client_id = :clid, channel_id = :chid
                    WHERE invoice_id = :inv AND user_id = :uid
                """), {
                    "pm": payment_method, "cr": float(cash_received), "chg": new_change, 
                    "nt": notes, "sd": sale_date, "clid": client_id, "chid": channel_id,
                    "inv": invoice_id, "uid": user_id
                })
        
        return True, "Venta actualizada correctamente."
    except Exception as e:
        print(f"Error update_ticket_sale: {e}")
        return False, f"Error: {e}"

# --- AGREGAR ESTA FUNCIÓN DE MIGRACIÓN AL FINAL O CERCA DE LAS OTRAS MIGRACIONES ---
def migrate_raw_materials_supplier():
    """Agrega la columna supplier_id a raw_materials si no existe."""
    sql = """
    ALTER TABLE raw_materials 
    ADD COLUMN IF NOT EXISTS supplier_id INTEGER REFERENCES suppliers(supplier_id) ON DELETE SET NULL;
    """
    try:
        with engine.connect() as conn:
            with conn.begin():
                conn.execute(text(sql))
    except Exception as e:
        print(f"Nota migración insumos: {e}")

# Ejecutar la migración al cargar el archivo
try:
    migrate_raw_materials_supplier()
except:
    pass

# --- ACTUALIZAR ESTA FUNCIÓN (LOAD) ---
def load_raw_materials(user_id, include_inactive=False):
    """Carga materias primas con el nombre del proveedor (LEFT JOIN)."""
    params = {"user_id": int(user_id)}
    
    # SQL Actualizado con JOIN
    sql = """
        SELECT rm.*, s.name as supplier_name 
        FROM raw_materials rm
        LEFT JOIN suppliers s ON rm.supplier_id = s.supplier_id
        WHERE rm.user_id = :user_id
    """
    
    if not include_inactive:
        sql += " AND rm.is_active = TRUE"
    sql += " ORDER BY rm.name"
    
    query = text(sql)
    df = pd.read_sql(query, engine, params=params)
    
    numeric_cols = ['current_stock', 'average_cost', 'alert_threshold']
    for col in numeric_cols:
         if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors='coerce').fillna(0)
    return df

# --- AGREGAR ESTA FUNCIÓN (HELPER PARA DROPDOWN) ---
def get_supplier_options(user_id):
    """Obtiene proveedores para dropdown."""
    try:
        query = text("SELECT supplier_id as value, name as label FROM suppliers WHERE user_id = :uid ORDER BY name")
        df = pd.read_sql(query, engine, params={"uid": int(user_id)})
        return df.to_dict('records')
    except:
        return []

# --- ACTUALIZAR ESTA FUNCIÓN (ADD) ---
def add_raw_material(data, user_id):
    """Añade o reactiva una materia prima."""
    user_id = int(user_id)
    material_name = data['name']
    
    # Validar supplier_id
    supplier_id = data.get('supplier_id')
    if supplier_id == '' or supplier_id == 'null': supplier_id = None

    existing_query = text("SELECT material_id, is_active FROM raw_materials WHERE user_id = :user_id AND lower(name) = lower(:name)")
    
    try:
        with engine.connect() as connection:
            with connection.begin():
                existing_result = connection.execute(existing_query, {"user_id": user_id, "name": material_name}).fetchone()

                if existing_result:
                    material_id, is_active = existing_result
                    if is_active:
                        return False, f"Error: El insumo '{material_name}' ya existe."
                    else:
                        # Reactivar
                        update_query = text("""
                            UPDATE raw_materials
                            SET unit_measure = :unit_measure,
                                current_stock = :current_stock,
                                average_cost = :average_cost,
                                alert_threshold = :alert_threshold,
                                supplier_id = :supplier_id,
                                is_active = TRUE
                            WHERE material_id = :material_id AND user_id = :user_id
                        """)
                        # Pasamos los datos combinados
                        params = {**data, "supplier_id": supplier_id, "material_id": material_id, "user_id": user_id}
                        connection.execute(update_query, params)
                        return True, f"Insumo '{material_name}' reactivado."

                # Insertar nuevo (AQUÍ ESTABA EL ERROR: FALTABA PASAR is_active)
                insert_query = text("""
                    INSERT INTO raw_materials (name, unit_measure, current_stock, average_cost, alert_threshold, supplier_id, user_id, is_active)
                    VALUES (:name, :unit_measure, :current_stock, :average_cost, :alert_threshold, :supplier_id, :user_id, :is_active)
                """)
                # Preparamos el diccionario final incluyendo is_active explícitamente
                params = {
                    "name": data['name'],
                    "unit_measure": data['unit_measure'],
                    "current_stock": data['current_stock'],
                    "average_cost": data['average_cost'],
                    "alert_threshold": data['alert_threshold'],
                    "supplier_id": supplier_id,
                    "user_id": user_id,
                    "is_active": True  # <--- ESTA ES LA CORRECCIÓN DEL ERROR SQL
                }
                connection.execute(insert_query, params)

            return True, f"Insumo '{data['name']}' guardado exitosamente."

    except Exception as e:
        print(f"Error en add_raw_material: {e}")
        return False, f"Error BD: {e}"




# --- ACTUALIZAR ESTA FUNCIÓN (UPDATE) ---
def update_raw_material(material_id, data, user_id):
    """Actualiza datos manuales de un insumo."""
    try:
        supplier_id = data.get('supplier_id')
        if supplier_id == '' or supplier_id == 'null': supplier_id = None
        
        with engine.connect() as connection:
            with connection.begin():
                query = text("""
                    UPDATE raw_materials
                    SET name = :name, unit_measure = :unit_measure, 
                        alert_threshold = :alert_threshold,
                        current_stock = :current_stock, 
                        average_cost = :average_cost, 
                        supplier_id = :supplier_id
                    WHERE material_id = :material_id AND user_id = :user_id
                """)
                params = {**data, "supplier_id": supplier_id, "material_id": int(material_id), "user_id": int(user_id)}
                connection.execute(query, params)
        return True, "Actualizado correctamente."
    except Exception as e:
        print(f"Error update material: {e}")
        raise e
    

# --- AGREGAR AL FINAL DE database.py ---
# database.py (Fragmentos a actualizar/agregar)

# ... imports existentes ...

# 1. MIGRACIÓN: Agregar columna is_test_user
def migrate_users_table_test_flag():
    """Agrega la columna is_test_user a la tabla users si no existe."""
    sql = "ALTER TABLE users ADD COLUMN IF NOT EXISTS is_test_user BOOLEAN DEFAULT FALSE;"
    try:
        with engine.connect() as conn:
            conn.execute(text(sql))
            conn.commit()
    except Exception as e:
        print(f"Nota migración usuarios: {e}")

try:
    migrate_users_table_test_flag()
except:
    pass

# 2. ACTUALIZAR: get_all_users (Ahora trae la última actividad real)
def get_all_users():
    """
    Obtiene todos los usuarios y calcula su última fecha de actividad real (Venta o Gasto).
    """
    sql = """
        WITH last_sale AS (
            SELECT user_id, MAX(sale_date) as ls FROM sales GROUP BY user_id
        ),
        last_expense AS (
            SELECT user_id, MAX(expense_date) as le FROM expenses GROUP BY user_id
        )
        SELECT 
            u.*,
            GREATEST(ls.ls, le.le) as last_activity_date
        FROM users u
        LEFT JOIN last_sale ls ON u.id = ls.user_id
        LEFT JOIN last_expense le ON u.id = le.user_id
        ORDER BY u.id
    """
    return pd.read_sql(text(sql), engine, parse_dates=['first_login', 'last_block_change', 'subscription_end_date', 'last_activity_date'])

# 3. ACTUALIZAR: create_user (Acepta is_test_user)
def create_user(username, hashed_password, is_admin, subscription_end_date, is_test_user=False):
    user_df = pd.DataFrame([{
        'username': username,
        'password': hashed_password,
        'must_change_password': True,
        'is_blocked': False,
        'is_admin': is_admin,
        'is_test_user': is_test_user, # <--- Nuevo campo
        'subscription_end_date': subscription_end_date
    }])
    try:
        user_df.to_sql('users', engine, if_exists='append', index=False)
        return True, f"¡Usuario '{username}' creado con éxito!"
    except Exception as e:
        print(f"Error al crear usuario: {e}")
        return False, "Error: El nombre de usuario ya existe o hubo un problema."

# 4. NUEVO: Cambiar estado de prueba
def toggle_user_test_status(user_id, is_test):
    with engine.connect() as connection:
        query = text("UPDATE users SET is_test_user = :is_test WHERE id = :uid")
        connection.execute(query, {"is_test": is_test, "uid": int(user_id)})
        connection.commit()

# 5. ACTUALIZAR BI: Filtrar usuarios de prueba en los reportes
def get_user_activity_summary():
    # Agregamos WHERE u.is_test_user = FALSE
    sql = """
    SELECT 
        u.username,
        u.first_login,
        COUNT(DISTINCT s.sale_id) as total_ventas,
        COALESCE(SUM(s.total_amount), 0) as dinero_procesado,
        MAX(s.sale_date) as ultima_venta
    FROM users u
    LEFT JOIN sales s ON u.id = s.user_id
    WHERE u.is_test_user = FALSE  -- <--- FILTRO IMPORTANTE
    GROUP BY u.id, u.username, u.first_login
    ORDER BY total_ventas DESC
    """
    return pd.read_sql(text(sql), engine)

def get_daily_active_users():
    # Filtramos usuarios de prueba en la subconsulta
    sql = """
    WITH activity AS (
        SELECT s.user_id, DATE(s.sale_date) as fecha 
        FROM sales s 
        JOIN users u ON s.user_id = u.id 
        WHERE u.is_test_user = FALSE
        
        UNION
        
        SELECT e.user_id, DATE(e.expense_date) as fecha 
        FROM expenses e
        JOIN users u ON e.user_id = u.id 
        WHERE u.is_test_user = FALSE
    )
    SELECT fecha, COUNT(DISTINCT user_id) as usuarios_activos
    FROM activity
    GROUP BY fecha
    ORDER BY fecha ASC
    """
    return pd.read_sql(text(sql), engine)

# --- AGREGAR AL FINAL DE database.py ---

def purge_specific_user_data(user_id, data_type):
    """
    Elimina todos los registros de una tabla específica para un usuario.
    data_type opciones: 'ventas', 'gastos', 'pedidos', 'productos', 'insumos'
    """
    uid = int(user_id)
    
    # Mapeo de nombre amigable -> (Nombre Tabla, Tablas Dependientes para borrar antes)
    # Ejemplo: Para borrar productos, primero hay que borrar ventas y recetas que los usan
    table_map = {
        "ventas": ("sales", []),
        "gastos": ("expenses", []),
        "pedidos": ("orders", []),
        "productos": ("products", ["sales", "orders", "product_materials"]), # Cascading manual
        "insumos": ("raw_materials", ["product_materials", "material_purchases"]),
        "clientes": ("clients", ["sales"]),
        "proveedores": ("suppliers", ["raw_materials"]),
    }
    
    if data_type not in table_map:
        return False, "Tipo de datos no válido."

    main_table, dependencies = table_map[data_type]

    try:
        with engine.connect() as conn:
            with conn.begin():
                # 1. Borrar dependencias primero (para evitar errores de Foreign Key)
                for dep_table in dependencies:
                    conn.execute(text(f"DELETE FROM {dep_table} WHERE user_id = :uid"), {"uid": uid})
                
                # 2. Borrar la tabla principal
                result = conn.execute(text(f"DELETE FROM {main_table} WHERE user_id = :uid"), {"uid": uid})
                rows_deleted = result.rowcount
                
        return True, f"Se eliminaron {rows_deleted} registros de {data_type} (y sus dependencias)."
    
    except Exception as e:
        print(f"Error purging data: {e}")
        return False, f"Error en base de datos: {e}"

# --- 1. AGREGAR ESTA MIGRACIÓN AL FINAL DE database.py (O junto a las otras) ---
def migrate_purchases_supplier_id():
    """Agrega columna supplier_id a material_purchases."""
    sql = """
    ALTER TABLE material_purchases 
    ADD COLUMN IF NOT EXISTS supplier_id INTEGER REFERENCES suppliers(supplier_id) ON DELETE SET NULL;
    """
    try:
        with engine.connect() as conn:
            with conn.begin():
                conn.execute(text(sql))
    except Exception as e:
        print(f"Nota migración compras: {e}")

# Ejecutar migración
try:
    migrate_purchases_supplier_id()
except:
    pass


# --- 2. REEMPLAZAR ESTA FUNCIÓN EN database.py ---
def add_material_purchase(data, user_id):
    """Registra compra usando supplier_id y actualiza stock/costo."""
    user_id = int(user_id)
    material_id = int(data['material_id'])
    quantity_purchased = float(data['quantity_purchased'])
    total_cost = float(data['total_cost'])
    purchase_date = data['purchase_date']
    
    # Validar supplier_id (puede ser None o vacío)
    supplier_id = data.get('supplier_id')
    if supplier_id == '' or supplier_id == 'null': supplier_id = None

    if quantity_purchased <= 0 or total_cost < 0:
        return False, "Cantidad y costo deben ser válidos."

    cost_per_unit_purchased = total_cost / quantity_purchased if quantity_purchased > 0 else 0

    try:
        with engine.connect() as connection:
            with connection.begin():
                # 1. Obtener stock y costo actual (bloqueo)
                get_material = text("SELECT current_stock, average_cost FROM raw_materials WHERE material_id = :mid AND user_id = :uid FOR UPDATE")
                cur = connection.execute(get_material, {"mid": material_id, "uid": user_id}).fetchone()
                
                if not cur: raise ValueError("Insumo no encontrado.")
                
                cur_stock = float(cur[0])
                cur_avg = float(cur[1])

                # 2. Calcular Ponderado
                new_stock = cur_stock + quantity_purchased
                if new_stock > 0:
                    new_avg = ((cur_stock * cur_avg) + total_cost) / new_stock
                else:
                    new_avg = cost_per_unit_purchased

                # 3. Actualizar Insumo
                connection.execute(text("""
                    UPDATE raw_materials SET current_stock = :s, average_cost = :c 
                    WHERE material_id = :m AND user_id = :u
                """), {"s": new_stock, "c": new_avg, "m": material_id, "u": user_id})

                # 4. Insertar Historial (AHORA CON SUPPLIER_ID)
                # Nota: Dejamos la columna antigua 'supplier' como NULL o podrías poner el nombre si quisieras duplicar data.
                # Aquí usaremos supplier_id que es lo correcto.
                connection.execute(text("""
                    INSERT INTO material_purchases 
                    (material_id, quantity_purchased, total_cost, purchase_date, supplier_id, notes, user_id)
                    VALUES (:mid, :qty, :cost, :date, :sid, :notes, :uid)
                """), {
                    "mid": material_id, "qty": quantity_purchased, "cost": total_cost, 
                    "date": purchase_date, "sid": supplier_id, "notes": data.get('notes'), "uid": user_id
                })

            return True, "Stock añadido y costo recalculado."

    except Exception as e:
        print(f"Error add_purchase: {e}")
        return False, f"Error BD: {e}"

def validate_and_deduct_materials(connection, bom_list, production_qty, user_id):
    """
    Valida si hay stock suficiente de insumos para la cantidad de productos a crear/producir
    y realiza la resta. Lanza ValueError si no alcanza.
    """
    if not bom_list or production_qty <= 0:
        return # Nada que restar
    
    user_id = int(user_id)
    
    # 1. Obtener IDs necesarios
    material_ids = [item['material_id'] for item in bom_list]
    
    # 2. Consultar stock actual (Bloqueando filas para evitar condiciones de carrera)
    # Usamos execute con parámetros directos
    query = text("SELECT material_id, name, current_stock FROM raw_materials WHERE material_id = ANY(:ids) AND user_id = :uid FOR UPDATE")
    result = connection.execute(query, {"ids": material_ids, "uid": user_id}).fetchall()
    
    stock_map = {row[0]: {'name': row[1], 'stock': float(row[2])} for row in result}
    
    # 3. Verificar y Restar
    for item in bom_list:
        mid = item['material_id']
        # Cuánto necesito por unidad * cuántas unidades voy a crear
        needed_total = float(item['quantity']) * float(production_qty)
        
        if mid not in stock_map:
            raise ValueError(f"El insumo ID {mid} no existe o no está disponible.")
            
        current = stock_map[mid]['stock']
        name = stock_map[mid]['name']
        
        if current < needed_total:
            raise ValueError(f"Stock insuficiente de '{name}'. Tienes {current:g}, necesitas {needed_total:g} para crear {production_qty} productos.")
            
        # Ejecutar resta
        update_sql = text("UPDATE raw_materials SET current_stock = current_stock - :qty WHERE material_id = :mid")
        connection.execute(update_sql, {"qty": needed_total, "mid": mid})

# --- EN database.py: AGREGAR ESTAS FUNCIONES ---

def get_product_stock_and_recipe(connection, product_id, user_id):
    """Obtiene el stock actual y la receta (BOM) de un producto."""
    # 1. Stock Actual
    stock = connection.execute(text("SELECT stock FROM products WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id}).scalar()
    
    # 2. Receta
    recipe = connection.execute(text("SELECT material_id, quantity_used FROM product_materials WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id}).fetchall()
    recipe_dict = {row[0]: float(row[1]) for row in recipe}
    
    return float(stock or 0), recipe_dict

def restore_materials_for_product(connection, recipe_dict, quantity_to_restore, user_id):
    """Devuelve los insumos al inventario (Suma stock)."""
    if not recipe_dict or quantity_to_restore <= 0: return
    
    for mid, qty_per_unit in recipe_dict.items():
        total_restore = qty_per_unit * quantity_to_restore
        connection.execute(text("UPDATE raw_materials SET current_stock = current_stock + :q WHERE material_id = :m AND user_id = :u"), 
                           {"q": total_restore, "m": mid, "u": user_id})

def delete_product_with_restore(product_id, user_id):
    """Borra producto y DEVUELVE sus insumos al stock."""
    with engine.connect() as conn:
        with conn.begin():
            # 1. Obtener datos antes de borrar
            current_stock, recipe = get_product_stock_and_recipe(conn, product_id, user_id)
            
            # 2. Restaurar Insumos (Solo si hay stock positivo)
            if current_stock > 0 and recipe:
                restore_materials_for_product(conn, recipe, current_stock, user_id)
            
            # 3. Borrado lógico del producto
            conn.execute(text("UPDATE products SET is_active = FALSE WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id})

def register_product_waste(product_id, quantity, reason, user_id):
    """
    Descarta producto (Merma). 
    - Resta stock del producto.
    - NO restaura insumos (se pierde la inversión).
    - Registra el motivo (Opcional: podrías guardar esto en una tabla de mermas, por ahora solo resta stock).
    """
    with engine.connect() as conn:
        with conn.begin():
            # Verificar stock
            curr = conn.execute(text("SELECT stock FROM products WHERE product_id = :p FOR UPDATE"), {"p": product_id}).scalar()
            if curr < quantity:
                raise ValueError(f"No puedes botar {quantity}, solo tienes {curr}.")
            
            # Restar stock (Sin restaurar insumos)
            conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id = :p AND user_id = :u"), 
                         {"q": quantity, "p": product_id, "u": user_id})
            
            # (Opcional) Aquí podrías insertar en una tabla 'losses' o 'expenses' el costo perdido.
            return True
# --- AGREGAR AL FINAL DE database.py ---

def get_product_stock_and_recipe(connection, product_id, user_id):
    """Obtiene el stock actual y la receta (BOM) de un producto."""
    # 1. Stock Actual
    stock = connection.execute(text("SELECT stock FROM products WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id}).scalar()
    
    # 2. Receta
    recipe = connection.execute(text("SELECT material_id, quantity_used FROM product_materials WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id}).fetchall()
    recipe_dict = {row[0]: float(row[1]) for row in recipe}
    
    return float(stock or 0), recipe_dict

def restore_materials_for_product(connection, recipe_dict, quantity_to_restore, user_id):
    """Devuelve los insumos al inventario (Suma stock)."""
    if not recipe_dict or quantity_to_restore <= 0: return
    
    for mid, qty_per_unit in recipe_dict.items():
        total_restore = qty_per_unit * quantity_to_restore
        connection.execute(text("UPDATE raw_materials SET current_stock = current_stock + :q WHERE material_id = :m AND user_id = :u"), 
                           {"q": total_restore, "m": mid, "u": user_id})

def delete_product_with_restore(product_id, user_id):
    """Borra producto y DEVUELVE sus insumos al stock."""
    with engine.connect() as conn:
        with conn.begin():
            current_stock, recipe = get_product_stock_and_recipe(conn, product_id, user_id)
            if current_stock > 0 and recipe:
                restore_materials_for_product(conn, recipe, current_stock, user_id)
            conn.execute(text("UPDATE products SET is_active = FALSE WHERE product_id = :p AND user_id = :u"), {"p": product_id, "u": user_id})

def register_product_waste(product_id, quantity, reason, user_id):
    """Descarta producto (Merma) sin restaurar insumos."""
    with engine.connect() as conn:
        with conn.begin():
            curr = conn.execute(text("SELECT stock FROM products WHERE product_id = :p FOR UPDATE"), {"p": product_id}).scalar()
            if curr < quantity:
                raise ValueError(f"No puedes botar {quantity}, solo tienes {curr}.")
            conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id = :p AND user_id = :u"), 
                         {"q": quantity, "p": product_id, "u": user_id})

# --- 1. AGREGAR ESTA FUNCIÓN DE CREACIÓN DE TABLAS (Mermas) ---
def create_loss_tables_if_not_exists():
    sql = """
    -- TABLA CATEGORIAS DE MERMA (Razones)
    CREATE TABLE IF NOT EXISTS loss_reasons (
        reason_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        is_active BOOLEAN DEFAULT TRUE,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );

    -- TABLA REGISTRO DE MERMAS
    CREATE TABLE IF NOT EXISTS inventory_losses (
        loss_id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        item_type TEXT NOT NULL, -- 'product' o 'material'
        item_id INTEGER,         -- ID del producto o insumo
        item_name TEXT,          -- Guardamos nombre por si se borra el item original
        reason_id INTEGER REFERENCES loss_reasons(reason_id),
        quantity NUMERIC NOT NULL,
        unit_cost NUMERIC NOT NULL,
        total_loss NUMERIC NOT NULL,
        loss_date TIMESTAMP DEFAULT NOW(),
        notes TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    );
    """
    with engine.connect() as conn:
        conn.execute(text(sql))
        conn.commit()

# Ejecutar al inicio
try:
    create_loss_tables_if_not_exists()
except:
    pass


# --- 2. FUNCIONES PARA CATEGORÍAS DE MERMA ---

def get_loss_reasons(user_id):
    """Obtiene razones de merma activas."""
    try:
        # Usamos COALESCE por si acaso hay nulos en la columna is_active
        query = text("SELECT reason_id as value, name as label FROM loss_reasons WHERE user_id = :uid AND COALESCE(is_active, TRUE) = TRUE ORDER BY name")
        df = pd.read_sql(query, engine, params={"uid": int(user_id)})
        return df.to_dict('records')
    except Exception as e:
        print(f"Error get_loss_reasons: {e}")
        return []

def add_loss_reason_strict(name, user_id):
    """Crea una razón de merma (ej: Dañado, Regalado)."""
    clean_name = name.strip()
    uid = int(user_id)
    with engine.connect() as conn:
        with conn.begin():
            # Verificar existencia
            check = conn.execute(text("SELECT reason_id, is_active FROM loss_reasons WHERE user_id=:u AND LOWER(name)=LOWER(:n)"), {"u":uid, "n":clean_name}).fetchone()
            if check:
                if check.is_active: return False, "Esa razón ya existe."
                else:
                    conn.execute(text("UPDATE loss_reasons SET is_active=TRUE, name=:n WHERE reason_id=:id"), {"n":clean_name, "id":check.reason_id})
                    return True, "Razón reactivada."
            
            # Insertar
            conn.execute(text("INSERT INTO loss_reasons (user_id, name, is_active) VALUES (:u, :n, TRUE)"), {"u":uid, "n":clean_name})
            return True, "Razón creada."

def seed_default_loss_reasons(user_id):
    """Crea las categorías por defecto si no existen."""
    defaults = ["Dañado", "Caducado", "Perdido", "Regalado"]
    for d in defaults:
        add_loss_reason_strict(d, user_id)


# --- 3. FUNCIÓN PRINCIPAL: REGISTRAR MERMA (Productos o Insumos) ---

def register_inventory_loss(user_id, item_type, item_id, quantity, reason_id, notes=""):
    """
    Resta stock, registra la pérdida financiera y guarda el histórico.
    item_type: 'product' o 'material'
    """
    uid = int(user_id)
    qty = float(quantity)
    
    try:
        with engine.connect() as conn:
            with conn.begin():
                cost_at_moment = 0
                item_name = ""

                if item_type == 'product':
                    # 1. Obtener datos Producto
                    row = conn.execute(text("SELECT name, cost, stock FROM products WHERE product_id=:id AND user_id=:u FOR UPDATE"), {"id":item_id, "u":uid}).fetchone()
                    if not row: raise ValueError("Producto no encontrado.")
                    if row.stock < qty: raise ValueError(f"Stock insuficiente ({row.stock}).")
                    
                    item_name = row.name
                    cost_at_moment = float(row.cost)
                    
                    # 2. Restar Stock Producto
                    conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id=:id"), {"q":qty, "id":item_id})

                elif item_type == 'material':
                    # 1. Obtener datos Insumo
                    row = conn.execute(text("SELECT name, average_cost, current_stock FROM raw_materials WHERE material_id=:id AND user_id=:u FOR UPDATE"), {"id":item_id, "u":uid}).fetchone()
                    if not row: raise ValueError("Insumo no encontrado.")
                    if row.current_stock < qty: raise ValueError(f"Stock insuficiente ({row.current_stock}).")

                    item_name = row.name
                    cost_at_moment = float(row.average_cost)

                    # 2. Restar Stock Insumo
                    conn.execute(text("UPDATE raw_materials SET current_stock = current_stock - :q WHERE material_id=:id"), {"q":qty, "id":item_id})

                # 3. Registrar Pérdida
                total_loss_val = cost_at_moment * qty
                
                conn.execute(text("""
                    INSERT INTO inventory_losses 
                    (user_id, item_type, item_id, item_name, reason_id, quantity, unit_cost, total_loss, notes)
                    VALUES (:u, :type, :iid, :name, :rid, :q, :uc, :tot, :notes)
                """), {
                    "u": uid, "type": item_type, "iid": item_id, "name": item_name,
                    "rid": int(reason_id), "q": qty, "uc": cost_at_moment, "tot": total_loss_val, "notes": notes
                })

        return True, f"Merma registrada. Pérdida: ${total_loss_val:,.2f}"

    except Exception as e:
        print(f"Error merma: {e}")
        return False, str(e)



# --- 4. ACTUALIZAR CÁLCULO FINANCIERO (Para que reste ganancia) ---
# Busca tu función 'calculate_financials' existente y REEMPLÁZALA o MODIFÍCALA así:

# --- EN database.py: REEMPLAZA LA FUNCIÓN calculate_financials ---

def calculate_financials(start, end, uid, see_all=False):
    uid = int(uid)
    products = load_products(uid)
    
    # 1. Cargar Ventas, Gastos y Pérdidas
    if see_all:
        sales_df = load_sales(uid)
        expenses_df = load_expenses_detailed(uid)
        losses_query = text("SELECT * FROM inventory_losses WHERE user_id = :u")
        losses_df = pd.read_sql(losses_query, engine, params={"u": uid}, parse_dates=['loss_date'])
    else:
        sales_df = load_sales(uid, start, end)
        expenses_df = load_expenses_detailed(uid, start, end)
        
        # Reemplaza la carga de mermas por esta:
        l_sql = """
            SELECT * FROM inventory_losses 
            WHERE user_id = :u 
            AND (loss_date AT TIME ZONE 'UTC' AT TIME ZONE 'CST')::date 
            BETWEEN :start AND :end
        """
        l_params = {"u": uid, "start": start, "end": end}
        losses_df = pd.read_sql(text(l_sql), engine, params=l_params, parse_dates=['loss_date'])


    # 2. INICIALIZACIÓN CRÍTICA (Asegura que todas las claves existan)
    res = {
        "total_revenue": 0.0, "total_discounts": 0.0, "net_revenue": 0.0,
        "gross_profit": 0.0, "total_cogs": 0.0, "net_profit": 0.0,
        "num_sales": 0, "avg_ticket": 0.0, "net_margin": 0.0, 
        "total_expenses": 0.0, "total_fees": 0.0,
        "unidades_vendidas": 0, "gross_margin": 0.0, 
        "total_losses": 0.0, 
        "sales_df": sales_df, 
        "expenses_df": expenses_df, 
        "losses_df": losses_df,
        "merged_df": pd.DataFrame() # <--- CLAVE: Inicialización de merged_df
    }

    # 3. PROCESAMIENTO DE VENTAS
    if not sales_df.empty:
        # Asegurar columnas numéricas
        cols = ['total_amount', 'discount_amount', 'fee_amount', 'cogs_total', 'quantity']
        for c in cols: sales_df[c] = pd.to_numeric(sales_df[c], errors='coerce').fillna(0)
        
        sales_df.dropna(subset=cols, inplace=True)
        
        res["num_sales"] = len(sales_df)
        res["unidades_vendidas"] = int(sales_df['quantity'].sum())
        res["total_cogs"] = float(sales_df['cogs_total'].sum())
        res["total_revenue"] = float(sales_df['total_amount'].sum())
        res["total_discounts"] = float(sales_df['discount_amount'].sum())
        res["total_fees"] = float(sales_df['fee_amount'].sum())
        res["net_revenue"] = res["total_revenue"] - res["total_discounts"]
        res["gross_profit"] = res["net_revenue"] - res["total_cogs"]
        
        # Merge con productos para análisis de categorías/clientes (requerido por dashboard.py)
        if not products.empty:
            for c in ['price', 'cost', 'stock', 'alert_threshold']: products[c] = pd.to_numeric(products[c], errors='coerce')
            res["merged_df"] = pd.merge(sales_df, products, on='product_id', how='left')


    # 4. PROCESAMIENTO DE GASTOS Y PÉRDIDAS
    if not expenses_df.empty:
         expenses_df['amount'] = pd.to_numeric(expenses_df['amount'], errors='coerce').fillna(0)
         res["total_expenses"] = float(expenses_df['amount'].sum())
    
    if not losses_df.empty:
        losses_df['total_loss'] = pd.to_numeric(losses_df['total_loss'], errors='coerce').fillna(0)
        res["total_losses"] = float(losses_df['total_loss'].sum())

    # 5. CÁLCULO FINAL
    # Net Profit = Gross Profit - Gastos Operativos - Comisiones - MERMAS
    res["net_profit"] = res["gross_profit"] - res["total_expenses"] - res["total_fees"] - res["total_losses"]
    
    # Métricas
    res["avg_ticket"] = res["net_revenue"] / res["num_sales"] if res["num_sales"] > 0 else 0
    res["net_margin"] = (res["net_profit"] / res["net_revenue"] * 100) if res["net_revenue"] != 0 else 0
    res["gross_margin"] = (res["gross_profit"] / res["net_revenue"] * 100) if res["net_revenue"] != 0 else 0
    
    return res

# --- EN database.py: AGREGAR ESTE BLOQUE DE EJECUCIÓN AL FINAL ---

# --- EN database.py: REEMPLAZA ESTE BLOQUE AL FINAL DEL ARCHIVO ---
# database.py - Agregar esto para crear las columnas faltantes

def migrate_sales_payment_info():
    """Agrega columnas para el método de pago y cambio."""
    queries = [
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS payment_method TEXT DEFAULT 'Efectivo'",
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS cash_received NUMERIC DEFAULT 0",
        "ALTER TABLE sales ADD COLUMN IF NOT EXISTS change_returned NUMERIC DEFAULT 0"
    ]
    try:
        with engine.connect() as conn:
            with conn.begin():
                for q in queries:
                    conn.execute(text(q))
    except Exception as e:
        print(f"Nota migración pagos: {e}")

# Ejecutar migración al importar
try:
    migrate_sales_payment_info()
except:
    pass


# --- MÓDULO CONSIGNACIONES (MULTI-ALMACÉN) ---

def create_consignment_tables():
    """Crea la tabla de stock en consignación."""
    sql = """
    CREATE TABLE IF NOT EXISTS consignment_stock (
        id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE CASCADE,
        channel_id INTEGER NOT NULL REFERENCES channels(channel_id) ON DELETE CASCADE,
        quantity INTEGER DEFAULT 0,
        updated_at TIMESTAMP DEFAULT NOW(),
        UNIQUE(user_id, product_id, channel_id) -- Evita duplicados
    );
    """
    with engine.connect() as conn:
        conn.execute(text(sql))
        conn.commit()

try:
    create_consignment_tables()
except:
    pass

def get_consignment_stock_overview(user_id):
    """Obtiene todo el stock: Bodega + Consignaciones para el Resumen."""
    # 1. Stock Bodega
    bodega = pd.read_sql(text("""
        SELECT p.name, 'Bodega Principal' as location, p.stock as quantity, p.price, (p.stock * p.cost) as investment
        FROM products p WHERE user_id = :uid AND is_active = TRUE
    """), engine, params={"uid": int(user_id)})
    
    # 2. Stock Consignaciones
    consign = pd.read_sql(text("""
        SELECT p.name, c.name as location, cs.quantity, p.price, (cs.quantity * p.cost) as investment
        FROM consignment_stock cs
        JOIN products p ON cs.product_id = p.product_id
        JOIN channels c ON cs.channel_id = c.channel_id
        WHERE cs.user_id = :uid AND cs.quantity > 0
    """), engine, params={"uid": int(user_id)})
    
    return pd.concat([bodega, consign])

def transfer_stock_to_consignment(product_id, channel_id, quantity, user_id):
    """Mueve stock de la Bodega Principal -> Consignación."""
    uid = int(user_id)
    qty = int(quantity)
    
    if qty <= 0: return False, "La cantidad debe ser mayor a 0."
    
    try:
        with engine.connect() as conn:
            with conn.begin():
                # 1. Verificar stock en bodega (Lock row)
                curr = conn.execute(text("SELECT stock, name FROM products WHERE product_id=:p AND user_id=:u FOR UPDATE"), {"p": product_id, "u": uid}).fetchone()
                if not curr: return False, "Producto no encontrado."
                if curr.stock < qty: return False, f"Stock insuficiente en bodega ({curr.stock})."
                
                # 2. Restar de Bodega
                conn.execute(text("UPDATE products SET stock = stock - :q WHERE product_id=:p"), {"q": qty, "p": product_id})
                
                # 3. Sumar/Crear en Consignación (Upsert)
                # Intentamos update, si no afecta filas, hacemos insert
                res = conn.execute(text("""
                    UPDATE consignment_stock SET quantity = quantity + :q 
                    WHERE product_id=:p AND channel_id=:c AND user_id=:u
                """), {"q": qty, "p": product_id, "c": channel_id, "u": uid})
                
                if res.rowcount == 0:
                    conn.execute(text("""
                        INSERT INTO consignment_stock (user_id, product_id, channel_id, quantity)
                        VALUES (:u, :p, :c, :q)
                    """), {"u": uid, "p": product_id, "c": channel_id, "q": qty})
                    
        return True, f"Se transfirieron {qty} unidades de '{curr.name}' exitosamente."
    except Exception as e:
        print(f"Error transfer: {e}")
        return False, str(e)

def get_consignment_alerts(user_id):
    """Busca productos con stock bajo en consignaciones."""
    sql = """
        SELECT p.name, c.name as location, cs.quantity 
        FROM consignment_stock cs
        JOIN products p ON cs.product_id = p.product_id
        JOIN channels c ON cs.channel_id = c.channel_id
        WHERE cs.user_id = :uid AND cs.quantity <= 5 AND cs.quantity > 0
    """
    return pd.read_sql(text(sql), engine, params={"uid": int(user_id)})

def get_full_stock_map(user_id):
    """
    Mapa completo para SALES.PY incluyendo categorías: 
    {prod_id: {'name': 'X', 'category': 'Cat', 'price': 10, 'main': 100, 'channels': {...}}}
    """
    uid = int(user_id)
    
    # 1. Cargar productos unidos con sus categorías
    sql_prods = """
        SELECT p.product_id, p.name, p.price, p.cost, p.stock, 
               COALESCE(c.name, 'Sin Categoría') as category_name
        FROM products p
        LEFT JOIN categories c ON p.category_id = c.category_id
        WHERE p.user_id = :u AND p.is_active = TRUE
    """
    prods = pd.read_sql(text(sql_prods), engine, params={"u": uid})
    
    mapping = {}
    for _, r in prods.iterrows():
        pid = int(r['product_id'])
        mapping[pid] = {
            'name': r['name'], 
            'category': r['category_name'], # <--- ESTO ES LO QUE FALTABA
            'price': float(r['price']), 
            'cost': float(r['cost']), 
            'main': int(r['stock']), 
            'channels': {}
        }
    
    # 2. Cargar stock en consignaciones
    try:
        cons = pd.read_sql(text("SELECT product_id, channel_id, quantity FROM consignment_stock WHERE user_id = :u"), engine, params={"u": uid})
        for _, r in cons.iterrows():
            pid = int(r['product_id'])
            cid = str(int(r['channel_id']))
            qty = int(r['quantity'])
            
            if pid in mapping:
                mapping[pid]['channels'][cid] = qty
    except: pass
    
    return mapping
def get_inventory_by_product_detailed(user_id):
    """
    Obtiene el stock total por producto y su desglose por ubicación.
    Retorna una lista de diccionarios estructurados para las cards.
    """
    uid = int(user_id)
    
    # 1. Obtener todos los productos activos y su stock en Bodega
    prods_df = pd.read_sql(text("""
        SELECT product_id, name, stock as main_stock, cost, price 
        FROM products 
        WHERE user_id = :u AND is_active = TRUE 
        ORDER BY name
    """), engine, params={"u": uid})
    
    # 2. Obtener todo el stock en consignaciones
    cons_df = pd.read_sql(text("""
        SELECT cs.product_id, c.name as location, cs.quantity 
        FROM consignment_stock cs
        JOIN channels c ON cs.channel_id = c.channel_id
        WHERE cs.user_id = :u AND cs.quantity > 0
    """), engine, params={"u": uid})
    
    summary = []
    for _, p in prods_df.iterrows():
        pid = p['product_id']
        
        # Filtrar ubicaciones para este producto
        locations = [{"place": "🏢 Bodega Principal", "qty": int(p['main_stock'])}]
        
        product_cons = cons_df[cons_df['product_id'] == pid]
        for _, c in product_cons.iterrows():
            locations.append({"place": f"📍 {c['location']}", "qty": int(c['quantity'])})
            
        total_qty = sum(loc['qty'] for loc in locations)
        
        summary.append({
            "name": p['name'],
            "total_qty": total_qty,
            "total_val": total_qty * float(p['cost']),
            "breakdown": locations
        })
        
    return summary


# --- database.py: MIGRACIÓN Y MEJORA DE CANALES ---

def migrate_channels_is_physical():
    """Agrega la columna is_physical para distinguir canales de venta vs puntos de stock."""
    sql = "ALTER TABLE channels ADD COLUMN IF NOT EXISTS is_physical BOOLEAN DEFAULT FALSE;"
    try:
        with engine.connect() as conn:
            with conn.begin():
                conn.execute(text(sql))
    except Exception as e:
        print(f"Nota migración canales: {e}")

# Ejecutar migración
try: migrate_channels_is_physical()
except: pass

# En database.py

def add_channel(data, user_id):
    """Crea un canal de venta estándar (No es un punto de stock físico)"""
    query = text("""
        INSERT INTO channels (user_id, name, commission_percent, commission_fixed, is_physical, is_active) 
        VALUES (:uid, :nm, :cp, :cf, FALSE, TRUE)
    """)
    params = {
        "uid": int(user_id), 
        "nm": data['name'], 
        "cp": float(data.get('commission_percent', 0)), 
        "cf": float(data.get('commission_fixed', 0))
    }
    with engine.begin() as conn:
        conn.execute(query, params)

# --- EN database.py ---

def delete_consignment_location(channel_id, user_id):
    """Borra un punto de consignación solo si no tiene stock."""
    try:
        with engine.connect() as conn:
            # 1. Verificar si hay stock de algún producto en ese canal
            check_stock = conn.execute(text("""
                SELECT SUM(quantity) FROM inventory_loss 
                WHERE channel_id = :cid AND user_id = :uid
            """), {"cid": channel_id, "uid": user_id}).scalar() or 0
            
            if check_stock > 0:
                return False, f"No se puede eliminar: Aún quedan {check_stock} unidades en este punto."
            
            # 2. Si no hay stock, proceder a borrar (o marcar como inactivo)
            conn.execute(text("DELETE FROM channels WHERE channel_id = :cid AND user_id = :uid"), 
                         {"cid": channel_id, "uid": user_id})
            conn.commit()
            return True, "Punto de consignación eliminado con éxito."
    except Exception as e:
        return False, str(e)

# ============================================================
# SERVICIOS
# ============================================================

def ensure_services_table():
    """Crea la tabla services y service_cost_items si no existen."""
    with engine.begin() as conn:
        conn.execute(text("""
            CREATE TABLE IF NOT EXISTS services (
                service_id   SERIAL PRIMARY KEY,
                user_id      INTEGER NOT NULL,
                name         VARCHAR(200) NOT NULL,
                description  TEXT,
                category_id  INTEGER REFERENCES categories(category_id),
                price        NUMERIC(12,2) NOT NULL DEFAULT 0,
                is_active    BOOLEAN NOT NULL DEFAULT TRUE,
                created_at   TIMESTAMPTZ DEFAULT NOW()
            )
        """))
        conn.execute(text("""
            CREATE TABLE IF NOT EXISTS service_cost_items (
                item_id     SERIAL PRIMARY KEY,
                service_id  INTEGER NOT NULL REFERENCES services(service_id) ON DELETE CASCADE,
                user_id     INTEGER NOT NULL,
                label       VARCHAR(200) NOT NULL,
                amount      NUMERIC(12,2) NOT NULL DEFAULT 0
            )
        """))

def load_services(user_id):
    return pd.read_sql(
        text("SELECT * FROM services WHERE user_id = :u AND is_active = TRUE ORDER BY name"),
        engine, params={"u": int(user_id)}
    )

def load_service_cost_items(service_id, user_id):
    return pd.read_sql(
        text("SELECT * FROM service_cost_items WHERE service_id = :s AND user_id = :u ORDER BY item_id"),
        engine, params={"s": int(service_id), "u": int(user_id)}
    )

def save_service(user_id, name, description, category_id, price, cost_items):
    """cost_items: lista de dicts {label, amount}"""
    with engine.begin() as conn:
        sid = conn.execute(text("""
            INSERT INTO services (user_id, name, description, category_id, price)
            VALUES (:u, :n, :d, :c, :p) RETURNING service_id
        """), {"u": int(user_id), "n": name, "d": description, "c": category_id, "p": float(price)}).scalar()
        for item in cost_items:
            conn.execute(text("""
                INSERT INTO service_cost_items (service_id, user_id, label, amount)
                VALUES (:s, :u, :l, :a)
            """), {"s": sid, "u": int(user_id), "l": item['label'], "a": float(item['amount'])})
    return sid

def update_service(service_id, user_id, name, description, category_id, price, cost_items):
    with engine.begin() as conn:
        conn.execute(text("""
            UPDATE services SET name=:n, description=:d, category_id=:c, price=:p
            WHERE service_id=:s AND user_id=:u
        """), {"n": name, "d": description, "c": category_id, "p": float(price), "s": int(service_id), "u": int(user_id)})
        conn.execute(text("DELETE FROM service_cost_items WHERE service_id=:s AND user_id=:u"),
                     {"s": int(service_id), "u": int(user_id)})
        for item in cost_items:
            conn.execute(text("""
                INSERT INTO service_cost_items (service_id, user_id, label, amount)
                VALUES (:s, :u, :l, :a)
            """), {"s": int(service_id), "u": int(user_id), "l": item['label'], "a": float(item['amount'])})

def delete_service(service_id, user_id):
    with engine.begin() as conn:
        conn.execute(text("UPDATE services SET is_active=FALSE WHERE service_id=:s AND user_id=:u"),
                     {"s": int(service_id), "u": int(user_id)})

def transfer_back_to_main(product_id, channel_id, qty, user_id):
    """Devuelve stock de un punto de venta a la bodega principal."""
    try:
        with engine.connect() as conn:
            with conn.begin():
                # 1. Verificar que el canal tenga esa cantidad
                current_qty = conn.execute(text("""
                    SELECT quantity FROM inventory_loss 
                    WHERE product_id = :pid AND channel_id = :cid AND user_id = :uid
                """), {"pid": product_id, "cid": channel_id, "uid": user_id}).scalar() or 0
                
                if current_qty < qty:
                    return False, "Cantidad insuficiente en el punto de venta."
                
                # 2. Restar del canal (inventory_loss en tu esquema actual maneja el stock de canales)
                conn.execute(text("""
                    UPDATE inventory_loss SET quantity = quantity - :q 
                    WHERE product_id = :pid AND channel_id = :cid AND user_id = :uid
                """), {"q": qty, "pid": product_id, "cid": channel_id, "uid": user_id})
                
                # 3. Sumar a la bodega principal (tabla products)
                conn.execute(text("""
                    UPDATE products SET stock = stock + :q 
                    WHERE product_id = :pid AND user_id = :uid
                """), {"q": qty, "pid": product_id, "uid": user_id})
                
                return True, "Stock devuelto a bodega con éxito."
    except Exception as e:
        return False, str(e)