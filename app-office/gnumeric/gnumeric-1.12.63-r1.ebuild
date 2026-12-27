# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit flag-o-matic gnome.org libtool python-single-r1 xdg

DESCRIPTION="The GNOME Spreadsheet"
HOMEPAGE="https://gnome.pages.gitlab.gnome.org/gnumeric-web/"

LICENSE="|| ( GPL-2 GPL-3 )"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE="X +introspection perl python"
REQUIRED_USE="
	introspection? ( ${PYTHON_REQUIRED_USE} )
	python? ( introspection ${PYTHON_REQUIRED_USE} )
"

# Missing gnome-extra/libgnomedb required version in tree
# but its upstream is dead and will be dropped soon.

# lots of missing files, also fails tests due to 80-bit long story
# upstream bug #721556
RESTRICT="test"

RDEPEND="
	app-arch/bzip2
	virtual/zlib:=
	>=dev-libs/glib-2.40.0:2
	>=gnome-extra/libgsf-1.14.45:=
	>=x11-libs/goffice-0.10.63:0.10[introspection?]
	>=dev-libs/libxml2-2.4.12:2=
	>=x11-libs/pango-1.46.0:=
	>=dev-libs/fribidi-1.0.6

	>=x11-libs/gtk+-3.20.0:3[X?]
	x11-libs/cairo:=[svg(+)]

	introspection? (
		${PYTHON_DEPS}
		>=dev-libs/gobject-introspection-1.82.0-r2:=
	)
	perl? ( dev-lang/perl:= )
	python? (
		${PYTHON_DEPS}
		$(python_gen_cond_dep '
			dev-python/pygobject:3[${PYTHON_USEDEP}]
		')
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	app-text/docbook-xml-dtd:4.5
	app-text/yelp-tools
	dev-build/gtk-doc-am
	dev-util/glib-utils
	>=dev-util/intltool-0.35.0
	dev-util/itstool
	virtual/pkgconfig
"

pkg_setup() {
	if use introspection || use python; then
		python-single-r1_pkg_setup
	fi
}

src_prepare() {
	default

	# Manage gi overrides ourselves
	sed '/SUBDIRS/ s/introspection//' -i Makefile.{am,in} || die

	# Respect LINGUAS filtering from yelp.m4 when creating index.docbook symlinks
	# https://gitlab.gnome.org/GNOME/gnumeric/-/work_items/911
	sed -i \
		-e 's/for d in C \$(HELP_LINGUAS);/for d in C $(_HELP_LINGUAS);/' \
		doc/Makefile.{am,in} || die

	elibtoolize

	# Remove useless GPLv2 only file, bug #937619
	rm tools/win32/jhbuildrc.py || die
}

src_configure() {
	use X || append-cppflags -DGENTOO_GTK_HIDE_X11

	econf \
		--disable-gtk-doc \
		--disable-maintainer-mode \
		--disable-schemas-compile \
		--disable-static \
		--without-psiconv \
		--with-zlib \
		--without-gda \
		$(use_with python) \
		$(use_enable introspection) \
		$(use_with perl)
}

src_install() {
	default
	dodoc MAINTAINERS

	if use introspection; then
		python_moduleinto gi.overrides
		python_domodule introspection/gi/overrides/Gnm.py
	fi

	# no static archives
	find "${ED}" -name '*.la' -delete || die
}
