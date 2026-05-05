# Laboratorio 5: VirtualBox — Creación y Gestión de Máquinas Virtuales

**Curso:** Arquitectura de Computadores - Unidad 5  
**Tema:** Emuladores y Virtualización  
**Estudiante:** Carvajal  
**Usuario GitHub:** JDuvanC10  
**Fecha:** Mayo 2026

## Objetivo

Crear y configurar una máquina virtual Linux funcional usando VirtualBox, configurar modos de red, gestionar snapshots, exportar la VM en formato OVF/OVA y documentar todo el proceso en GitHub.

## Requisitos del Sistema

- **VirtualBox 7.x** (descargable desde virtualbox.org)
- **Alpine Linux 3.19** ISO (~200 MB)
- **Mínimo 4 GB de RAM** disponible en el anfitrión
- **Mínimo 15 GB de espacio en disco**
- **Git instalado**
- **Sistema Operativo:** Windows 10/11

## Estructura del Proyecto

```
Carvajal-post2-u5/
├── README.md                    # Este archivo
├── VBoxManage_commands.sh       # Todos los comandos del laboratorio
├── capturas/                    # Capturas de pantalla (5 checkpoints)
│   ├── cp1_vm_config.png        # Checkpoint 1: VM creada
│   ├── cp2_alpine_boot.png      # Checkpoint 2: Alpine instalado
│   ├── cp3_red_nat.png          # Checkpoint 3a: Modo NAT
│   ├── cp3_red_hostonly.png     # Checkpoint 3b: Modo Host-Only
│   ├── cp4_snapshots.png        # Checkpoint 4: Snapshots
│   └── cp5_export_ova.png       # Checkpoint 5: Exportación OVA
└── src/
    └── dosbox.conf             # (NO necesario para este lab)
```

## Pasos del Laboratorio

### Paso 1: Descarga e Instalación

1. **Descargar VirtualBox 7.x**
   ```powershell
   # Desde https://virtualbox.org/
   ```

2. **Descargar Alpine Linux 3.19**
   ```powershell
   # Desde https://alpinelinux.org/downloads/
   # Seleccionar: Standard x86_64 (~200 MB)
   ```

3. **Instalar VirtualBox** en el sistema

### Paso 2: Crear la Máquina Virtual

**Opción A: Interfaz Gráfica**
- Machine → New
- Nombre: `Lab5-Alpine`
- Tipo: Linux
- Versión: Other Linux (64-bit)
- RAM: 1024 MB
- Disco: 10 GB (VDI, asignación dinámica)

**Opción B: Línea de Comandos (Windows PowerShell)**
```powershell
VBoxManage createvm --name "Lab5-Alpine" --ostype "Linux_64" --register
VBoxManage modifyvm "Lab5-Alpine" --memory 1024 --vram 16 --cpus 1 --nic1 nat
VBoxManage createmedium disk --filename "Lab5-Alpine.vdi" --size 10240 --format VDI
VBoxManage storagectl "Lab5-Alpine" --name "SATA" --add sata
VBoxManage storageattach "Lab5-Alpine" --storagectl "SATA" --port 0 --device 0 --type hdd --medium "Lab5-Alpine.vdi"
VBoxManage storagectl "Lab5-Alpine" --name "IDE" --add ide
VBoxManage storageattach "Lab5-Alpine" --storagectl "IDE" --port 0 --device 0 --type dvddrive --medium "alpine-standard-3.19.0-x86_64.iso"
```

✅ **Checkpoint 1:** VM creada con 1 GB RAM, 10 GB disco, ISO adjuntada

### Paso 3: Instalar Alpine Linux

1. **Inicia la VM** desde VirtualBox
2. **Ejecuta el instalador:**
   ```bash
   localhost:~# setup-alpine
   ```

3. **Responde el formulario interactivo:**
   - Keyboard layout: `us`
   - Hostname: `lab5-vm`
   - Network interface: `eth0`
   - IP address: `dhcp`
   - DNS nameserver: `8.8.8.8`
   - Root password: `[Tu contraseña segura]`
   - Timezone: `America/Bogota`
   - NTP client: `chrony`
   - Mirror: `1`
   - SSH server: `openssh`
   - Disk to use: `sda`
   - How to use disk: `sys`
   - Confirm: `y`

4. **Espera a que termine (~2 minutos)**

5. **Apaga la VM:**
   ```bash
   localhost:~# poweroff
   ```

6. **Retira el ISO en VirtualBox:**
   - Settings → Storage → IDE → Remove Disk

✅ **Checkpoint 2:** Alpine arranca desde disco, login funciona, internet confirma ping

### Paso 4: Configurar Modos de Red

**Verificar modo NAT (predeterminado)**
```bash
# Dentro de la VM
lab5-vm:~# ip addr show eth0
lab5-vm:~# ping -c 3 8.8.8.8
```
**IP esperada:** 10.0.2.15

---

**Cambiar a Host-Only**
```powershell
# En Windows PowerShell (VM apagada)
VBoxManage modifyvm "Lab5-Alpine" --nic1 hostonly --hostonlyadapter1 "vboxnet0"
# Iniciar VM y verificar:
# ip addr show eth0 → 192.168.56.x
# ping 8.8.8.8 → Sin respuesta (sin internet)
```

---

**Cambiar a Bridge**
```powershell
# En Windows PowerShell (VM apagada)
VBoxManage modifyvm "Lab5-Alpine" --nic1 bridged --bridgeadapter1 "Ethernet"
# Iniciar VM y verificar IP de la red local
```

✅ **Checkpoint 3:** Probados 2+ modos, documentadas IPs en cada modo

### Paso 5: Crear Snapshots

```powershell
# Snapshot base (Alpine recién instalado)
VBoxManage snapshot "Lab5-Alpine" take "snap_base" --description "Alpine Linux 3.19 recién instalado, sin modificaciones"

# Dentro de la VM: instalar software
lab5-vm:~# apk update
lab5-vm:~# apk add curl wget nano htop

# Snapshot con herramientas
VBoxManage snapshot "Lab5-Alpine" take "snap_con_herramientas" --description "Alpine con curl, wget, nano y htop"

# Listar snapshots
VBoxManage snapshot "Lab5-Alpine" list

# Restaurar al base
VBoxManage controlvm "Lab5-Alpine" poweroff
VBoxManage snapshot "Lab5-Alpine" restore "snap_base"
VBoxManage startvm "Lab5-Alpine" --type gui
```

✅ **Checkpoint 4:** 2 snapshots creados, restauración funciona, software desaparece al restaurar

### Paso 6: Exportar en Formato OVA

```powershell
# Apagar VM
VBoxManage controlvm "Lab5-Alpine" poweroff

# Exportar
VBoxManage export "Lab5-Alpine" --output "Lab5-Alpine-export.ova" --manifest --options manifest

# Verificar
dir Lab5-Alpine-export.ova
```

**Resultado:** Archivo .ova (~1-3 GB)

✅ **Checkpoint 5:** Archivo .ova generado, documentado pero NO subido a Git

## Tabla de IPs por Modo de Red

| Modo | IP | Rango | Internet | Notas |
|------|-----|-------|----------|-------|
| NAT | 10.0.2.15 | 10.0.2.x | ✅ | Predeterminado, VM accede a internet |
| Host-Only | 192.168.56.101 | 192.168.56.x | ❌ | Aislada, solo VM ↔ anfitrión |
| Bridge | DHCP local | 192.168.1.x | ✅ | Conectada a red física |

## Árbol de Snapshots

```
Lab5-Alpine
├── snap_base (Checkpoint: creado)
│   └── snap_con_herramientas (Checkpoint: creado → restaurado → borrado)
└── [Estado actual: restaurado a snap_base]
```

## Commits Git

```bash
# Desde c:\Users\Usurio\Documents\ARQUITECTURA DE COMPUTADORES 2026\Carvajal-post2-u5

git init
git checkout -b main

# Commit 1: Estructura inicial
git add README.md VBoxManage_commands.sh
git commit -m "chore: estructura inicial del repositorio lab VirtualBox"

# Commit 2: VM creada e instalada
git add capturas/
git commit -m "feat: VM Lab5-Alpine creada e instalada con Alpine Linux 3.19"

# Commit 3: Configuración y snapshots
git commit -m "feat: modos de red configurados y snapshots creados/restaurados"

# Configurar usuario (si es necesario)
git config user.name "Carvajal"
git config user.email "tu.email@example.com"

# Cambiar rama a main
git branch -M main

# Agregar origen (REEMPLAZAR TU_USUARIO)
git remote add origin https://github.com/JDuvanC10/Carvajal-post2-u5.git

# Push
git push -u origin main
```

## Conclusiones Técnicas

### Diferencias entre Modos de Red

1. **NAT:** Ideal para desarrollo sin exponer la VM. La VM accede a internet a través del anfitrión mediante traducción de direcciones.

2. **Host-Only:** Perfecto para laboratorios aislados donde no se necesita internet pero sí comunicación con el anfitrión.

3. **Bridge:** Expone la VM directamente a la red física, como si fuera una máquina física más en la red.

### Utilidad de Snapshots

Los snapshots permiten:
- **Experimentación segura:** Cambiar configuraciones sin miedo a perder el estado base
- **Recuperación rápida:** Volver a un estado conocido en segundos
- **Versionado de sistema:** Guardar estados después de cada hito importante

### Exportación OVA

- **Ventaja:** Archivo único, portable, puede importarse en otra VM
- **Desventaja:** Tamaño grande (~1-3 GB), no se recomienda guardar en Git
- **Alternativa:** Guardar en Google Drive, OneDrive o compartir el comando de creación

## Referencias

- [VirtualBox Official Documentation](https://www.virtualbox.org/manual/)
- [Alpine Linux Installation Guide](https://wiki.alpinelinux.org/wiki/Installation)
- [VBoxManage Command Reference](https://www.virtualbox.org/manual/ch08.html)

---

**Nota:** El archivo `dosbox.conf` en `src/` es de un laboratorio anterior y NO es necesario para este proyecto.
