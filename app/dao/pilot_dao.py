from db import get_db_connection

class PilotDAO:
    def get_all(self):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM pilots")
        result = cursor.fetchall()
        cursor.close()
        conn.close()
        return result

    def create(self, name, license_number, experience):
        conn = get_db_connection()
        cursor = conn.cursor()
        sql = "INSERT INTO pilots (name, license_number, experience_years) VALUES (%s, %s, %s)"
        cursor.execute(sql, (name, license_number, experience))
        conn.commit()
        new_id = cursor.lastrowid
        cursor.close()
        conn.close()
        return new_id

    def update(self, pilot_id, name, license_number, experience):
        conn = get_db_connection()
        cursor = conn.cursor()
        sql = """
            UPDATE pilots 
            SET name = %s, license_number = %s, experience_years = %s 
            WHERE pilot_id = %s
        """
        cursor.execute(sql, (name, license_number, experience, pilot_id))
        conn.commit()
        # rowcount показує, скільки рядків було змінено
        rows_affected = cursor.rowcount
        cursor.close()
        conn.close()
        return rows_affected > 0

    def delete(self, pilot_id):
        conn = get_db_connection()
        cursor = conn.cursor()
        try:
            # КРОК 1: Видаляємо пілота зі складу екіпажів (flight_crew)
            sql_crew = "DELETE FROM flight_crew WHERE pilot_id = %s"
            cursor.execute(sql_crew, (pilot_id,))

            # КРОК 2: Видаляємо самого пілота
            sql_pilot = "DELETE FROM pilots WHERE pilot_id = %s"
            cursor.execute(sql_pilot, (pilot_id,))

            conn.commit()
            rows_affected = cursor.rowcount
        except Exception as e:
            conn.rollback()  # Якщо щось пішло не так, скасовуємо зміни
            print(f"Error deleting pilot: {e}")
            rows_affected = 0
            # Можна прокинути помилку далі або просто повернути False
        finally:
            cursor.close()
            conn.close()

        return rows_affected > 0