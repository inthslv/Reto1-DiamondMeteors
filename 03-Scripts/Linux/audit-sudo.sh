#!/bin/bash
# Script de Auditoría de Sudo (Reto 1)
echo "=========================================="
echo "   AUDITORÍA DE PRIVILEGIOS SUDO"
echo "=========================================="

echo -e "\n[+] Usuarios en el grupo sudo:"
getent group sudo | awk -F: '{print $4}'

echo -e "\n[+] Archivos de configuración en /etc/sudoers.d/:"
ls -la /etc/sudoers.d/

echo -e "\n[+] Reglas activas de sudoers:"
sudo grep -v '^#' /etc/sudoers /etc/sudoers.d/* 2>/dev/null | grep -v '^$'