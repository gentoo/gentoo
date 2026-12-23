# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit optfeature toolchain-funcs

DESCRIPTION="Service manager for the s6 supervision suite"
HOMEPAGE="https://www.skarnet.org/software/s6-rc/"
SRC_URI="https://www.skarnet.org/software/${PN}/${P}.tar.gz"

LICENSE="ISC"
SLOT="0/$(ver_cut 1-2)"
KEYWORDS="~amd64 ~arm ~x86"
IUSE="system-init"

RDEPEND="
	>=dev-lang/execline-2.10.0.0:=
	>=dev-libs/skalibs-2.16.0.0:=
	>=sys-apps/s6-2.15.1.1:=[execline]
	system-init? ( || ( sys-apps/s6-linux-init sys-apps/sysvinit ) )
"
DEPEND="${RDEPEND}"

HTML_DOCS=( doc/. )

src_prepare() {
	default

	# Avoid QA warning for LDFLAGS addition
	sed -i -e 's/.*-Wl,--hash-style=both$/:/' configure || die

	sed -i -e '/AR := /d' -e '/RANLIB := /d' Makefile || die
}

src_configure() {
	tc-export AR CC RANLIB

	local myconf=(
		--bindir="${EPREFIX}/bin"
		--dynlibdir="${EPREFIX}/$(get_libdir)"
		--libdir="${EPREFIX}/usr/$(get_libdir)/${PN}"
		--libexecdir="${EPREFIX}/lib/s6"
		--with-dynlib="${EPREFIX}/$(get_libdir)"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/execline"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/s6"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/skalibs"
		--with-sysdeps="${EPREFIX}/usr/$(get_libdir)/skalibs"

		--enable-pkgconfig
		--pkgconfdir="${EPREFIX}/usr/$(get_libdir)/pkgconfig"

		--enable-shared
		--disable-allstatic
		--disable-static
		--disable-static-libc
	)

	econf "${myconf[@]}"
}

pkg_postinst() {
	optfeature "man pages" app-doc/s6-rc-man-pages
}
