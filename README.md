# OpenWRT 24.10.8 + aic8800 para Raspberry Pi 3B+

Imagen personalizada de OpenWRT con el driver **AIC8800 Wi-Fi/Bluetooth USB** pre-instalado para Raspberry Pi 3B+.

## Contenido

- `package/kernel/aic8800/` - Paquete OpenWRT para el driver aic8800
- `build.sh` - Script de build para Linux/WSL
- `.github/workflows/build-openwrt.yml` - GitHub Actions para build automatizado

## Paquetes incluidos

- `kmod-aic8800` - Driver AIC8800 Wi-Fi/BT USB (kernel modules: `aic8800_fdrv.ko`, `aic_load_fw.ko`)
- `kmod-cfg80211`, `kmod-mac80211` - Stack 802.11
- `wpad-basic-mbedtls` - WPA supplicant
- `iw` - Herramientas wireless
- `usbutils` - Utilidades USB
- `luci` - Interfaz web LuCI completa

## Firmware incluido

El paquete incluye firmware para variante **aic8800DC** (compatible con la mayoría de chips AIC8800):
- `fmacfw_calib_8800dc*.bin` - Calibración FMAC
- `fmacfw_patch_8800dc*.bin` - Patches FMAC
- `fw_patch_8800dc*.bin` - Patches firmware
- `lmacfw_rf_8800dc.bin` - Firmware LMAC RF
- Archivos de configuración y power limit

## Opciones de build

### Opción 1: GitHub Actions (Recomendado, sin instalar nada)

1. Haz fork de este repo en GitHub
2. Ve a **Actions** → **Build OpenWRT with aic8800 for RPi 3B+**
3. Click **Run workflow** → **Run workflow**
4. Espera ~45-60 min
5. Descarga el artifact `openwrt-24.10.8-bcm27xx-bcm2710-aic8800`
6. O ve a **Releases** para descargar la imagen final

### Opción 2: Linux/WSL local

```bash
# En Ubuntu/Debian/WSL
git clone https://github.com/TU_USUARIO/openwrt-aic8800.git
cd openwrt-aic8800
chmod +x build.sh
./build.sh
```

La imagen final estará en `openwrt/bin/targets/bcm27xx/bcm2710/`

### Opción 3: Docker

```bash
docker run --rm -it -v $(pwd):/build ubuntu:24.04 bash -c "
  apt-get update && apt-get install -y git &&
  cd /build && ./build.sh
"
```

## Flashear en Raspberry Pi 3B+

### Desde Linux/macOS:
```bash
# Descomprimir y flashear (reemplaza /dev/sdX por tu SD)
gunzip -c openwrt-24.10.8-bcm27xx-bcm2710-rpi-3-squashfs-factory.img.gz | sudo dd of=/dev/sdX bs=4M status=progress conv=fsync
```

### Desde Windows:
1. Descarga **balenaEtcher** o **Rufus**
2. Selecciona el archivo `.img.gz` (Etcher lo descomprime automático)
3. Selecciona la SD card
4. Flash

## Verificar driver después del boot

```bash
# Ver módulos cargados
lsmod | grep aic8800

# Ver interfaces wireless
iw dev

# Ver logs del kernel
dmesg | grep -i aic8800

# Ver firmware cargado
ls /lib/firmware/aic8800/
```

## Estructura del driver

```
aic8800/
├── aic8800_fdrv/     # Driver Wi-Fi principal (~80 archivos)
│   ├── aic8800_fdrv.ko   # Kernel module Wi-Fi
├── aic_load_fw/      # Cargador firmware + Bluetooth
│   ├── aic_load_fw.ko    # Kernel module firmware loader
└── firmware/         # Firmware binarios (aic8800DC)
```

## Notas

- **Kernel**: 6.6.x (OpenWRT 24.10)
- **Arquitectura**: ARM Cortex-A53 (bcm2710)
- **Interfaz**: USB (CONFIG_USB_SUPPORT=y)
- **Modo**: FullMAC (CONFIG_RWNX_FULLMAC=y)
- **Bluetooth**: Incluido via aic_load_fw

## Troubleshooting

### Driver no carga:
```bash
# Verificar dependencias
modprobe cfg80211
modprobe mac80211
modprobe aic8800_fdrv
modprobe aic_load_fw

# Ver errores
dmesg -T | grep -i aic
```

### Firmware no encontrado:
```bash
# Verificar instalación
ls -la /lib/firmware/aic8800/

# Reinstalar paquete si falta
opkg update && opkg install kmod-aic8800 --force-reinstall
```

## Licencia

- Driver aic8800: GPL-3.0 (radxa-pkg/aic8800)
- OpenWRT: GPL-2.0
- Este packaging: GPL-2.0