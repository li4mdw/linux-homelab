# LDAP Server

## Server

| Setting | Value |
|---|---|
| Host | `infra01` |
| IP address | `192.168.56.11` |
| LDAP port | `389/tcp` |
| Domain | `homelab.test` |
| Base DN | `dc=homelab,dc=test` |
| Admin DN | `cn=admin,dc=homelab,dc=test` |

## Directory Structure

```text
dc=homelab,dc=test
├── ou=users
│   └── uid=liam
└── ou=groups
    └── cn=homelab-users
```

## Accounts and Groups

| Account / Group | UID / GID |
|---|---:|
| `liam` | UID 10001 |
| `homelab-users` | GID 10001 |


## Network Access

- LDAP access is allowed from `192.168.56.0/24`.
- Firewall: `firewalld`, public zone.
- Allowed port: TCP `389`.
