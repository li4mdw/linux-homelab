# LDAP Client Configuration

## Overview

`server01` uses SSSD to integrate OpenLDAP with Linux user and group management.

This allows LDAP users to authenticate and access the server without requiring separate local accounts.

## Configuration

| Setting | Value |
|---|---|
| Client | `server01` |
| Client IP | `192.168.56.12` |
| LDAP server | `infra01` |
| LDAP address | `192.168.56.11` |
| Base DN | `dc=homelab,dc=test` |
| Authentication | StartTLS |

## Integration

- SSSD retrieves user and group information from OpenLDAP.
- NSS provides LDAP identities to the operating system.
- PAM integrates LDAP authentication into login processes.
- The Homelab CA certificate is trusted for LDAP server verification.
- `oddjobd` creates home directories for users on first login.

## Verification

Check LDAP user information:

```bash
getent passwd liam
```

Check group membership:

```bash
id liam
```

Test user login:

```bash
su - liam
```