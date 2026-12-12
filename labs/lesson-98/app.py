from flask import Flask
import socket, os
import psycopg2
app = Flask(__name__)

def db_ok():
    try:
        c = psycopg2.connect(host=os.environ.get("DB_HOST", "db"), dbname="appdb",
                             user="postgres", password="secret", connect_timeout=2)
        c.close(); return True
    except Exception:
        return False

@app.route("/health")
def health():
    return {"status": "ok", "host": socket.gethostname(), "db": db_ok(),
            "version": os.environ.get("APP_VERSION", "1.0")}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
