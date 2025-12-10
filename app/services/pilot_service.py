from dao.pilot_dao import PilotDAO

class PilotService:
    def __init__(self):
        self.dao = PilotDAO()

    def get_all_pilots(self):
        return self.dao.get_all()

    def add_pilot(self, data):
        # Тут можна додати валідацію даних перед створенням
        return self.dao.create(data['name'], data['license_number'], data['experience_years'])

    def update_pilot(self, pilot_id, data):
        # Повертає True, якщо оновлення успішне, інакше False
        return self.dao.update(pilot_id, data['name'], data['license_number'], data['experience_years'])

    def delete_pilot(self, pilot_id):
        # Повертає True, якщо видалення успішне
        return self.dao.delete(pilot_id)