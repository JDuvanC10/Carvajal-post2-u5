#!/bin/bash
# VBoxManage_commands.sh
# Laboratorio 5: VirtualBox - Creación y Gestión de Máquinas Virtuales
# Arquitectura de Computadores - Unidad 5
# Estudiante: Carvajal
# Curso: 2026

# ============================================================================
# PASO 1: CREACIÓN DE LA MÁQUINA VIRTUAL
# ============================================================================

echo "=== PASO 1: Creación de la VM Lab5-Alpine ==="

# Crear VM base
VBoxManage createvm --name "Lab5-Alpine" --ostype "Linux_64" --register

# Configurar recursos (1 GB RAM, 16 MB VRAM, 1 CPU, red NAT)
VBoxManage modifyvm "Lab5-Alpine" ^
    --memory 1024 ^
    --vram 16 ^
    --cpus 1 ^
    --nic1 nat

# Crear disco duro virtual (10 GB, asignación dinámica, formato VDI)
VBoxManage createmedium disk ^
    --filename "Lab5-Alpine.vdi" ^
    --size 10240 ^
    --format VDI

# Agregar controlador SATA
VBoxManage storagectl "Lab5-Alpine" --name "SATA" --add sata

# Conectar disco duro al controlador SATA
VBoxManage storageattach "Lab5-Alpine" ^
    --storagectl "SATA" ^
    --port 0 ^
    --device 0 ^
    --type hdd ^
    --medium "Lab5-Alpine.vdi"

# Agregar controlador IDE (para CD/DVD)
VBoxManage storagectl "Lab5-Alpine" --name "IDE" --add ide

# Conectar ISO de Alpine Linux al controlador IDE
VBoxManage storageattach "Lab5-Alpine" ^
    --storagectl "IDE" ^
    --port 0 ^
    --device 0 ^
    --type dvddrive ^
    --medium "alpine-standard-3.19.0-x86_64.iso"

echo "✅ Checkpoint 1: VM creada y configurada"
echo ""

# ============================================================================
# PASO 2: INSTALACIÓN DE ALPINE LINUX
# ============================================================================

echo "=== PASO 2: Instalación de Alpine Linux (manual desde VirtualBox GUI) ==="
echo ""
echo "Pasos dentro de la VM:"
echo "1. Inicia la VM: VBoxManage startvm 'Lab5-Alpine' --type gui"
echo "2. Ejecuta: setup-alpine"
echo "3. Responde el formulario interactivo:"
echo "   - Keyboard layout: us"
echo "   - Hostname: lab5-vm"
echo "   - Network: eth0, dhcp"
echo "   - DNS: 8.8.8.8"
echo "   - Root password: [tu contraseña]"
echo "   - Timezone: America/Bogota"
echo "   - NTP: chrony"
echo "   - Mirror: 1"
echo "   - SSH: openssh"
echo "   - Disk: sda, sys (instalación completa)"
echo "4. Espera ~2 minutos"
echo "5. Apaga: poweroff"
echo ""

# Iniciar VM
VBoxManage startvm "Lab5-Alpine" --type gui

echo "✅ Checkpoint 2: Alpine Linux instalado y operativo"
echo ""

# ============================================================================
# PASO 3: CONFIGURACIÓN DE MODOS DE RED
# ============================================================================

echo "=== PASO 3: Configuración de Modos de Red ==="
echo ""

# Apagar VM antes de cambiar configuración
echo "Apagando VM..."
VBoxManage controlvm "Lab5-Alpine" poweroff

# --- MODO 1: NAT (ya configurado por defecto) ---
echo ""
echo "Modo 1: NAT (predeterminado)"
echo "  - IP esperada: 10.0.2.15"
echo "  - Gateway: 10.0.2.2"
echo "  - Internet: ✅ SÍ"
echo ""
echo "  Verificar dentro de la VM:"
echo "    # ip addr show eth0"
echo "    # ping -c 3 8.8.8.8"
echo ""

# --- MODO 2: Host-Only ---
echo "Modo 2: Host-Only"
echo "Crear interfaz Host-Only (si no existe):"
VBoxManage hostonlyif create

echo "Cambiar NIC1 a Host-Only:"
VBoxManage modifyvm "Lab5-Alpine" --nic1 hostonly --hostonlyadapter1 "vboxnet0"

echo "  - IP esperada: 192.168.56.101"
echo "  - Internet: ❌ NO"
echo ""
echo "  Verificar desde el anfitrión:"
echo "    # ping 192.168.56.101 (debe responder)"
echo ""
echo "  Verificar dentro de la VM:"
echo "    # ip addr show eth0"
echo "    # ping 8.8.8.8 (debe fallar)"
echo ""

# --- MODO 3: Bridge ---
echo "Modo 3: Bridge"
echo "Cambiar NIC1 a Bridge (en Ethernet):"
VBoxManage modifyvm "Lab5-Alpine" --nic1 bridged --bridgeadapter1 "Ethernet"

echo "  - IP esperada: 192.168.1.x (del router local DHCP)"
echo "  - Internet: ✅ SÍ"
echo ""
echo "  Verificar dentro de la VM:"
echo "    # ip addr show eth0"
echo ""

# Reiniciar en NAT para los siguientes pasos
VBoxManage modifyvm "Lab5-Alpine" --nic1 nat

echo "✅ Checkpoint 3: Modos de red probados y documentados"
echo ""

# ============================================================================
# PASO 4: GESTIÓN DE SNAPSHOTS
# ============================================================================

echo "=== PASO 4: Gestión de Snapshots ==="
echo ""

# Iniciar VM para tomar snapshots en caliente
VBoxManage startvm "Lab5-Alpine" --type gui

echo "Esperando a que la VM esté lista..."
echo "Presiona Enter para continuar una vez que Alpine esté iniciado..."
read -p ""

# Snapshot 1: Estado base
echo "Creando snapshot base..."
VBoxManage snapshot "Lab5-Alpine" take "snap_base" ^
    --description "Alpine Linux 3.19 recién instalado, sin modificaciones"

echo "✅ Snapshot 'snap_base' creado"
echo ""

# Dentro de la VM, instalar software (manual):
echo "Dentro de la VM, ejecuta:"
echo "  # apk update"
echo "  # apk add curl wget nano htop"
echo ""
echo "Presiona Enter una vez que hayas instalado el software..."
read -p ""

# Snapshot 2: Con software
echo "Creando snapshot con herramientas..."
VBoxManage snapshot "Lab5-Alpine" take "snap_con_herramientas" ^
    --description "Alpine con curl, wget, nano y htop instalados"

echo "✅ Snapshot 'snap_con_herramientas' creado"
echo ""

# Listar snapshots
echo "Listando todos los snapshots:"
VBoxManage snapshot "Lab5-Alpine" list

echo ""
echo "Restaurando al snapshot base..."
VBoxManage controlvm "Lab5-Alpine" poweroff

echo "Esperando a que se apague..."
timeout /t 3 /nobreak

VBoxManage snapshot "Lab5-Alpine" restore "snap_base"

echo "Reiniciando desde snapshot base..."
VBoxManage startvm "Lab5-Alpine" --type gui

echo ""
echo "Verifica dentro de la VM que curl NO está instalado:"
echo "  # apk info curl (debe estar vacío)"
echo ""

echo "✅ Checkpoint 4: Snapshots creados y restauración verificada"
echo ""

# ============================================================================
# PASO 5: EXPORTACIÓN EN FORMATO OVA
# ============================================================================

echo "=== PASO 5: Exportación en Formato OVA ==="
echo ""

# Apagar VM
echo "Apagando VM para exportar..."
VBoxManage controlvm "Lab5-Alpine" poweroff

echo "Esperando..."
timeout /t 3 /nobreak

# Exportar en formato OVA
echo "Exportando VM a formato OVA..."
VBoxManage export "Lab5-Alpine" ^
    --output "Lab5-Alpine-export.ova" ^
    --manifest ^
    --options manifest

echo ""
echo "Verificando archivo exportado..."
dir Lab5-Alpine-export.ova

echo ""
echo "✅ Checkpoint 5: VM exportada a formato OVA"
echo ""

# ============================================================================
# INFORMACIÓN FINAL
# ============================================================================

echo "=== LABORATORIO COMPLETADO ==="
echo ""
echo "Estructura de entregas:"
echo "  - README.md: Documentación completa"
echo "  - VBoxManage_commands.sh: Este archivo (todos los comandos)"
echo "  - capturas/: Capturas de los 5 checkpoints"
echo "  - Lab5-Alpine-export.ova: Archivo exportado (NO subir a Git)"
echo ""
echo "Próximos pasos:"
echo "  1. Tomar capturas de cada checkpoint"
echo "  2. Guardarlas en la carpeta capturas/"
echo "  3. Hacer commits en Git"
echo "  4. Subir a GitHub: https://github.com/JDuvanC10/Carvajal-post2-u5"
echo ""
