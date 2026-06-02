# app.py
import dash
import dash_bootstrap_components as dbc
import os
from dotenv import load_dotenv
from flask_caching import Cache

# Cargar variables de entorno
load_dotenv(override=True)

# --- PASO 1: Definir la configuración de Caché PRIMERO ---
# Creamos la instancia aquí para que exista antes de crear la app.
cache = Cache(config={
    'CACHE_TYPE': 'SimpleCache',
    'CACHE_DEFAULT_TIMEOUT': 300
})

FONT_AWESOME = "https://use.fontawesome.com/releases/v5.15.4/css/all.css"

# --- PASO 2: Inicializar la App ---
app = dash.Dash(
    __name__, 
    external_stylesheets=[dbc.themes.BOOTSTRAP, FONT_AWESOME],
    title="Empren-D"
)

server = app.server
app.config.suppress_callback_exceptions = True

# --- PASO 3: Conectar la Caché al servidor ---
# Ahora que 'server' existe, inicializamos la caché con él.
cache.init_app(server)

# Leer la llave secreta
SECRET_KEY = os.environ.get('FLASK_SECRET_KEY')
if not SECRET_KEY:
    SECRET_KEY = "dev-secret-key-change-this" 
    print("ADVERTENCIA: Usando llave secreta de desarrollo.")

server.secret_key = SECRET_KEY