# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit toolchain-funcs

DESCRIPTION="Frontend to the s6 init system"
HOMEPAGE="https://skarnet.org/software/s6-frontend/"
SRC_URI="https://www.skarnet.org/software/${PN}/${P}.tar.gz"

LICENSE="ISC"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-lang/execline-2.10.0.0:=
	>=dev-libs/skalibs-2.16.0.0:=
	>=sys-apps/s6-2.15.1.1:=[execline]
	>=sys-apps/s6-rc-0.8.0.0:=
"
DEPEND="${RDEPEND}
	>=sys-apps/s6-linux-init-1.2.0.2:=
"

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
		--with-lib="${EPREFIX}/usr/$(get_libdir)/s6-rc"
		--with-lib="${EPREFIX}/usr/$(get_libdir)/skalibs"
		--with-sysdeps="${EPREFIX}/usr/$(get_libdir)/skalibs"

		--enable-shared
		--disable-allstatic
		--disable-static
		--disable-static-libc
	)

	econf "${myconf[@]}"
}
