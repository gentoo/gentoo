# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYPI_VERIFY_REPO=https://github.com/jupyterlab/jupyter-builder
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi xdg

DESCRIPTION="JupyterLab build tools"
HOMEPAGE="
	https://jupyter.org/
	https://github.com/jupyterlab/jupyter-builder/
	https://pypi.org/project/jupyter-builder/
"

LICENSE="Apache-2.0 BSD MIT ISC"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc64 ~riscv ~x86"

RDEPEND="
	!<dev-python/jupyterlab-4.6.0
	dev-python/jupyter-core[${PYTHON_USEDEP}]
	dev-python/traitlets[${PYTHON_USEDEP}]
"

BDEPEND="
	test? (
		dev-python/jinja2-time[${PYTHON_USEDEP}]
		dev-python/jsonschema[${PYTHON_USEDEP}]
		net-libs/nodejs
	)
"

EPYTEST_IGNORE=(
	# TODO: package copier
	tests/test_tpl.py
)

EPYTEST_PLUGINS=()
distutils_enable_tests pytest
