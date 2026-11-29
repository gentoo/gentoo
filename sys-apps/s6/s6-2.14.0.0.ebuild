# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit optfeature toolchain-funcs

DESCRIPTION="skarnet.org's small and secure supervision software suite"
HOMEPAGE="https://www.skarnet.org/software/s6/"
SRC_URI="https://www.skarnet.org/software/${PN}/${P}.tar.gz"

LICENSE="ISC"
SLOT="0/$(ver_cut 1-2)"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~mips ~ppc ~ppc64 ~riscv ~x86"
IUSE="+execline"

RDEPEND="
	>=dev-libs/skalibs-2.14.5.0:=
	execline? ( dev-lang/execline:= )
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
		--with-lib="${EPREFIX}/usr/$(get_libdir)/skalibs"
		--with-sysdeps="${EPREFIX}/usr/$(get_libdir)/skalibs"

		--enable-pkgconfig
		--pkgconfdir="${EPREFIX}/usr/$(get_libdir)/pkgconfig"

		--enable-shared
		--disable-allstatic
		--disable-static
		--disable-static-libc
		$(use_enable execline)
	)

	econf "${myconf[@]}"
}

pkg_postinst() {
	optfeature "man pages" app-doc/s6-man-pages
}
