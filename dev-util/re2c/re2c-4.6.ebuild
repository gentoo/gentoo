# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit cmake flag-o-matic python-any-r1

DESCRIPTION="Tool for generating C-based recognizers from regular expressions"
HOMEPAGE="https://re2c.org/"
SRC_URI="https://github.com/skvadrik/re2c/releases/download/${PV}/${P}.tar.xz"

LICENSE="public-domain"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86 ~arm64-macos ~x64-macos ~x64-solaris"
IUSE="test"
RESTRICT="!test? ( test )"

# python is used only as a test driver
BDEPEND="test? ( ${PYTHON_DEPS} )"

pkg_setup() {
	use test && python-any-r1_pkg_setup
}

src_configure() {
	# -Werror=odr
	# https://github.com/skvadrik/re2c/issues/598
	filter-lto

	local mycmakeargs=(
		-DRE2C_BUILD_TESTS=$(usex test)
	)
	cmake_src_configure
}

src_test(){
	cmake_build check
}

src_install() {
	cmake_src_install

	doman "${BUILD_DIR}"/doc/*.1

	dodoc -r examples
	docompress -x /usr/share/doc/${PF}/examples
}
