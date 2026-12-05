
# LDAP Clients

## Overview

Linux VMs use SSSD to resolve centrally managed LDAP identities.

`server01` and `storage01` are configured as LDAP clients. Both use StartTLS to communicate with OpenLDAP on `infra01`.

## Client Configuration

| Setting | Value |
|---|---|
| Identity provider | LDAP |
| Authentication provider | LDAP |
| LDAP server | `192.168.56.11` |
| Search base | `dc=homelab,dc=test` |
| TLS | StartTLS |
| Certificate validation | Required |
| Client service | SSSD |

The LDAP CA certificate is installed under:

```text
/etc/pki/ca-trust/source/anchors/homelab-ldap-ca.crt
```

SSSD configuration is stored in:

```text
/etc/sssd/sssd.conf
```

System authentication uses the `sssd` authselect profile with `with-mkhomedir`.

## Identity Management

LDAP provides consistent UID/GID resolution across both clients.

| Account | UID | GID | Usage |
|---|---:|---:|---|
| `liam` | 10001 | 10001 | Human account |
| `backup` | 2001 | 2001 | Backup operations |

The `backup` identity is used by backup processes on `server01` to access NFS storage on `storage01`.

Application-specific accounts remain local where central identity is unnecessary. For example, `flaskapp` runs locally on `server01`.

## Verification

Check LDAP identity resolution:

```bash
getent passwd liam
getent passwd backup
getent group backup
id backup
```

Check SSSD:

```bash
sudo systemctl status sssd
sudo sssctl domain-status homelab.test
```
