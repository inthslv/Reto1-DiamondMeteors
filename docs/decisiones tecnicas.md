decisiones tecnicas

# Decisiones Técnicas y Justificación (Fase 1)

1. **Reducción de Hardware:** El documento original sugiere 4GB RAM por VM. Al tener un host de 16GB, se ajustó a 3GB para Windows y 2GB para Linux. Esto permite encender DC01, WKS01 y SRV-LNX01 simultáneamente sin ahogar el sistema anfitrión.
2. **Aislamiento de Red:** Se descarta el uso de red "Bridged" (puente). Todo el tráfico del dominio pasa por redes Host-Only (VMnet2, 3 y 4) para contener posibles infecciones o ataques de escalamiento (Fase 5).
3. **Discos Dinámicos:** Todas las VMs usan discos de asignación dinámica para ahorrar espacio en el SSD del host.