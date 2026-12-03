# Network Configuration

## Virtual machines

| Hostname  | Host-Only IP       | NAT IP         |
| --------- | ------------------ | -------------- |
| infra01   | `192.168.56.11/24` | `10.0.2.15/24` |
| server01  | `192.168.56.12/24` | `10.0.2.15/24` |
| storage01 | `192.168.56.13/24` | `10.0.2.15/24` |

## Network setup

- Hypervisor: VirtualBox
- VM management: Vagrant
- Adapter 1: NAT (`eth0`)
- Adapter 2: Host-Only (`eth1`)
- Host-Only subnet: `192.168.56.0/24`
- NAT subnet: `10.0.2.0/24`
- NAT gateway: `10.0.2.2`
- NAT addressing: DHCP
- Host-Only addressing: Static IPv4
- Default route: `eth0` via `10.0.2.2`
