# ui_helper.py
import time
import dash_bootstrap_components as dbc
from dash import dcc, html, Input, Output, State, no_update # <--- AGREGAMOS State

# --- CONSTANTES DE IDs ---
STORE_ID = "global-notification-store"
TOAST_ID = "global-notification-toast"

def get_notification_layout():
    """
    Coloca esta función en tu layout principal (index.py).
    Crea el 'Store' que recibe los mensajes y el 'Toast' (Pop-up) invisible.
    """
    return html.Div([
        # Este Store escuchará las señales de tus callbacks
        dcc.Store(id=STORE_ID),
        
        # Este es el Pop-up
        dbc.Toast(
            id=TOAST_ID,
            header="Notificación",
            is_open=False,
            dismissable=True,  # La 'X' para cerrar
            duration=5000,     # 5 segundos
            icon="success",    # Se actualiza dinámicamente
            # Posición fija arriba a la derecha (z-index alto para estar sobre modales)
            style={"position": "fixed", "top": 80, "right": 20, "width": 350, "zIndex": 10000},
        )
    ])

def show_msg(message, type="success"):
    """
    Usa esta función dentro del RETURN de tus callbacks.
    """
    if type in ["error", "rojo", "fallo"]: 
        type = "danger"
    elif type in ["exito", "ok"]: 
        type = "success"
    
    return {
        "msg": message,
        "type": type,
        "ts": time.time()
    }

def register_notification_callbacks(app):
    """
    Registra la lógica que conecta el Store con el Toast visual.
    """
    
    # 1. MOSTRAR TOAST (Callback existente)
    @app.callback(
        [Output(TOAST_ID, "is_open"),
         Output(TOAST_ID, "children"),
         Output(TOAST_ID, "icon"),
         Output(TOAST_ID, "header")],
        Input(STORE_ID, "data"),
        prevent_initial_call=True
    )
    def display_toast(data):
        if not data:
            return False, no_update, no_update, no_update
        
        titles = {
            "success": "¡Éxito!",
            "danger": "Error",
            "warning": "Advertencia",
            "info": "Información"
        }
        header_text = titles.get(data.get("type"), "Notificación")

        return True, data.get("msg"), data.get("type"), header_text

    # 2. LIMPIAR MEMORIA AL CERRAR (NUEVO CALLBACK)
    # Esto soluciona el problema de que reaparezca al cambiar de tab
    @app.callback(
        Output(STORE_ID, "data", allow_duplicate=True),
        Input(TOAST_ID, "is_open"),
        State(STORE_ID, "data"),
        prevent_initial_call=True
    )
    def clear_store_on_dismiss(is_open, current_data):
        # Si is_open es False (se cerró) y todavía hay datos, los borramos (None)
        if not is_open and current_data:
            return None
        return no_update