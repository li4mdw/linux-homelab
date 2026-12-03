# LDAP Client

## Client Configuration

| Setting | Value |
|---|---|
| Host | `server01` |
| Address | `192.168.56.12` |
| LDAP server | `192.168.56.11` |
| Client service | SSSD |
| Authentication | LDAP |
| TLS | StartTLS |

## Integration

- `sssd` and `sssd-ldap` installed.
- SSSD configured to use `homelab.test`.
- NSS and PAM integrated using `authselect`.
- LDAP CA certificate trusted by the client.
- Automatic home-directory creation enabled using `oddjobd`.

## User and Group Lookup

LDAP users and groups are resolved through SSSD.

| Account | UID | Primary GID |
|---|---:|---:|
| `liam` | `10001` | `10001` |

## Verification

- `getent passwd liam` resolves the LDAP account.
- `id liam` returns the LDAP user and group.
- `su - liam` successfully authenticates using the LDAP password.
- Home directory: `/home/liam`.
