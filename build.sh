#!/bin/bash
# Build script for OpenWRT 24.10.8 with aic8800 driver for Raspberry Pi 3B+
# Run this on a Linux machine (Ubuntu/Debian/WSL)

set -e

OPENWRT_VERSION="24.10.8"
TARGET="bcm27xx/bcm2710"
WORKDIR="$(pwd)"

echo "=== OpenWRT aic8800 Custom Image Builder ==="
echo "Target: Raspberry Pi 3B+ ($TARGET)"
echo "OpenWRT Version: $OPENWRT_VERSION"
echo "Workdir: $WORKDIR"
echo

# Install dependencies
echo ">>> Instalando dependencias..."
sudo apt-get update
sudo apt-get install -y build-essential clang flex bison g++ gawk \
    gcc-multilib g++-multilib gettext git libncurses5-dev libssl-dev \
    python3 python3-venv python3-setuptools rsync unzip zlib1g-dev \
    file wget curl time ccache

# Clone OpenWRT source
echo ">>> Clonando OpenWRT $OPENWRT_VERSION..."
if [ ! -d "openwrt" ]; then
    git clone --branch v${OPENWRT_VERSION} --depth 1 https://git.openwrt.org/openwrt/openwrt.git
fi

cd openwrt

# Add aic8800 package feed
echo ">>> Agregando feed aic8800..."
mkdir -p package/feeds/custom
ln -sf "$WORKDIR/package/kernel/aic8800" package/feeds/custom/aic8800

# Update feeds
echo ">>> Actualizando feeds..."
./scripts/feeds update -a
./scripts/feeds install -a

# Configure for Raspberry Pi 3B+
echo ">>> Configurando para Raspberry Pi 3B+..."
cat > .config << EOF
CONFIG_TARGET_bcm27xx=y
CONFIG_TARGET_bcm27xx_bcm2710=y
CONFIG_TARGET_BOARD="bcm27xx"
CONFIG_TARGET_ARCH_PACKAGES="bcm27xx_bcm2710"
CONFIG_TARGET_ROOTFS_PARTSIZE=256
CONFIG_TARGET_KERNEL_PARTSIZE=32
CONFIG_KERNEL_BUILD_USER="builder"
CONFIG_KERNEL_BUILD_DOMAIN="openwrt"
CONFIG_KERNEL_BUILD_TIMESTAMP_FILE=""
CONFIG_PACKAGE_kmod-aic8800=y
CONFIG_PACKAGE_kmod-cfg80211=y
CONFIG_PACKAGE_kmod-mac80211=y
CONFIG_PACKAGE_kmod-mac80211-backports=y
CONFIG_PACKAGE_wpad-basic-mbedtls=y
CONFIG_PACKAGE_iw=y
CONFIG_PACKAGE_usbutils=y
CONFIG_PACKAGE_kmod-usb-core=y
CONFIG_PACKAGE_kmod-usb2=y
CONFIG_PACKAGE_kmod-usb3=y
CONFIG_PACKAGE_kmod-usb-ohci=y
CONFIG_PACKAGE_kmod-usb-uhci=y
CONFIG_PACKAGE_ca-bundle=y
CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-mod-network=y
CONFIG_PACKAGE_luci-mod-system=y
CONFIG_PACKAGE_luci-mod-status=y
CONFIG_PACKAGE_luci-theme-bootstrap=y
EOF

# Expand config
make defconfig

# Download sources
echo ">>> Descargando fuentes..."
make download -j$(nproc)

# Build
echo ">>> Compilando imagen (esto puede tardar 30-60 min)..."
make -j$(nproc) V=s

# Find output
echo ">>> Imagen generada:"
find bin/targets/bcm27xx/bcm2710 -name "*.img.gz" -o -name "*.img" | head -5

echo
echo "=== ¡Build completado! ==="
echo "Imagen en: bin/targets/bcm27xx/bcm2710/"
echo "Flashear con: gunzip -c *.img.gz | sudo dd of=/dev/sdX bs=4M status=progress"