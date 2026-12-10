markdown

# Plan de Direccionamiento IP y Redes VMware

Debido a que el laboratorio se ejecuta en un solo equipo físico, se aplica una segmentación estricta usando redes Host-Only para evitar exponer el entorno vulnerable a la red real.

| Segmento VMware | Tipo | Subred | Gateway | Máquinas / IPs |
| :--- | :--- | :--- | :--- | :--- |
| **VMnet2 (Usuarios)** | Host-only | 192.168.20.0/24 | 192.168.20.1 | WKS01: `192.168.20.10` |
| **VMnet3 (Servidores)** | Host-only | 192.168.30.0/24 | 192.168.30.1 | DC01: `192.168.30.10`<br>SRV-LNX01: `192.168.30.20` |
| **VMnet4 (Admin)** | Host-only | 192.168.40.0/24 | 192.168.40.1 | WKS01 (NIC 2): `192.168.40.10` |
| **VMnet8 (NAT)** | NAT | Automático | Automático | DC01 (NIC 2) y SRV-LNX01 (NIC 2)<br>(Solo para actualizaciones) |

**Dominio AD:** `diamond.local`
**DNS Principal:** DC01 (`192.168.30.10`)