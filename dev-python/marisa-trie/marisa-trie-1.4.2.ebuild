# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="Static memory-efficient Trie-like structures for Python"
HOMEPAGE="
	https://pypi.org/project/marisa-trie/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="dev-libs/marisa:="
RDEPEND="${DEPEND}"
BDEPEND="
	dev-python/cython[${PYTHON_USEDEP}]
	virtual/pkgconfig
	test? (
		dev-python/readme-renderer[${PYTHON_USEDEP}]
		dev-python/hypothesis[${PYTHON_USEDEP}]
	)
"

PATCHES=( "${FILESDIR}"/${P}-nomarisa.patch )

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

EPYTEST_DESELECT=(
	tests/test_binary_trie.py::test_invalid_file
	tests/test_trie.py::test_invalid_file
)

src_prepare() {
	rm -r marisa-trie || die
	distutils-r1_src_prepare
}
