# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/librecast.asc
inherit flag-o-matic verify-sig

DESCRIPTION="RaptorQ, RLNC, and BATS network coding library for Librecast"
HOMEPAGE="https://librecast.net/lcrq.html"
SRC_URI="
	https://librecast.net/downloads/${P}.tar.xz
	verify-sig? ( https://librecast.net/downloads/${P}.tar.asc )
"

LICENSE="|| ( GPL-2 GPL-3 )"
SLOT="0/1"
KEYWORDS="~amd64"
IUSE="custom-cflags"

BDEPEND="verify-sig? ( >=sec-keys/openpgp-keys-librecast-20261224 )"

src_unpack() {
	if use verify-sig; then
		verify-sig_uncompress_verify_unpack "${DISTDIR}"/${P}.tar.{xz,asc}
	fi
	default
}

src_prepare() {
	# respect multilib libdir
	sed -i -e "s/LIBDIR :=/LIBDIR ?=/" src/Makefile.in || die
	default
}

src_configure() {
	# append CFLAGS recommended by upstream (important for performance)
	if ! use custom-cflags; then
		append-cflags $(test-flags-CC -O3 -flto -funroll-loops -ffast-math)
		append-cppflags -DNDEBUG
		ewarn "dev-libs/lcrq was built with additional CFLAGS recommended by upstream"
		ewarn "for improved performance. If you do NOT wish to build with the recommended"
		ewarn "CFLAGS install with USE custom-cflags."
	fi
	default
}

src_compile() {
	default
	emake -C examples
}

src_install() {
	emake DESTDIR="${D}" LIBDIR="${ED}/usr/$(get_libdir)" install
	emake -C examples DESTDIR="${D}" install
	dodoc *.md examples/*.c
}
