from flask import Blueprint, jsonify, request
from dao.stored_program_dao import StoredProgramDAO

procedures_bp = Blueprint('procedures', __name__)
dao = StoredProgramDAO()


# 1. Запустити пакетну вставку "Noname"
@procedures_bp.route('/procedures/batch-init', methods=['POST'])
def batch_init():
    dao.insert_batch_pilots()
    return jsonify({"message": "Batch 'Noname' pilots inserted successfully"}), 201


# 2. Призначити екіпаж (M:M) за іменами
@procedures_bp.route('/procedures/assign-crew', methods=['POST'])
def assign_crew():
    data = request.json
    success = dao.assign_crew_by_name(data.get('flight'), data.get('pilot'), data.get('role'))
    if success:
        return jsonify({"message": "Crew assigned"}), 200
    else:
        return jsonify({"error": "Failed to assign. Check names or logs."}), 400


# 3. Отримати середню тривалість (Функція)
@procedures_bp.route('/procedures/stats/avg-duration', methods=['GET'])
def get_avg_stats():
    res = dao.get_avg_duration()
    return jsonify(res)


# 4. Запустити динамічний розподіл (Курсор)
@procedures_bp.route('/procedures/dynamic-distribute', methods=['POST'])
def dynamic_distribute():
    tables = dao.run_dynamic_cursor()
    return jsonify({
        "message": "Dynamic distribution completed",
        "created_tables": tables
    })


# 5. Тест тригера (Вставка логу обслуговування)
@procedures_bp.route('/maintenance', methods=['POST'])
def add_log():
    data = request.json
    # Спробуйте передати неіснуючий aircraft_id або неправильний log_code (без дефісів)
    result = dao.add_maintenance_log(data.get('aircraft_id'), data.get('log_code'), data.get('description'))

    if result['status'] == 'error':
        return jsonify(result), 400
    return jsonify(result), 201