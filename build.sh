#!/usr/bin/env bash
set -euo pipefail

RAW_VER="${1:-$(grep -m1 '^VERSION=' cruncher | cut -d'"' -f2)}"
VERSION="${RAW_VER#v}"
PKG_NAME="cruncher"
ARCH="all"
PKG_DIR="build"
PREFIX_PATH="$PKG_DIR/data/data/com.termux/files/usr"
DEB_FILE="${PKG_NAME}_${VERSION}_${ARCH}.deb"

rm -rf "$PKG_DIR"
mkdir -p "$PKG_DIR/DEBIAN" \
         "$PREFIX_PATH/bin" \
         "$PREFIX_PATH/lib/rpgm" \
         "$PREFIX_PATH/share/doc/cruncher"

cp cruncher "$PREFIX_PATH/bin/cruncher"
cp README.md "$PREFIX_PATH/share/doc/cruncher"
cp tools/mvdecryptor "$PREFIX_PATH/bin/mvdecryptor"
cp tools/rgssdecryptor "$PREFIX_PATH/bin/rgssdecryptor"
cp tools/rpatool/rpatool.py "$PREFIX_PATH/bin/rpatool"
cp tools/unrpa/python-version/unrpa "$PREFIX_PATH/bin/unrpa"
cp -r tools/soldata-decryptor "$PREFIX_PATH/lib/soldata-decryptor"
cp tools/RgssDecrypter.exe "$PREFIX_PATH/lib/rpgm/RgssDecrypter.exe"

chmod 755 "$PREFIX_PATH/bin/"* \
          "$PREFIX_PATH/lib/soldata-decryptor/soldata-decryptor" \
          "$PKG_DIR/DEBIAN"

ln -sf cruncher "$PREFIX_PATH/bin/RenCruncher"
ln -sf cruncher "$PREFIX_PATH/bin/RPGMCruncher"
ln -sf cruncher "$PREFIX_PATH/bin/AceCruncher"
ln -sf cruncher "$PREFIX_PATH/bin/OtherCruncher"
ln -sf ../lib/soldata-decryptor/soldata-decryptor "$PREFIX_PATH/bin/soldata-decryptor"

INSTALLED_SIZE=$(du -sk "$PKG_DIR/data" | cut -f1)

command cat <<EOF > "$PKG_DIR/DEBIAN/control"
Package: ${PKG_NAME}
Version: ${VERSION}
Architecture: ${ARCH}
Maintainer: ${MAINTAINER:-$(git config user.name 2>/dev/null || echo "termux")}
Installed-Size: ${INSTALLED_SIZE}
Depends: bash, ffmpeg, imagemagick, python
Recommends: parallel, nodejs | nodejs-lts
Suggests: mono
Section: utils
Priority: optional
Description: Media compactor and archive helper for Ren'Py, RPGM, Godot, and other games on Termux
EOF

dpkg-deb --build --root-owner-group "$PKG_DIR" "$DEB_FILE"
echo "Built: $DEB_FILE"
