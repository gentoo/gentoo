# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=poetry-core
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1

DESCRIPTION="A fast pixel-level image comparison library"
HOMEPAGE="
	https://github.com/whtsky/pixelmatch-py/
	https://pypi.org/project/pixelmatch/
"
# GitHub archives are useless because all test data is stored in LFS.
# The archive was created by git-archive(1) after 'git lfs fetch --all'.
SRC_URI="
	https://distfiles.gentoo.org/pub/proj/python/distfiles/${P}.tar.xz
"

LICENSE="ISC"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"

EPYTEST_PLUGINS=()
EPYTEST_XDIST=1
distutils_enable_tests pytest

PATCHES=(
	# Workaround obligatory benchmark in every single test.
	"${FILESDIR}/${P}-no-benchmark.patch"
)
