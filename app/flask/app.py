from flask import Flask, jsonify
from datetime import datetime
from pathlib import Path

app = Flask(__name__)

NFS_DIR = Path("/mnt/dev-data")


@app.route("/")
def home():
    return jsonify({
        "application": "Homelab Flask App",
        "status": "running"
    })


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy"
    })


@app.route("/info")
def info():
    return jsonify({
        "hostname": "server01",
        "time": datetime.now().isoformat(),
        "nfs_mounted": NFS_DIR.is_mount()
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)