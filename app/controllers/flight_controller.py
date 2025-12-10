from flask import Blueprint, jsonify
from dao.flight_dao import FlightDAO

flight_bp = Blueprint('flights', __name__)
dao = FlightDAO()

@flight_bp.route('/flights/crew', methods=['GET'])
def get_flights_crew():
    # Цей endpoint реалізує вимогу про стикувальну таблицю M:M
    return jsonify(dao.get_flights_with_crew())