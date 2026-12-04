# OpenLDAP Server

## Overview

OpenLDAP runs on `infra01` and provides centralised identity management for the homelab.

Linux servers use LDAP to retrieve user and group information rather than maintaining separate accounts on each machine.

## Configuration

| Setting | Value |
|---|---|
| Server | `infra01` |
| IP address | `192.168.56.11` |
| Protocol | LDAP with StartTLS |
| Port | `389` |
| Base DN | `dc=homelab,dc=test` |
| Admin DN | `cn=admin,dc=homelab,dc=test` |

## Directory Structure

| Entry | Value |
|---|---|
| User | `liam` |
| UID | `10001` |
| GID | `10001` |
| Group | `homelab-users` |

## Security

- StartTLS encrypts LDAP connections.
- The LDAP server certificate is signed by the private Homelab CA.
- The firewall permits LDAP connections from the host-only network.

## Service Management

```bash
sudo systemctl status slapd
sudo systemctl restart slapd
```

## Verification

Check LDAP directory entries:

```bash
ldapsearch -x -H ldap://localhost \
  -b "dc=homelab,dc=test"
```

Check the LDAP service:

```bash
sudo systemctl status slapd
```