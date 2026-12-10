#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
#dnf5 install -y tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

#systemctl enable podman.socket

wget https://github.com/token2/token2-fido-bridge/releases/download/v0.1.4/token2-fido-bridge-0.1.4-1.fc44.x86_64.rpm
dnf5 -y install ./token2-fido-bridge-0.1.4-1.fc44.x86_64.rpm

dnf5 -y remove broadcom-wl kmod-nct6687d kmod-openrazer kmod-v4l2loopback kmod-wl kmod-xone kmod-zenergy nct6687d openrazer v4l2loopback xone-kmod-common zenergy zenergy-akmod-modules

dnf5 -y remove ayaneo-platform gcadapter_oc hid-fanatecff hid-fanatecff-akmod-modules hid-hori hid-hori-akmod-modules hid-tmff2 hid-tmff2-akmod-modules kmod-ayaneo-platform kmod-evdi kmod-gcadapter_oc kmod-hid-fanatecff kmod-hid-hori kmod-hid-tmff2 kmod-kvmfr kmod-logitech-trueforce kmod-new-lg4ff kmod-ryzen_smu kmod-sc0710 kmod-system76-driver kmod-system76-io kmod-t150-driver kmod-vhba kvmfr libevdi logitech-trueforce new-lg4ff new-lg4ff-akmod-modules ryzen_smu ryzen_smu-akmod-modules sc0710 system76-driver system76-io t150-driver vhba

KERNEL_VERSION="$(rpm -q --queryformat='%{VERSION}-%{RELEASE}.%{ARCH}' kernel-core)"

rm -f /usr/lib/modules-load.d/gcadapter_oc.conf
rm -f /etc/modules-load.d/gcadapter_oc.conf
rm -rf "/usr/lib/modules/$KERNEL_VERSION/extra/gcadapter_oc"
rm -f /usr/lib/modules-load.d/hid_hori.conf
rm -f /etc/modules-load.d/hid_hori.conf
rm -rf "/usr/lib/modules/$KERNEL_VERSION/extra/hid_hori"

export DRACUT_NO_XATTR=1
dracut --no-hostonly --kver "$KERNEL_VERSION" --reproducible --add ostree \
    -f "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"
chmod 0600 "/usr/lib/modules/$KERNEL_VERSION/initramfs.img"

