# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..15} )
PYTHON_REQ_USE="threads(+)"

inherit gnome.org gnome2-utils meson python-single-r1 xdg

DESCRIPTION="Video player for GNOME"
HOMEPAGE="https://apps.gnome.org/Showtime/"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

REQUIRED_USE="
	${PYTHON_REQUIRED_USE}
"

DEPEND="${PYTHON_DEPS}
	>=gui-libs/gtk-4.18.0:4[introspection]
	>=gui-libs/libadwaita-1.8_alpha:1[introspection]
"
RDEPEND="${DEPEND}
	dev-libs/glib:2[introspection]
	$(python_gen_cond_dep '
		dev-python/pygobject:3[${PYTHON_USEDEP}]
	')
	media-libs/gstreamer:1.0[introspection]
	media-libs/gst-plugins-base:1.0[introspection,opengl]
	media-libs/gst-plugins-bad:1.0[introspection]
	media-libs/graphene[introspection]

	media-plugins/gst-plugin-gtk4:1.0
	media-plugins/gst-plugins-meta:1.0
"
BDEPEND="
	>=dev-libs/gobject-introspection-1.86.0:=
	>=dev-util/blueprint-compiler-0.17
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
"

pkg_setup() {
	python-single-r1_pkg_setup
}

src_install() {
	meson_src_install
	python_fix_shebang "${ED}"/usr/bin/showtime
	python_optimize
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
