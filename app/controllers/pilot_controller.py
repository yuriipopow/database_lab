from flask import Blueprint, request, jsonify
from services.pilot_service import PilotService

pilot_bp = Blueprint('pilots', __name__)
service = PilotService()


# GET /pilots - Отримати всіх (Read)
@pilot_bp.route('/pilots', methods=['GET'])
def get_pilots():
    return jsonify(service.get_all_pilots())


# POST /pilots - Створити нового (Create)
@pilot_bp.route('/pilots', methods=['POST'])
def add_pilot():
    data = request.json
    if not data or not all(k in data for k in ('name', 'license_number', 'experience_years')):
        return jsonify({"error": "Invalid data"}), 400

    new_id = service.add_pilot(data)
    # Згідно з REST повертаємо 201 Created і ID створеного ресурсу
    return jsonify({"message": "Pilot created", "pilot_id": new_id}), 201


# PUT /pilots/<id> - Оновити існуючого (Update)
@pilot_bp.route('/pilots/<int:pilot_id>', methods=['PUT'])
def update_pilot(pilot_id):
    data = request.json
    success = service.update_pilot(pilot_id, data)

    if success:
        return jsonify({"message": f"Pilot {pilot_id} updated successfully"}), 200
    else:
        return jsonify({"error": "Pilot not found"}), 404


# DELETE /pilots/<id> - Видалити (Delete)
@pilot_bp.route('/pilots/<int:pilot_id>', methods=['DELETE'])
def delete_pilot(pilot_id):
    success = service.delete_pilot(pilot_id)

    if success:
        return jsonify({"message": f"Pilot {pilot_id} deleted successfully"}), 200
    else:
        return jsonify({"error": "Pilot not found"}), 404