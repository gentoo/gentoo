# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

TS_BINDINGS=( python )
PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_EXT=1
DISTUTILS_OPTIONAL=1
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 tree-sitter-grammar

commitId=0038280b774b65c1b89ba7fec50624d8baed9fe1
DESCRIPTION="Attempt to make a tree-sitter grammar for dart"
HOMEPAGE="https://github.com/UserNobody14/tree-sitter-dart"
SRC_URI="https://github.com/UserNobody14/${PN}/archive/${commitId}.tar.gz
	-> ${P}.gh.tar.gz"
S="${WORKDIR}"/${PN}-${commitId}

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

src_test() {
	tree-sitter-grammar_src_test

	use python && distutils-r1_src_test
}

python_test() {
	epytest bindings/python/tests
}
