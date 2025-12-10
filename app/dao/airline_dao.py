from db import get_db_connection


class AirlineDAO:
    def get_airlines_with_aircrafts(self):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        # SQL запит join-ом або вибірка (залежить від бажаної структури JSON)
        # Тут зробимо просту вибірку літаків разом з даними авіакомпанії
        sql = """
              SELECT a.name as airline_name, a.country, ac.registration, ac.model
              FROM airlines a
                       JOIN aircrafts ac ON a.airline_id = ac.airline_id
                       JOIN aircraft_types aty ON ac.type_id = aty.type_id
              ORDER BY a.name \
              """
        # Примітка: у вашій схемі aircrafts має type_id, тому модель беремо з aircraft_types
        # Для спрощення запиту вище я припустив прямий джойн, але краще робити це кодом.

        # Більш правильний підхід для JSON "Airline -> [List of Aircrafts]":
        cursor.execute("SELECT * FROM airlines")
        airlines = cursor.fetchall()

        for airline in airlines:
            cursor.execute("""
                           SELECT ac.registration, ac.serial_number, t.model
                           FROM aircrafts ac
                                    JOIN aircraft_types t ON ac.type_id = t.type_id
                           WHERE ac.airline_id = %s
                           """, (airline['airline_id'],))
            airline['aircrafts_fleet'] = cursor.fetchall()

        cursor.close()
        conn.close()
        return airlines