#!/usr/bin/env python3
"""
Sample application for GKE deployment demonstration.
This app demonstrates various Kubernetes features and GKE capabilities.
"""
from flask import Flask, jsonify, request
import os
import socket
import time
from datetime import datetime

app = Flask(__name__)

# Application metadata
APP_NAME = os.getenv('APP_NAME', 'gke-demo-app')
APP_VERSION = os.getenv('APP_VERSION', '1.0.0')
POD_NAME = os.getenv('HOSTNAME', 'unknown')
NODE_NAME = os.getenv('NODE_NAME', 'unknown')
NAMESPACE = os.getenv('NAMESPACE', 'default')

@app.route('/')
def index():
    """Root endpoint with application info."""
    return jsonify({
        'app': APP_NAME,
        'version': APP_VERSION,
        'pod': POD_NAME,
        'node': NODE_NAME,
        'namespace': NAMESPACE,
        'timestamp': datetime.utcnow().isoformat(),
        'hostname': socket.gethostname(),
        'ip': socket.gethostbyname(socket.gethostname())
    })

@app.route('/health')
def health():
    """Health check endpoint."""
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.utcnow().isoformat()
    }), 200

@app.route('/ready')
def ready():
    """Readiness probe endpoint."""
    return jsonify({
        'status': 'ready',
        'timestamp': datetime.utcnow().isoformat()
    }), 200

@app.route('/api/info')
def api_info():
    """API information endpoint."""
    return jsonify({
        'endpoints': {
            '/': 'Application information',
            '/health': 'Health check',
            '/ready': 'Readiness probe',
            '/api/info': 'API information',
            '/api/env': 'Environment variables',
            '/api/network-test': 'Network connectivity test'
        }
    })

@app.route('/api/env')
def api_env():
    """Environment variables endpoint (filtered for security)."""
    safe_vars = {}
    for key, value in os.environ.items():
        if not any(sensitive in key.upper() for sensitive in ['SECRET', 'PASSWORD', 'KEY', 'TOKEN']):
            safe_vars[key] = value
    return jsonify(safe_vars)

@app.route('/api/network-test')
def network_test():
    """Network connectivity test endpoint."""
    return jsonify({
        'pod_ip': socket.gethostbyname(socket.gethostname()),
        'hostname': socket.gethostname(),
        'timestamp': datetime.utcnow().isoformat()
    })

if __name__ == '__main__':
    port = int(os.getenv('PORT', 8080))
    app.run(host='0.0.0.0', port=port, debug=False)

