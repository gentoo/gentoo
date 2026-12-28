# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYPI_VERIFY_REPO=https://github.com/zopefoundation/roman
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="An Integer to Roman numerals converter"
HOMEPAGE="
	https://pypi.org/project/roman/
	https://github.com/zopefoundation/roman/
"

LICENSE="ZPL"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"

distutils_enable_tests unittest

src_prepare() {
	distutils-r1_src_prepare

	# stop it from being installed
	# https://github.com/zopefoundation/roman/issues/39
	mv src/tests.py . || die
}

python_test() {
	eunittest
}
