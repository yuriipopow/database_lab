from db import get_db_connection


class FlightDAO:
    def get_flights_with_crew(self):
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)

        cursor.execute("SELECT flight_id, flight_number, status FROM flights")
        flights = cursor.fetchall()

        for flight in flights:
            cursor.execute("""
                           SELECT p.name, p.license_number, fc.role
                           FROM pilots p
                                    JOIN flight_crew fc ON p.pilot_id = fc.pilot_id
                           WHERE fc.flight_id = %s
                           """, (flight['flight_id'],))
            flight['crew'] = cursor.fetchall()

        cursor.close()
        conn.close()
        return flights