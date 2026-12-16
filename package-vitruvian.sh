#!/bin/sh
# Builds haikudvr_<version>_amd64.deb (run make -f Makefile.vitruvian first). The package installs only on the vos
# version it was built on.
set -e
umask 022   # (the folders in the package must not be group-writable)
cd "$(dirname "$0")"
ver=$(sed -n 's/.*\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p' VERSION | head -1)-3
vos=$(dpkg-query -W -f='${Version}' vos)
root=$(mktemp -d)
chmod 755 "$root"
doc="$root/usr/share/doc/haikudvr"
mkdir -p "$root/DEBIAN" "$root/system/apps" "$root/system/servers" "$root/system/lib/haikudvr" "$root/usr/bin" "$doc"
install -m 755 out-vitruvian/HaikuDVR "$root/system/apps/HaikuDVR"
install -m 755 out-vitruvian/dvr_server "$root/system/servers/dvr_server"
install -m 644 libhdhomerun/libhdhomerun.so "$root/system/lib/haikudvr/libhdhomerun.so"
ln -s /system/apps/HaikuDVR "$root/usr/bin/HaikuDVR"
install -m 644 LICENSE "$doc/copyright"
install -m 644 libhdhomerun/LICENSE "$doc/LICENSE.libhdhomerun"
cat > "$root/DEBIAN/postinst" <<'END'
#!/bin/sh
# a .deb carries no file attributes, and icons and signatures are looked up in them: copied from the resources
for program in /system/apps/HaikuDVR /system/servers/dvr_server; do
	resattr -O -o $program $program || true
	mimeset -f $program || true
done
END
cat > "$root/DEBIAN/postrm" <<'END'
#!/bin/sh
# HaikuDVR links the recorder into each user's boot launch folder; on removal the links would lead nowhere
if [ "$1" = remove ] || [ "$1" = purge ]; then
	for link in /home/*/config/settings/boot/launch/dvr_server; do
		[ "$(readlink "$link")" = /system/servers/dvr_server ] && rm -f "$link"
	done
fi
exit 0
END
chmod 755 "$root/DEBIAN/postinst" "$root/DEBIAN/postrm"
# the entry in the Deskbar's Applications menu
mkdir -p "$root/system/data/deskbar/menu/Applications"
ln -s /system/apps/HaikuDVR "$root/system/data/deskbar/menu/Applications/HaikuDVR"
cat > "$root/DEBIAN/control" <<EOC
Package: haikudvr
Version: $ver
Architecture: amd64
Maintainer: ablyssx74 <noreply@users.noreply.github.com>
Depends: vos (>= 0.7.0+git250), vos (<< 0.8~), htv (>= 1.3.5-2), libcurl4t64, libsqlite3-0, libstdc++6
Section: video
Priority: optional
Description: HaikuDVR, a recorder for HDHomeRun tuners, for Vitruvian
 Live TV, a programme guide and scheduled recordings from SiliconDust HDHomeRun network tuners.
EOC
dpkg-deb --root-owner-group --build "$root" "haikudvr_${ver}_amd64.deb"
