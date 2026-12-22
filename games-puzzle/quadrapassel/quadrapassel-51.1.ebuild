# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MESON_MIN_VER="1.10"

inherit gnome.org gnome2-utils meson vala xdg

DESCRIPTION="Fit falling blocks together"
HOMEPAGE="https://gitlab.gnome.org/GNOME/quadrapassel"

LICENSE="GPL-3+ CC-BY-SA-3.0 LGPL-3+"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~riscv ~x86"

RDEPEND="
	>=gui-libs/gtk-4.4:4
	>=gui-libs/libadwaita-1.8:1
	>=dev-libs/libmanette-0.2.10

	media-libs/libsndfile
	media-libs/openal
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-util/blueprint-compiler
	dev-util/itstool
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	$(vala_depend)
	gui-libs/libadwaita:1[vala]
	dev-libs/libmanette[vala]
"

src_prepare() {
	default
	vala_setup
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
