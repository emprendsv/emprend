from flask_login import UserMixin, LoginManager
from werkzeug.security import generate_password_hash, check_password_hash
from database import engine
import pandas as pd
from sqlalchemy import text
from datetime import date

login_manager = LoginManager()

class User(UserMixin):
    # Añadimos display_name al constructor
    def __init__(self, id, username, display_name, password, must_change_password, is_blocked, first_login, is_admin, subscription_end_date):
        self.id = id
        self.username = username
        # Si display_name es None, usamos el username como fallback visual
        self.display_name = display_name if display_name else username
        self.password = password
        self.must_change_password = must_change_password
        self.is_blocked = is_blocked
        self.first_login = first_login
        self.is_admin = is_admin
        self.subscription_end_date = subscription_end_date

    @staticmethod
    def get(user_id):
        query = text("SELECT * FROM users WHERE id = :user_id")
        try:
            user_df = pd.read_sql(query, engine, params={"user_id": int(user_id)})
            if not user_df.empty:
                user_data = user_df.iloc[0]
                sub_end = pd.to_datetime(user_data['subscription_end_date']).date() if pd.notna(user_data['subscription_end_date']) else None
                
                return User(
                    id=user_data['id'],
                    username=user_data['username'],
                    display_name=user_data.get('display_name'), # Leemos la columna
                    password=user_data['password'],
                    must_change_password=user_data['must_change_password'],
                    is_blocked=user_data['is_blocked'],
                    first_login=user_data['first_login'],
                    is_admin=user_data['is_admin'],
                    subscription_end_date=sub_end
                )
        except Exception as e:
            print(f"Error getting user: {e}")
        return None

    @staticmethod
    # En auth.py

    @staticmethod
    def find(username):
        # CAMBIO AQUI: Usamos LOWER() en ambos lados de la comparación
        query = text("SELECT * FROM users WHERE LOWER(username) = LOWER(:username)")
        try:
            # Es buena práctica hacer strip() aquí por si acaso llegan espacios extra
            user_df = pd.read_sql(query, engine, params={"username": username.strip()})
            if not user_df.empty:
                user_data = user_df.iloc[0]
                sub_end = pd.to_datetime(user_data['subscription_end_date']).date() if pd.notna(user_data['subscription_end_date']) else None
                
                return User(
                    id=user_data['id'],
                    username=user_data['username'],
                    display_name=user_data.get('display_name'),
                    password=user_data['password'],
                    must_change_password=user_data['must_change_password'],
                    is_blocked=user_data['is_blocked'],
                    first_login=user_data['first_login'],
                    is_admin=user_data['is_admin'],
                    subscription_end_date=sub_end
                )
        except Exception as e:
            print(f"Error finding user: {e}")
        return None

def set_password(password):
    return generate_password_hash(password)

def check_password(hashed_password, password):
    return check_password_hash(hashed_password, password)