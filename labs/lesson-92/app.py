from flask import Flask
import socket, os
app = Flask(__name__)

@app.route("/health")
def health():
    return {"status": "ok", "host": socket.gethostname(), "version": os.environ.get("APP_VERSION", "1.0")}

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
