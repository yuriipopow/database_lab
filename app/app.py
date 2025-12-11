from flask import Flask
from controllers.pilot_controller import pilot_bp
from controllers.airline_controller import airline_bp
from controllers.flight_controller import flight_bp
from controllers.procedures_controller import procedures_bp

app = Flask(__name__)

# Реєстрація контролерів (Blueprints)
app.register_blueprint(pilot_bp)
app.register_blueprint(airline_bp)
app.register_blueprint(flight_bp)
app.register_blueprint(procedures_bp)

if __name__ == '__main__':
    app.run(debug=True, port=5123)