# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

TS_BINDINGS=( python )
PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_EXT=1
DISTUTILS_OPTIONAL=1
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 tree-sitter-grammar

DESCRIPTION="Racket programming language grammar for Tree-sitter"
HOMEPAGE="https://github.com/6cdh/tree-sitter-racket/"
SRC_URI="https://github.com/6cdh/tree-sitter-racket/archive/v${PV/_p/-}.tar.gz
	-> ${P}.gh.tar.gz"
S="${WORKDIR}/${P/_p/-}"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

DOCS=( README.md )

PATCHES=( "${FILESDIR}"/${P}-addScanner.patch )

src_test() {
	tree-sitter-grammar_src_test

	use python && distutils-r1_src_test
}

python_test() {
	epytest bindings/python/tests
}
