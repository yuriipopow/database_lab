from db import get_db_connection


class StoredProgramDAO:

    # Виклик процедури пакетної вставки (Task 3 in logic)
    def insert_batch_pilots(self):
        conn = get_db_connection()
        cursor = conn.cursor()
        cursor.callproc('sp_insert_batch_pilots')
        conn.commit()
        cursor.close()
        conn.close()
        return True

    # Виклик процедури M:M (Task 2 in logic)
    def assign_crew_by_name(self, flight_number, pilot_name, role):
        conn = get_db_connection()
        cursor = conn.cursor()
        try:
            cursor.callproc('sp_assign_crew_by_names', [flight_number, pilot_name, role])
            conn.commit()
            return True
        except Exception as e:
            print(f"Error: {e}")
            return False
        finally:
            cursor.close()
            conn.close()

    # Виклик функції через процедуру (Task 5)
    def get_avg_duration(self):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        result_data = None

        try:
            # Використовуємо callproc - це більш надійний метод для процедур
            cursor.callproc('sp_show_avg_duration')

            # Вичитуємо результати
            for result in cursor.stored_results():
                rows = result.fetchall()
                if rows:
                    result_data = rows[0]

        except Exception as e:
            print(f"Error getting stats: {e}")

        finally:
            # ХАК ДЛЯ ВИПРАВЛЕННЯ "Unread result found"
            # Ми намагаємось закрити курсор, але якщо там залишилось "сміття",
            # ми просто ігноруємо помилку, щоб сервер не падав (500 error).
            try:
                cursor.close()
            except Exception:
                pass

                # З'єднання закриваємо у будь-якому випадку
            conn.close()

        return result_data

    # Виклик складної процедури з курсором (Task 6)
    def run_dynamic_cursor(self):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        tables = []

        try:
            # Використовуємо callproc
            cursor.callproc('sp_distribute_flights_dynamic')

            # Вичитуємо всі результати циклом
            for result in cursor.stored_results():
                rows = result.fetchall()
                # Якщо це наш фінальний SELECT з іменами таблиць - зберігаємо його
                if rows:
                    tables = rows

            conn.commit()

        except Exception as e:
            print(f"Error in dynamic cursor: {e}")
        finally:
            # === ВИПРАВЛЕННЯ ТУТ ===
            # Ігноруємо помилку "Unread result found" при закритті курсора
            try:
                cursor.close()
            except Exception:
                pass

            conn.close()

        return tables

    # Перевірка тригера (Task 1 - No FK)
    def add_maintenance_log(self, aircraft_id, log_code, description):
        conn = get_db_connection()
        cursor = conn.cursor()
        try:
            sql = "INSERT INTO maintenance_logs (aircraft_id, log_code, description) VALUES (%s, %s, %s)"
            cursor.execute(sql, (aircraft_id, log_code, description))
            conn.commit()
            return {"status": "success", "id": cursor.lastrowid}
        except Exception as e:
            return {"status": "error", "message": str(e)}  # Тут ми побачимо повідомлення тригера
        finally:
            cursor.close()
            conn.close()