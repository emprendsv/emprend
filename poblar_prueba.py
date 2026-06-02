import random
from datetime import datetime, timedelta
from sqlalchemy import text
from database import engine
from auth import set_password 

def crear_soleo_prueba():
    # ==============================================================================
    # 1. CONFIGURACIÓN DEL COMERCIO: SOLEO
    # ==============================================================================
    nombre_comercio = "Soleo" 
    # Pedimos un ingreso promedio para escalar los precios y gastos proporcionalmente
    avg_ingreso_mensual = float(input(f"¿Ingreso mensual promedio para {nombre_comercio}? (Ej: 3000): "))
    
    username = f"{nombre_comercio}_prueba"
    password_hasheada = set_password(nombre_comercio)
    
    # PRODUCTOS: Solo los nombres de los lentes
    lentes_vender = ["Eterno", "Roma", "Amara", "Sienna"]
    
    # Canales de venta típicos para lentes
    canales = ["Instagram", "WhatsApp", "Showroom", "Web"]
    pesos_canales = [0.40, 0.20, 0.30, 0.10] 
    
    # Métodos de pago
    pagos = ["Transferencia", "Efectivo", "Tarjeta"]
    pesos_pagos = [0.45, 0.30, 0.25]

    with engine.begin() as conn:
        # A. Crear Usuario
        conn.execute(text("DELETE FROM users WHERE username = :u"), {"u": username})
        user_id = conn.execute(text("""
            INSERT INTO users (username, password, display_name, is_admin, must_change_password, is_test_user)
            VALUES (:u, :p, :d, FALSE, FALSE, TRUE) RETURNING id
        """), {"u": username, "p": password_hasheada, "d": "Soleo Eyewear"}).scalar()

        # B. Proveedor Único, Clientes y Canales
        supp_id = conn.execute(text("INSERT INTO suppliers (user_id, name) VALUES (:u, :n) RETURNING supplier_id"), 
                               {"u": user_id, "n": "Proveedor 1"}).scalar()
        
        cli_ids = [conn.execute(text("INSERT INTO clients (user_id, name) VALUES (:u, :n) RETURNING client_id"), {"u": user_id, "n": n}).scalar() 
                   for n in ["Cliente General", "Ana Martínez", "Roberto Sosa", "Elena Peña"]]
        
        chan_ids = [conn.execute(text("INSERT INTO channels (user_id, name) VALUES (:u, :n) RETURNING channel_id"), {"u": user_id, "n": n}).scalar() 
                    for n in canales]
        
        reason_ids = [conn.execute(text("INSERT INTO loss_reasons (user_id, name) VALUES (:u, :n) RETURNING reason_id"), {"u": user_id, "n": n}).scalar() 
                      for n in ["Defecto de Fábrica", "Rayadura en Exhibición", "Cortesía/Influencer"]]

        # C. Categorías de Gasto
        gastos_data = {
            "Operativos": ["Alquiler Local/Showroom", "Luz e Internet", "Sueldos"],
            "Marketing": ["Publicidad Instagram", "Sesión de Fotos", "Influencers"],
            "Logística": ["Mensajería/Delivery", "Material de Envío"]
        }
        concept_map = {}
        for cat_n, concepts in gastos_data.items():
            cat_id = conn.execute(text("INSERT INTO expense_categories (user_id, name) VALUES (:u, :n) RETURNING expense_category_id"), {"u": user_id, "n": cat_n}).scalar()
            for con_n in concepts:
                concept_map[con_n] = conn.execute(text("INSERT INTO expense_concepts (user_id, expense_category_id, name) VALUES (:u, :cid, :n) RETURNING concept_id"), {"u": user_id, "cid": cat_id, "n": con_n}).scalar()

        # D. Productos e Insumos (Lentes, Estuche, Cloth, Sticker)
        prod_pool = []
        precio_unidad_ref = avg_ingreso_mensual / 60 # Asumimos un ticket promedio mayor que productos de higiene
        
        # Categoría única para los productos
        cat_id_lentes = conn.execute(text("INSERT INTO categories (user_id, name) VALUES (:u, 'Lentes de Sol') RETURNING category_id"), {"u": user_id}).scalar()

        for modelo in lentes_vender:
            # Definimos los 4 insumos para este modelo específico
            insumos_lente = [
                f"Pieza {modelo} (Montura/Lente)", 
                "Estuche Premium", 
                "Cloth de Microfibra", 
                "Sticker Decorativo"
            ]
            
            costo_total_acumulado = 0
            for ins_n in insumos_lente:
                # El lente como tal es más caro que los accesorios
                if "Pieza" in ins_n:
                    factor_costo = 0.25 # 25% del precio de venta es la pieza
                else:
                    factor_costo = 0.03 # Los accesorios son baratos
                
                c_unit = (precio_unidad_ref * factor_costo) * random.uniform(0.9, 1.1)
                costo_total_acumulado += c_unit
                
                conn.execute(text("""
                    INSERT INTO raw_materials (user_id, name, unit_measure, current_stock, average_cost, supplier_id)
                    VALUES (:u, :n, 'u', 150, :c, :sid)
                """), {"u": user_id, "n": ins_n, "c": c_unit, "sid": supp_id})
            
            p_price = precio_unidad_ref * random.uniform(1.8, 2.5) # Margen de ganancia de lentes
            pid = conn.execute(text("""
                INSERT INTO products (user_id, category_id, name, price, cost, stock)
                VALUES (:u, :cid, :n, :p, :co, 50) RETURNING product_id
            """), {"u": user_id, "cid": cat_id_lentes, "n": modelo, "p": p_price, "co": costo_total_acumulado}).scalar()
            
            prod_pool.append({"id": pid, "price": p_price, "cost": costo_total_acumulado, "name": modelo})

        # E. HISTORIAL (12 MESES)
        print(f"-> Generando historial de 12 meses para {nombre_comercio}...")
        hoy = datetime.now()
        for i in range(12, 0, -1):
            fecha_base = hoy - timedelta(days=i*30)
            es_mes_malo = (i == 3 or i == 8) # Meses con bajas ventas o gastos altos
            
            if es_mes_malo:
                volumen = random.randint(10, 18)
                mult_gastos = 1.8
            else:
                volumen = random.randint(40, 65)
                mult_gastos = 1.0

            # Ventas
            for _ in range(volumen):
                p = random.choice(prod_pool)
                q = 1 # Normalmente compran de 1 en 1
                conn.execute(text("""
                    INSERT INTO sales (user_id, product_id, client_id, channel_id, total_amount, cogs_total, sale_date, payment_method, quantity)
                    VALUES (:u, :p, :cli, :chan, :t, :c, :d, :pm, :q)
                """), {
                    "u": user_id, "p": p['id'], "cli": random.choice(cli_ids),
                    "chan": random.choices(chan_ids, weights=pesos_canales)[0],
                    "t": p['price'] * q, "c": p['cost'] * q, "q": q,
                    "d": fecha_base + timedelta(days=random.randint(1, 28)),
                    "pm": random.choices(pagos, weights=pesos_pagos)[0]
                })

            # Gastos mensuales
            presupuesto_gastos = (avg_ingreso_mensual * 0.40) * mult_gastos
            for con_id in concept_map.values():
                monto = (presupuesto_gastos / len(concept_map)) * random.uniform(0.8, 1.2)
                conn.execute(text("INSERT INTO expenses (user_id, expense_concept_id, amount, expense_date) VALUES (:u, :c, :a, :d)"),
                            {"u": user_id, "c": con_id, "a": monto, "d": fecha_base + timedelta(days=random.randint(1, 28))})

    print(f"\n✅ DATOS DE '{username}' CARGADOS CORRECTAMENTE.")
    print(f"Usuario: {username}")
    print(f"Password: {nombre_comercio}")

if __name__ == "__main__":
    crear_soleo_prueba()