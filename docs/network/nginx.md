# Nginx

## Overview

Nginx runs on `gateway01` as the home LAN-facing reverse proxy for the Flask application on `server01`.

It redirects HTTP requests to HTTPS, terminates TLS using a certificate issued by the Homelab CA, and forwards application requests to Gunicorn over the host-only network.

## Configuration

| Setting | Value |
|---|---|
| Gateway | `gateway01` |
| Home LAN address | `192.168.0.128` (current DHCP address) |
| Application hostname | `app.homelab.test` |
| Client-facing protocols | HTTP redirect, HTTPS |
| Backend | `server01` (`192.168.56.12:5000`) |
| TLS certificate | Homelab CA-issued certificate |

## Request Flow

```text
Client
  |
  | HTTP :80 — 301 redirect
  | HTTPS :443
  v
Nginx (gateway01)
  |
  | TLS termination
  | HTTP :5000 over host-only network
  v
Gunicorn (server01)
  |
  v
Flask application
```

The client-facing connection is encrypted with HTTPS. Nginx forwards the request to Gunicorn using HTTP on the isolated host-only network. Gunicorn is restricted by the `server01` firewall to connections from `gateway01`.

Nginx on `server01` remains installed but is disabled. The gateway is the only active reverse proxy in the current application path.

## Security

- The gateway firewall permits HTTP and HTTPS on its external interface.
- Port 80 is used only for the HTTPS redirect.
- The TLS private key is stored on `gateway01` and is not the CA private key.
- The CA private key remains on `infra01`.
- The backend application port is not exposed to the home LAN; `server01` accepts it only from `192.168.56.10`.

## Service Management

```bash
sudo systemctl status nginx
sudo systemctl restart nginx
sudo nginx -t
```

## Verification

Check the HTTPS application endpoint:

```bash
curl -k https://app.homelab.test/health
```
