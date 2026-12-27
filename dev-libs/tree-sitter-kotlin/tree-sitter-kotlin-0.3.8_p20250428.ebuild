# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

TS_BINDINGS=( python )
PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_EXT=1
DISTUTILS_OPTIONAL=1
DISTUTILS_USE_PEP517=setuptools
inherit distutils-r1 tree-sitter-grammar

CommitId=57fb4560ba8641865bc0baa6b3f413b236112c4c
DESCRIPTION="Kotlin grammar for Tree-sitter"
HOMEPAGE="https://fwcd.github.io/tree-sitter-kotlin"
SRC_URI="https://github.com/fwcd/${PN}/archive/${CommitId}.tar.gz
	-> ${P}.tar.gz"
S="${WORKDIR}"/${PN}-${CommitId}

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
