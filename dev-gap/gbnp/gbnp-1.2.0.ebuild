# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit gap-pkg

DESCRIPTION="Compute Gröbner bases of noncommutative polynomials"
HOMEPAGE="https://gap-packages.github.io/gbnp/"
SRC_URI="https://github.com/gap-packages/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="~amd64 ~riscv"
IUSE="examples"

gap-pkg_enable_tests

src_install() {
	gap-pkg_src_install
	use examples && dodoc -r doc/examples
}
