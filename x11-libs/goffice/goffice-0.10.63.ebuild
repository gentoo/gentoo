# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit gnome.org

DESCRIPTION="A library of document-centric objects and utilities"
HOMEPAGE="https://gitlab.gnome.org/GNOME/goffice/"

LICENSE="GPL-2"
SLOT="0.10"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~mips ~ppc ~ppc64 ~riscv ~sparc ~x86 ~x64-solaris"
IUSE="+introspection test"
RESTRICT="!test? ( test )"

# FIXME: add lasem to tree
RDEPEND="
	>=app-text/libspectre-0.2.6:=
	>=dev-libs/glib-2.40.0:2
	>=dev-libs/libxml2-2.4.12:2=
	dev-libs/libxslt
	>=gnome-base/librsvg-2.52.0:2
	>=gnome-extra/libgsf-1.14.24:=[introspection?]
	>=x11-libs/cairo-1.10:=[svg(+)]
	>=x11-libs/gdk-pixbuf-2.22:2
	>=x11-libs/gtk+-3.20:3
	>=x11-libs/pango-1.24:=
	x11-libs/libXext:=
	x11-libs/libXrender:=
	introspection? (
		>=dev-libs/gobject-introspection-1.82.0-r2:=
		>=gnome-extra/libgsf-1.14.23:=
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-lang/perl
	dev-util/glib-utils
	>=dev-util/intltool-0.35
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	test? ( x11-libs/gdk-pixbuf:2[jpeg] )
"

src_configure() {
	local myconf=(
		--disable-gtk-doc
		--disable-maintainer-mode
		--without-lasem
		--with-gtk
		--with-config-backend=gsettings
		$(use_enable introspection)
	)

	# https://gitlab.gnome.org/GNOME/goffice/-/work_items/70
	# https://gitlab.gnome.org/GNOME/goffice/-/work_items/80
	if use x86 || use arm || use ppc; then
		myconf+=( --without-long-double)
	fi

	econf "${myconf[@]}"
}

src_test() {
	# '.' expected as decimal separator
	local -x LC_ALL=C.UTF-8
	default
}

src_install() {
	default
	dodoc MAINTAINERS

	find "${ED}" -name '*.la' -delete || die
}
