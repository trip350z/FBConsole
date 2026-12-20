#!/bin/bash
set -eu
cd "$(dirname "$0")"
test "$(dpkg --print-architecture)" = amd64
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
p=$tmp/root
mkdir -p bin "$p/DEBIAN" "$p/usr/share/applications" "$p/usr/share/icons/hicolor/256x256/apps" "$p/usr/share/doc/fbconsole"
ln -s /usr/lib/x86_64-linux-gnu/libQt6Pas.so.6 "$tmp/libQt6Pas.so"
lazbuild --pcp="$tmp/laz" --ws=qt6 --opt="-Fl$tmp" FBConsole.lpi
install -Ds bin/FBConsole-0.3.80 "$p/usr/lib/fbconsole/fbconsole"
install -m644 assets/FBConsole-linux.ico "$p/usr/lib/fbconsole/FBConsole.ico"
mkdir -p "$p/usr/bin"
printf '%s\n' '#!/bin/sh' 'umask 077' 'exec /usr/lib/fbconsole/fbconsole "$@"' > "$p/usr/bin/fbconsole"
chmod 755 "$p/usr/bin/fbconsole"
python3 -c 'from PIL import Image; import sys; Image.open("assets/FBConsole-app-icon.png").resize((256,256),Image.Resampling.LANCZOS).save(sys.argv[1])' "$p/usr/share/icons/hicolor/256x256/apps/fbconsole.png"
cp -r third_party README.md docs/{FBConsole_UsersGuide_ja_0.3.80.pdf,compatibility-0.3.80.md} "$p/usr/share/doc/fbconsole/"
cat > "$p/usr/share/applications/fbconsole.desktop" <<'DESK'
[Desktop Entry]
Type=Application
Name=FBConsole
Comment=Manage Firebird databases
Comment[ja]=Firebirdデータベースを管理します
Exec=fbconsole
Icon=fbconsole
Terminal=false
Categories=Development;Database;
DESK
cat > "$p/DEBIAN/control" <<CTRL
Package: fbconsole
Version: 0.3.80-1
Section: database
Priority: optional
Architecture: amd64
Maintainer: Local Build <local@localhost>
Installed-Size: $(du -sk "$p/usr"|cut -f1)
Depends: libc6, libx11-6, libqt6pas6, qt6-qpa-plugins
Suggests: libfbclient2
Homepage: https://github.com/trip350z/FBConsole
Description: Qt6 administration tool for Firebird databases
 Includes a Japanese user guide. A Firebird client is required for connections.
CTRL
dpkg-deb --root-owner-group --build "$p" ../fbconsole_0.3.80-1_amd64.deb
