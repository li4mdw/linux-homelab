# Private Certificate Authority

## Overview

A private certificate authority (CA) runs on `infra01` and issues certificates for internal services.

The CA provides a trusted identity for internal services without relying on a public certificate authority.

## Configuration

| Setting | Value |
|---|---|
| Server | `infra01` |
| Hostname | `infra01.homelab.test` |
| IP address | `192.168.56.11` |
| CA type | Private root CA |

## Certificate Usage

The CA signs the LDAP server certificate on `infra01`.

The certificate includes the server hostname and IP address as Subject Alternative Names (SANs).

Clients must trust the CA certificate to verify certificates issued by it.

The CA private key is stored on `infra01` and remains restricted.

## Verification

Inspect a certificate:

```bash
openssl x509 -in certificate.crt -noout -text
```

Verify a certificate against the CA:

```bash
openssl verify -CAfile ca.crt certificate.crt
```