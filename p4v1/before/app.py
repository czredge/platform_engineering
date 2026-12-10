from flask import Flask
import os, socket

app = Flask(__name__)

@app.route("/")
def hello():
    return f"hello from {socket.gethostname()}, pid {os.getpid()}\n"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
