# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYPI_VERIFY_REPO=https://github.com/jsonpath-ng/jsonpath-ng
PYTHON_COMPAT=( python3_{12..15} python3_{14,15}t )

inherit distutils-r1 pypi

DESCRIPTION="Python JSONPath Next-Generation"
HOMEPAGE="
	https://github.com/jsonpath-ng/jsonpath-ng/
	https://pypi.org/project/jsonpath-ng/
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"

RDEPEND="
	dev-python/ply[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		dev-python/pyyaml[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( hypothesis pyfakefs )
distutils_enable_tests pytest

EPYTEST_IGNORE=(
	tests/benchmarks/
	# flaky timing tests
	tests/jsonpath/descendants/test_time_scaling.py
	tests/jsonpath/test_index_filter_time_scaling.py
	tests/test_ext_string_definitions.py::test_definition_failure_time_is_linear_to_length
	# missing doc sources
	tests/test_docs_security.py
)

EPYTEST_DESELECT=(
	# random warning shit
	tests/test_v2_deprecations.py::test_bare_word_deprecation_is_attributed_to_the_caller
	# missing doc sources
	tests/test_check_v2_deprecation_ids.py::test_the_source_ids_and_url_match_the_upgrade_page
	tests/test_check_v2_deprecation_ids.py::test_the_source_ids_and_url_match_the_upgrade_page
)

src_prepare() {
	distutils-r1_src_prepare

	# unbundle ply (sigh)
	rm -r src/jsonpath_ng/_ply || die
	find -name '*.py' -exec \
		sed -i -e 's:jsonpath_ng[.]_ply[.]:ply.:' {} + || die
}
