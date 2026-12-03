# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit python-any-r1 toolchain-funcs

DESCRIPTION="Compare two patches or Git commits side by side"
HOMEPAGE="https://github.com/ctrliq/diffofdiffs"
SRC_URI="https://github.com/ctrliq/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND=">=dev-libs/libgit2-1.9.1:="
DEPEND="${RDEPEND}"
BDEPEND="
	${PYTHON_DEPS}
	test? ( dev-vcs/git )
"

src_prepare() {
	default
	sed -i -e 's/-O2 -g -Wall -Wextra -Werror/-Wall -Wextra/' Makefile || die
}

src_configure() {
	tc-export CC
	export V=1
}

src_test() {
	emake -o checkstyle check
}

src_install() {
	dobin diffofdiffs
}
