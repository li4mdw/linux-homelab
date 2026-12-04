# Nginx

## Overview

Nginx runs on `server01` as an HTTPS reverse proxy for the Flask application.

It terminates HTTPS connections and forwards requests to the Flask application over the local interface.

## Configuration

| Setting | Value |
|---|---|
| Server | `server01` |
| Hostname | `server01.homelab.test` |
| IP address | `192.168.56.12` |
| Protocol | HTTPS |
| Upstream | `127.0.0.1:5000` |

## Request Flow

```text
Client
  |
  | HTTPS
  v
Nginx (server01)
  |
  | HTTP
  v
Flask (127.0.0.1:5000)
```

Flask listens on the local interface. Nginx handles HTTPS and proxies requests to the application.

## Service Management

```bash
sudo systemctl status nginx
sudo systemctl restart nginx
sudo nginx -t
```

## Verification

```bash
curl -k https://server01.homelab.test
```