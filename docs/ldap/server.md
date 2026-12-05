
# OpenLDAP Server

## Overview

`infra01` hosts OpenLDAP as the central identity service for the homelab.

- Base DN: `dc=homelab,dc=test`
- Administrator: `cn=admin,dc=homelab,dc=test`
- User entries: `ou=users`
- Group entries: `ou=groups`
- LDAP endpoint: `ldap://192.168.56.11:389`

## Directory Structure

```text
dc=homelab,dc=test
├── ou=users
│   ├── uid=liam
│   └── uid=backup
└── ou=groups
    ├── cn=homelab-users
    └── cn=backup
```

## Managed Identities

| Account | UID | GID | Purpose |
|---|---:|---:|---|
| `liam` | 10001 | 10001 | Human user |
| `backup` | 2001 | 2001 | Backup service account |

The `backup` account uses `/sbin/nologin` and is intended for non-interactive backup operations.

Application-specific accounts, such as `flaskapp`, remain local to their respective hosts.

## Security

- LDAP uses StartTLS for encrypted client connections.
- The private CA on `infra01` issues the LDAP server certificate.
- Clients validate the server certificate against the trusted CA.
- LDAP access is restricted to the host-only network.
- Password hashes are stored in LDAP rather than plaintext passwords.

## Verification

Inspect directory entries:

```bash
ldapsearch -x -LLL -b "dc=homelab,dc=test"
```

Test StartTLS:

```bash
openssl s_client \
  -connect 192.168.56.11:389 \
  -starttls ldap \
  -CAfile /etc/openldap/certs/ca.crt \
  -verify_hostname infra01.homelab.test
```
