# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYPI_VERIFY_REPO=https://github.com/tox-dev/python-discovery
PYTHON_COMPAT=( pypy3_12 python3_{12..15} python3_{14..15}t )

inherit distutils-r1 pypi

DESCRIPTION="Python interpreter discovery"
HOMEPAGE="
	https://github.com/tox-dev/python-discovery/
	https://pypi.org/project/python-discovery/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"

RDEPEND="
	>=dev-python/filelock-3.16.1[${PYTHON_USEDEP}]
"
BDEPEND="
	>=dev-python/hatch-fancy-pypi-readme-25.1[${PYTHON_USEDEP}]
	dev-python/hatch-vcs[${PYTHON_USEDEP}]
	test? (
		>=dev-python/packaging-23.2[${PYTHON_USEDEP}]
		>=dev-python/setuptools-75.1[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-mock )
distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# disable sbom nonsense
	sed -i -e '/build\.hooks\.custom\.path/d' pyproject.toml || die
}

python_test() {
	local EPYTEST_IGNORE=(
		# TODO: package vermin?
		tests/test_py_info_collect.py
	)
	local EPYTEST_DESELECT=()

	case ${EPYTHON} in
		pypy3_12)
			EPYTEST_DESELECT+=(
				tests/python_discovery/test_cached_py_info.py::test_run_subprocess_names_files_as_host_does
			)
			;;
		python3.*t)
			EPYTEST_DESELECT+=(
				# TODO
				tests/test_py_info_extra.py::test_satisfies_path_not_abs_basename_match
				tests/test_iter_interpreters.py::test_iter_interpreters_dedups_symlinks
				tests/test_iter_interpreters.py::test_iter_interpreters_no_key_includes_running_interpreter
			)
			;;
	esac

	local -x TMPDIR=/tmp
	epytest
}
