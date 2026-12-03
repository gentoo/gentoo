# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake toolchain-funcs

DESCRIPTION="Date and time library based on the C++11/14/17 <chrono> header"
HOMEPAGE="https://github.com/HowardHinnant/date"
SRC_URI="
	https://github.com/HowardHinnant/date/archive/refs/tags/v${PV}.tar.gz -> ${P}.gh.tar.gz
	test? ( https://data.iana.org/time-zones/releases/tzdata2016f.tar.gz )
"

LICENSE="MIT"
SLOT="0/${PV}"
KEYWORDS="~amd64 ~arm64"
IUSE="only-c-locale test"
# Still needs network: bug #947759, bug #987697
RESTRICT="!test? ( test ) test"

PATCHES=(
	"${FILESDIR}"/${PN}-3.0.6_remove-failing-tests.patch
)

src_unpack() {
	unpack ${P}.gh.tar.gz

	# workaround for #947759
	local tzdir="${HOME}"/Downloads/tzdata
	if use test; then
		mkdir -p "${tzdir}" || die
		cd "${tzdir}" || die
		unpack tzdata2016f.tar.gz
	fi
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_TZ_LIB=ON
		# -DUSE_SYSTEM_TZ_DB=ON
		-DENABLE_DATE_TESTING=$(usex test)
		-DCOMPILE_WITH_C_LOCALE=$(usex only-c-locale)
	)
	cmake_src_configure
}

src_test() {
	cd test/ || die
	CC="$(tc-getCC)" CXX="$(tc-getCXX)" ./testit || die
}
