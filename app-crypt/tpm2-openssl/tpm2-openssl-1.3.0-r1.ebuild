# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit autotools

DESCRIPTION="OpenSSL Provider for TPM2 integration"
HOMEPAGE="https://github.com/tpm2-software/tpm2-openssl"
SRC_URI="https://github.com/tpm2-software/tpm2-openssl/releases/download/${PV}/${P}.tar.gz"

LICENSE="BSD"
SLOT="0/${PV}"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	>=app-crypt/tpm2-tss-3.2.0:=
	>=dev-libs/openssl-3:="
DEPEND="${RDEPEND}
	test? (
		app-crypt/swtpm[gnutls(+)]
		app-crypt/tpm2-abrmd
		app-crypt/tpm2-tools
	)"
BDEPEND="
	dev-build/autoconf-archive
	virtual/pkgconfig"

PATCHES=(
	"${FILESDIR}/${PN}-1.1.1-build-Fix-undefined-references-when-using-slibtool.patch"
	"${FILESDIR}/${PN}-1.3.0-tests-remove-systemd-ism.patch"
	"${FILESDIR}/${PN}-1.3.0-no-Werror.patch"
	"${FILESDIR}/${PN}-1.3.0-openssl-4.patch"
	"${FILESDIR}/${PN}-1.3.0-openssl-4.1.patch"
	"${FILESDIR}/${PN}-1.3.0-tests-limit-parallelism-with-simulator.patch"
)

src_prepare() {
	default
	eautoreconf
}

src_test() {
	"${S}/test/run-with-simulator" swtpm skip-build || die
}

src_install() {
	default
	find "${ED}" -iname '*.la' -delete || die
}
