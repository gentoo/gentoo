# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit udev xorg-meson

DESCRIPTION="VMWare mouse input driver"

KEYWORDS="~amd64 ~x86"

DEPEND="x11-base/xorg-proto"

src_configure() {
	local XORG_CONFIGURE_OPTIONS=(
		-Dudev-rules-dir="$(get_udevdir)/rules.d"
	)
	xorg-meson_src_configure
}

src_install() {
	xorg-meson_src_install
	rm -r "${ED}"/usr/*/hal || die
}

pkg_postinst() {
	udev_reload
}

pkg_postrm() {
	udev_reload
}
