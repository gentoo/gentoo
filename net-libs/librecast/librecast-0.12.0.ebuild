# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/librecast.asc
inherit autotools verify-sig

DESCRIPTION="IPv6 multicast networking library"
HOMEPAGE="https://librecast.net/librecast.html"
SRC_URI="
	https://librecast.net/downloads/${P}.tar.xz
	verify-sig? ( https://librecast.net/downloads/${P}.tar.asc )
"

LICENSE="|| ( GPL-2 GPL-3 )"
SLOT="0/7"
KEYWORDS="~amd64"
IUSE="+lcrq +sodium"

RDEPEND="
	dev-libs/blake3:=
	lcrq? ( dev-libs/lcrq:= )
	sodium? ( dev-libs/libsodium:= )
"
DEPEND="
	${RDEPEND}
	virtual/os-headers
"
BDEPEND="
	verify-sig? ( >=sec-keys/openpgp-keys-librecast-20261224 )
"

src_unpack() {
	if use verify-sig; then
		verify-sig_uncompress_verify_unpack "${DISTDIR}"/${P}.tar.{xz,asc}
	fi
	default
}

src_prepare() {
	# respect multilib libdir, fix bashism
	# (fixes have been applied upstream, so can be dropped with next version)
	sed -i -e "s/LIBDIR :=/LIBDIR ?=/" src/Makefile.in || die
	sed -i -e "s/==/=/" configure.ac || die
	eautoreconf
	default
}

src_configure() {
	local myeconfargs=(
		--with-blake3
		$(use_with lcrq)
		$(use_with sodium)
	)
	econf "${myeconfargs[@]}"
}

src_install() {
	emake DESTDIR="${D}" LIBDIR="${ED}/usr/$(get_libdir)" install
	dodoc README.md
}
