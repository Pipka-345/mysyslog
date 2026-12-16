#!/bin/bash
set -eu
pkg=$1
arch=$(dpkg --print-architecture)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p packages "$root/DEBIAN"
deps="libc6"
drivers="libmysyslog-text (= 1.0), libmysyslog-json (= 1.0)"
case "$pkg" in
    mysyslog-meta)
        arch=all
        deps="libmysyslog (= 1.0), $drivers, libmysyslog-client (= 1.0), libmysyslog-daemon (= 1.0)" ;;
    libmysyslog-client|libmysyslog-daemon)
        install -Dm755 "build/${pkg#lib}" "$root/usr/bin/${pkg#lib}"
        deps="$deps, libmysyslog (= 1.0), $drivers" ;;
    libmysyslog*)
        install -Dm644 "build/$pkg.so" "$root/usr/lib/$pkg.so"
        echo 'activate-noawait ldconfig' > "$root/DEBIAN/triggers"
        if [[ $pkg == libmysyslog ]]; then
            install -Dm644 "$pkg/mysyslog.h" "$root/usr/include/mysyslog.h"
        else
            deps="$deps, libmysyslog (= 1.0)"
        fi ;;
    *) exit 2 ;;
esac
if [[ $pkg == libmysyslog-daemon ]]; then
    deps="$deps, systemd"
    install -Dm644 "$pkg/mysyslog.cfg" "$root/etc/mysyslog/mysyslog.cfg"
    echo /etc/mysyslog/mysyslog.cfg > "$root/DEBIAN/conffiles"
    install -Dm644 "$pkg/mysyslog-daemon.service" "$root/lib/systemd/system/mysyslog-daemon.service"
    cat > "$root/DEBIAN/postinst" <<'POST'
#!/bin/sh
set -e
if [ "$1" = configure ] && [ -d /run/systemd/system ]; then
    systemctl daemon-reload
    systemctl enable --now mysyslog-daemon.service
fi
POST
    cat > "$root/DEBIAN/prerm" <<'PRE'
#!/bin/sh
if [ "$1" = remove ] && [ -d /run/systemd/system ]; then
    systemctl disable --now mysyslog-daemon.service || true
fi
PRE
    chmod 755 "$root/DEBIAN/"{postinst,prerm}
fi
cat > "$root/DEBIAN/control" <<CONTROL
Package: $pkg
Version: 1.0
Architecture: $arch
Maintainer: MySyslog Lab <lab@example.invalid>
Section: utils
Priority: optional
Depends: $deps
Description: MySyslog logging project - $pkg
CONTROL
dpkg-deb --root-owner-group -Zxz --build "$root" "packages/${pkg}_1.0_$arch.deb"
