# Resumen Ejecutivo para la Gerencia (Itzel Moreno)

Tras el incidente de ransomware provocado por la cuenta comprometida de un auxiliar contable, el equipo Diamond Meteors ha rediseñado la seguridad de la red. 

Hemos implementado el principio de Mínimo Privilegio en todos los sistemas. Ahora, si un empleado cae en un correo de phishing, su cuenta ya no tiene permisos de administrador. Además, hemos bloqueado herramientas de ataque como CMD y PowerShell, y configurado un bloqueo automático de cuentas tras 5 intentos fallidos de contraseña.

El riesgo de nuestra infraestructura se redujo del 55% al 45% (según auditoría PingCastle) y hemos demostrado con pruebas de penetración (Kali Linux) que los ataques de fuerza bruta ya no tienen éxito. El daño, en caso de un nuevo error humano, quedará contenido únicamente en el escritorio del usuario afectado.