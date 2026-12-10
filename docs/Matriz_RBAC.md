# Matriz de Roles (RBAC) - Logística Istmeña

| Rol | Cuenta | Privilegios Windows | Privilegios Linux | Restricciones Aplicadas |
| :--- | :--- | :--- | :--- | :--- |
| Administrador TI | Administrator | Domain Admin | sudo total | Ninguna |
| Auxiliar Contable | auxiliar.contable | Usuario Estándar (Solo WKS01) | N/A | Sin CMD, Sin PowerShell, Sin Regedit, Denegado Log on Locally en DC01. |
| Auditor | lab1 (Ubuntu) | N/A | sudo limitado a logs | Solo puede leer /var/log |