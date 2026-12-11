# INFORME TÉCNICO RETO 1 — "OPERACIÓN ESCLUSA"

**Institución:** Logística Istmeña S.A.  
**Asignatura:** Seguridad de Sistemas Operativos  
**Equipo:** Diamond Meteors  
**Integrantes:** Luis Sánchez, Jonnathan Mena, Hairam Yau  
**Fecha:** Diciembre 2026

---

## 1. Resumen Ejecutivo
*(Dirigido a la Gerente General, Itzel Moreno)*

Tras el incidente de ransomware que comprometió la cuenta de un auxiliar contable, la cual poseía privilegios excesivos, el equipo de Diamond Meteors ha rediseñado la infraestructura de TI basándose en el principio de **Mínimo Privilegio**. 

Se implementaron defensas en capas en Windows Server 2022 y Ubuntu 24.04. En el entorno Windows, se aplicaron Políticas de Grupo (GPO) siguiendo el estándar **NIST 800-63B**, forzando contraseñas de 14 caracteres y bloqueando cuentas tras 5 intentos fallidos. Asimismo, se restringió el acceso a herramientas de ejecución (CMD, PowerShell) para usuarios estándar. En el entorno Linux, se aseguró el servicio SSH (solo llaves criptográficas, sin root) y se desplegó un stack de aplicaciones con Docker ejecutado sin privilegios de administrador.

**Resultados:** El riesgo general del dominio se redujo de un 55% a un 45% (según auditorías de PingCastle). Las pruebas de penetración demostraron que un atacante ya no puede escalar privilegios ni hacer fuerza bruta. Si un empleado vuelve a caer en un correo malicioso, el daño quedará contenido en su estación de trabajo, sin comprometer los servidores centrales ni los datos de la empresa.

---

## 2. Introducción y Arquitectura del Laboratorio

El objetivo de este proyecto fue simular un entorno corporativo híbrido (Windows/Linux) para aplicar técnicas de endurecimiento (Hardening) y control de acceso. Debido a que el laboratorio se ejecutó en un único equipo físico con VMware Workstation, se aplicó una optimización de recursos y una estricta segmentación de red para evitar exponer el entorno vulnerable.

**Segmentación de Red:**
*   **VMnet2 (Usuarios):** Red `192.168.20.0/24`. Aquí reside la estación de trabajo (WKS01) y el atacante (ATK01).
*   **VMnet3 (Servidores):** Red `192.168.30.0/24`. Segmento aislado para el Controlador de Dominio (DC01) y el servidor de aplicaciones (SRV-LNX01).
*   **VMnet8 (NAT):** Utilizada exclusivamente por los servidores para actualizaciones de sistema.

*(El equipo aplicó el modelo de Tiering: Tier 0 para DC01, Tier 1 para SRV-LNX01 y Tier 2 para WKS01).*

![Topología de red del laboratorio segmentada por VMnet](../Diagramas/Diagrama_Reto1.png)

---

## 3. Diagnóstico Inicial (Línea Base)

Antes de aplicar cualquier política de seguridad, se realizó un diagnóstico del dominio `diamond.local` en su estado por defecto.
*   **PingCastle (DC01):** Arrojó un score de riesgo inicial de **55/100**, evidenciando el uso de contraseñas débiles, falta de bloqueo de cuentas y privilegios excesivos en los objetos de Active Directory.
*   **CIS-CAT Lite (WKS01):** Se ejecutó en una estación Windows 11, demostrando múltiples configuraciones por defecto no seguras en el sistema operativo.

*(Ver evidencias en la carpeta `/04-Evidencia - inicial`)*

---

## 4. Endurecimiento de Windows Server y Active Directory (Fase 3)

Se implementaron directivas de seguridad estrictas para evitar la escalada de privilegios y el movimiento lateral.

### 4.1. Políticas de Contraseñas (NIST 800-63B)
Se editó la *Default Domain Policy* en el DC01 estableciendo:
*   Longitud mínima: 14 caracteres.
*   Complejidad: Habilitada.
*   Vigencia: 0 días (nunca expira).
*   Historial: 24 contraseñas recordadas.

### 4.2. Bloqueo de Cuentas
Para mitigar ataques de fuerza bruta, se configuró el bloqueo de la cuenta tras **5 intentos fallidos**, con una duración de 15 minutos.

### 4.3. Mínimo Privilegio y Restricción de Aplicaciones
Se creó una Unidad Organizativa (`Usuarios_Diamond`) y una GPO específica para el usuario `auxiliar.contable`, aplicando:
*   Bloqueo de ejecución de `cmd.exe`, `powershell.exe`, `pwsh.exe` y `regedit.exe`.
*   Activación de UAC al máximo ("Pedir consentimiento").
*   **Denegación de inicio de sesión local:** El auxiliar contable no puede iniciar sesión en el DC01, solo en su estación de trabajo.

### Matriz de Roles y Permisos (RBAC)

| Rol | Cuenta | Privilegios Windows | Privilegios Linux | Restricciones |
| :--- | :--- | :--- | :--- | :--- |
| Administrador TI | Administrator | Domain Admin | sudo total | Ninguna |
| Auxiliar Contable | auxiliar.contable | Usuario Estándar (solo WKS01) | N/A | Sin CMD, sin Regedit, denegado Log on Locally en DC01. |
| Auditor | lab1 | N/A | sudo limitado a auditoría de logs | Solo puede leer logs; sin sudo general. |

*(Ver capturas de GPOs en `/04-Evidencia - inicial` y `/05-Evidencia - Final`)*

---

## 5. Endurecimiento de Linux y Automatización (Fase 4)

Se configuró el servidor `SRV-LNX01` (Ubuntu 24.04) para alojar servicios de forma segura.

### 5.1. Hardening de SSH y Sudoers
*   Se modificó `/etc/ssh/sshd_config` para deshabilitar el login de `root` (`PermitRootLogin no`) y desactivar el uso de contraseñas, exigiendo exclusivamente llaves criptográficas Ed25519.
*   Se implementaron reglas granulares en `/etc/sudoers.d/10-auditores` para que el usuario `lab1` solo pueda ejecutar comandos de auditoría (`journalctl`, `less`) sin contraseña.

### 5.2. Automatización (Scripts)
Se desarrollaron scripts de auditoría para revisar privilegios de forma periódica:
*   **`audit-sudo.sh`:** Extrae la lista de usuarios sudoers y sus reglas activas.
*   **`Get-PrivilegedReport.ps1`:** Extrae desde PowerShell los miembros de Domain Admins y cuentas inactivas.

*(Los scripts se encuentran en la carpeta `/03-Scripts`)*

### 5.3. Despliegue de Docker sin Root (Mínimo Privilegio)
Se instaló Docker Engine y Docker Compose. El usuario `lab1` fue añadido al grupo `docker` para ejecutar contenedores sin usar `sudo`. Se desplegó un stack de aplicaciones (WordPress + MariaDB) simulando el sistema de reservas de la empresa.

---

## 6. Validación Cruzada y Prueba de Ataque (Fase 5)

Para validar la efectividad de las defensas, se utilizó la máquina `ATK01` (Kali Linux) para simular a un atacante comprometiendo la red de usuarios.

### 6.1. Ataque de Fuerza Bruta (T1110)
Se utilizó la herramienta **Hydra** para intentar adivinar la contraseña del `auxiliar.contable` a través del puerto RDP (3389) de la máquina `WKS01`. Las contraseñas del diccionario fallaron y los intentos consecutivos activaron la GPO de bloqueo.

### 6.2. Validación del Bloqueo de Ejecución (T1059)
Se inició sesión en `WKS01` con el usuario `auxiliar.contable`. Al intentar abrir el Símbolo del sistema (CMD) y PowerShell, el sistema operativo bloqueó la acción inmediatamente.

### 6.3. Escaneo Final
Se ejecutó PingCastle nuevamente, observando una reducción del riesgo del 55% al **45%**.

*(Ver todas las capturas en la carpeta `/05-Evidencia - Final`)*

---

## 7. Matriz de Técnicas MITRE ATT&CK Mitigadas

| ID Técnica | Nombre de la Técnica | Mitigación Aplicada en el Reto |
| :--- | :--- | :--- |
| **T1110** | Brute Force | GPO de bloqueo de cuenta tras 5 intentos fallidos y exigencia de contraseñas robustas (14 caracteres) bajo NIST 800-63B. |
| **T1059** | Command and Scripting Interpreter | Directiva de grupo (GPO) "Prevent access to the command prompt" para bloquear CMD y Regedit al usuario estándar. |
| **T1078** | Valid Accounts | Principio de Mínimo Privilegio (RBAC). El usuario auxiliar contable ya no pertenece a Domain Admins y tiene denegado el acceso local al DC01. |

---

## 8. Conclusión

El equipo Diamond Meteors cumplió satisfactoriamente con los objetivos del reto "Operación Esclusa". Se logró rediseñar la infraestructura de Logística Istmeña, pasando de un entorno plano y vulnerable a un modelo de seguridad en capas alineado con los estándares NIST y CIS Benchmarks.

La implementación de contraseñas robustas, el bloqueo de cuentas por fuerza bruta, la restricción de herramientas de administración y la segregación de privilegios en Linux garantizan que la condición impuesta por la gerencia se cumpla: **si un empleado vuelve a ser víctima de phishing, el impacto quedará contenido en su estación de trabajo, protegiendo la integridad operativa de la empresa.**
