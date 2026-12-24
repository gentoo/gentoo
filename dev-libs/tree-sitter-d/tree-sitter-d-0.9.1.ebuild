# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

TS_BINDINGS=( python )
PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_EXT=1
DISTUTILS_OPTIONAL=1
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 tree-sitter-grammar

DESCRIPTION="D Grammar for Tree Sitter"
HOMEPAGE="https://github.com/gdamore/tree-sitter-d"
SRC_URI="https://github.com/gdamore/${PN}/archive/refs/tags/v${PV}.tar.gz
	-> ${P}.gh.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

PATCHES=( "${FILESDIR}"/${P}-addScanner.patch )

src_prepare() {
	cp "${FILESDIR}"/tree-sitter.json tree-sitter.json || die
	rm tree-sitter-d.pc || die
	tree-sitter-grammar_src_prepare
}

src_test() {
	tree-sitter-grammar_src_test

	use python && distutils-r1_src_test
}

python_test() {
	epytest bindings/python/tests
}
