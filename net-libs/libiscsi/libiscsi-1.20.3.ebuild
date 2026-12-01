# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit autotools

if [[ ${PV} == *9999 ]]; then
	EGIT_REPO_URI="https://github.com/sahlberg/${PN}.git"
	inherit git-r3
else
	if [[ ${PV} == *_p* ]]; then
		# The S path is too long for the test suite otherwise.
		inherit vcs-snapshot

		MY_COMMIT=""
		SRC_URI="https://github.com/sahlberg/libiscsi/archive/${MY_COMMIT}.tar.gz -> ${P}.tar.gz"
	else
		SRC_URI="https://github.com/sahlberg/${PN}/archive/${PV}.tar.gz -> ${P}.tar.gz"
	fi

	KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~ppc ~ppc64 ~riscv ~sparc ~x86"
fi

DESCRIPTION="iscsi client library and utilities"
HOMEPAGE="https://github.com/sahlberg/libiscsi"

LICENSE="GPL-2 LGPL-2"
SLOT="0"
IUSE="rdma test"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-libs/libgcrypt:=
	rdma? ( sys-cluster/rdma-core )
"
DEPEND="
	${RDEPEND}
	test? ( dev-util/cunit )
"
BDEPEND="test? ( >=sys-block/tgt-1.0.58 )"

PATCHES=(
	"${FILESDIR}/${PN}-1.20.3-Fix-remotely-triggerable-memory-safety-bugs.patch"
	"${FILESDIR}/${PN}-1.20.3-fix-rdma-automagic.patch"
	"${FILESDIR}/${PN}-1.20.3-fix-fix-rdma-automagic.patch"
)

src_prepare() {
	default

	# bug #906063
	rm tests/test_0600_ipv6.sh || die

	eautoreconf
}

src_configure() {
	local myeconfargs=(
		--enable-manpages
		--disable-werror
		$(use_with rdma)
		$(use_enable test tests)
	)
	econf "${myeconfargs[@]}"
}

src_test() {
	emake -C tests test
}

src_install() {
	default
	find "${ED}" -name '*.la' -delete || die
}
