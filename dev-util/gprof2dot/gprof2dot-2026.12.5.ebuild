# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )
PYTHON_REQ_USE='xml(+)'

inherit distutils-r1 pypi

DESCRIPTION="Converts profiling output to dot graphs"
HOMEPAGE="
	https://github.com/jrfonseca/gprof2dot/
	https://pypi.org/project/gprof2dot/
"

LICENSE="LGPL-3+"
SLOT="0"
KEYWORDS="~amd64"  # ~x86 dropped for dev-python/jsonschema
IUSE="test"

DEPEND="
	test? ( dev-python/jsonschema[${PYTHON_USEDEP}] )
"

# Disable plugin autoloading
EPYTEST_PLUGINS=()

distutils_enable_tests pytest
