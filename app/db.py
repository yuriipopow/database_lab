import mysql.connector
from mysql.connector import pooling

db_config = {
    'host': 'localhost',
    "port": 3306,
    'user': 'root',
    'password': 'ok5432212',
    'database': 'flightradar'
}

connection_pool = mysql.connector.pooling.MySQLConnectionPool(
    pool_name="mypool",
    pool_size=5,
    **db_config
)

def get_db_connection():
    return connection_pool.get_connection()