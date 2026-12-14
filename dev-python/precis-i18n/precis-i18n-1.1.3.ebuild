# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYPI_VERIFY_REPO=https://github.com/byllyfish/precis_i18n
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="Internationalized Usernames and Passwords"
HOMEPAGE="
	https://github.com/byllyfish/precis_i18n/
	https://pypi.org/project/precis-i18n/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~ppc ~ppc64 ~riscv ~x86"

distutils_enable_tests unittest

python_test() {
	eunittest -s test
}
