# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MY_PV="$(ver_cut 1-3)-$(ver_cut 5)"

inherit desktop udev unpacker xdg-utils

DESCRIPTION="A modern and intuitive control software for the Batronix USB programming devices"
HOMEPAGE="https://www.batronix.com"
SRC_URI="https://www.batronix.com/exe/Batronix/Prog-Express/deb/${PN}-${MY_PV}.amd64.deb"
S="${WORKDIR}"

LICENSE="prog-express"
SLOT="0"
KEYWORDS="-* ~amd64"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/glib:2
	dev-db/sqlite:3
	dev-dotnet/libgdiplus
	dev-lang/mono
	x11-libs/gtk+:2
	virtual/libusb:1
	virtual/udev
"

QA_PREBUILT="
	usr/lib/prog-express/libHarfBuzzSharp.so
	usr/lib/prog-express/libSkiaSharp.so
	usr/lib/prog-express/libatksharpglue-2.so
	usr/lib/prog-express/libgdksharpglue-2.so
	usr/lib/prog-express/libglibsharpglue-2.so
	usr/lib/prog-express/libgtksharpglue-2.so
	usr/lib/prog-express/libpangosharpglue-2.so
	usr/lib/prog-express/BxFirmware/libatksharpglue-2.so
	usr/lib/prog-express/BxFirmware/libgdksharpglue-2.so
	usr/lib/prog-express/BxFirmware/libglibsharpglue-2.so
	usr/lib/prog-express/BxFirmware/libgtksharpglue-2.so
	usr/lib/prog-express/BxFirmware/libpangosharpglue-2.so
	usr/lib/prog-express/BxFirmware/sbin/bxfxload.bin
"

src_unpack() {
	unpack_deb ${A}
}

src_prepare() {
	default

	# Remove unsupported arches
	local unsuported_arches=(
		loongarch64
		musl-arm
		musl-arm64
		musl-loongarch64
		musl-riscv64
		riscv64
	)
	rm -r usr/lib/prog-express/${unspported_arches[@]} || die

	gunzip usr/share/man/man1/*.gz || die
}

src_install() {
	dobin usr/bin/prog-express
	dosbin usr/sbin/bxfxload

	insinto /usr/lib
	doins -r usr/lib/prog-express

	insinto /usr/share/metainfo
	doins usr/share/metainfo/prog-express.metainfo.xml

	#insinto /usr/lib/prog-express
	#doins "${FILESDIR}"/pe.exe.config

	udev_dorules usr/lib/udev/rules.d/85-batronix-devices.rules

	doicon usr/share/pixmaps/prog-express.png
	domenu usr/share/applications/prog-express.desktop
	doman usr/share/man/man1/prog-express.1
}

pkg_postinst() {
	udev_reload
	xdg_desktop_database_update
	xdg_icon_cache_update
}

pkg_postrm() {
	udev_reload
	xdg_desktop_database_update
	xdg_icon_cache_update
}
