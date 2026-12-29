# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/librecast.asc
inherit fcaps verify-sig

DESCRIPTION="Librecast Multicast File Sync Tool"
HOMEPAGE="https://librecast.net/lcsync.html"
SRC_URI="
	https://librecast.net/downloads/${P}.tar.xz
	verify-sig? ( https://librecast.net/downloads/${P}.tar.asc )
"

LICENSE="|| ( GPL-2 GPL-3 )"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="
	net-libs/librecast:=[lcrq,sodium]
"
RDEPEND="${DEPEND}"
BDEPEND="
	verify-sig? ( >=sec-keys/openpgp-keys-librecast-20261224 )
"

FILECAPS=(
	cap_net_raw bin/lcshare
)

PATCHES=(
	"${FILESDIR}"/${PN}-0.5.0-fix-implicit-printf.patch
)

src_unpack() {
	if use verify-sig; then
		verify-sig_uncompress_verify_unpack "${DISTDIR}"/${P}.tar.{xz,asc}
	fi
	default
}

src_test() {
	emake test # run test, not check
}
