# LDAP Server

## Server Configuration

| Setting  | Value                         |
| -------- | ----------------------------- |
| Host     | `infra01`                     |
| Address  | `192.168.56.11`               |
| Service  | OpenLDAP (`slapd`)            |
| Port     | TCP `389`                     |
| Domain   | `homelab.test`                |
| Base DN  | `dc=homelab,dc=test`          |
| Admin DN | `cn=admin,dc=homelab,dc=test` |

## Directory Accounts

| Entry                  | Identifier  |
| ---------------------- | ----------- |
| User: `liam`           | UID `10001` |
| Group: `homelab-users` | GID `10001` |

## Security

- Firewall allows TCP `389` from `192.168.56.0/24`.
- Server certificate signed by the private Homelab LDAP CA.
- CA private key is stored on `infra01`.
