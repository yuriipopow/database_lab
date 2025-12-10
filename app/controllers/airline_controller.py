from flask import Blueprint, jsonify
from dao.airline_dao import AirlineDAO

airline_bp = Blueprint('airlines', __name__)
dao = AirlineDAO()

@airline_bp.route('/airlines/fleet', methods=['GET'])
def get_airline_fleets():
    # Цей endpoint поверне авіакомпанії разом зі списком їхніх літаків (M:1)
    return jsonify(dao.get_airlines_with_aircrafts())