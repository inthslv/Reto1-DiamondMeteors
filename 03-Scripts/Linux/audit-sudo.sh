#!/bin/bash
echo "AUDITORIA DE PRIVILEGIOS SUDO"
echo "Usuarios en el grupo sudo:"
getent group sudo
echo "Archivos en /etc/sudoers.d/:"
ls -la /etc/sudoers.d/
echo "Reglas activas:"
sudo grep -v '^#' /etc/sudoers /etc/sudoers.d/* 2>/dev/null | grep -v '^$'