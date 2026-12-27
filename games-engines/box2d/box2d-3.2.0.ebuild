# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="C++ engine for simulating rigid bodies in 2D games"
HOMEPAGE="https://box2d.org/"
SRC_URI="https://github.com/erincatto/Box2D/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="ZLIB"
SLOT="0"
#KEYWORDS="~amd64 ~arm ~arm64 ~loong ~ppc64 ~riscv ~x86"
IUSE="test"
RESTRICT="test"  # tests require static instead of shared libraries

src_configure() {
	local mycmakeargs=(
		-DBOX2D_BENCHMARKS=OFF
		-DBOX2D_DOCS=OFF
		-DBOX2D_SAMPLES=OFF
		-DBUILD_SHARED_LIBS=$(usex !test)
		-DBOX2D_UNIT_TESTS=$(usex test)
	)
	cmake_src_configure
}

src_test() {
	"${BUILD_DIR}"/bin/test || die
}
