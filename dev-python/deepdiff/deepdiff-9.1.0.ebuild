# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 pypi

DESCRIPTION="A library for comparing dictionaries, iterables, strings and other objects"
HOMEPAGE="
	https://github.com/qlustered/deepdiff/
	https://pypi.org/project/deepdiff/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 ~arm64"

RDEPEND="
	>=dev-python/cachebox-5.2[${PYTHON_USEDEP}]
	>=dev-python/click-8.1.3[${PYTHON_USEDEP}]
	>=dev-python/orderly-set-5.5.0[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-6.0[${PYTHON_USEDEP}]
"

DEPEND="
	test? (
		>=dev-python/jsonpickle-4.0.0[${PYTHON_USEDEP}]
		>=dev-python/numpy-2.2.0[${PYTHON_USEDEP}]
		dev-python/pandas[${PYTHON_USEDEP}]
		dev-python/pydantic[${PYTHON_USEDEP}]
		dev-python/python-dateutil[${PYTHON_USEDEP}]
		dev-python/pytz[${PYTHON_USEDEP}]
		dev-python/tomli-w[${PYTHON_USEDEP}]
		dev-python/uuid6[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

EPYTEST_DESELECT=(
	# benchmarks
	tests/test_lfucache.py::TestDistanceCache::test_lru_cache
	tests/test_lfucache.py::TestLFUcache::test_lfu
	# requires polars
	tests/test_hash.py::TestDeepHashPrep::test_polars
	# require orjson
	tests/test_delta.py::TestBasicsOfDelta::test_delta_repr
	tests/test_delta.py::TestDeltaCompareFunc::test_list_of_alphabet_and_its_delta
	tests/test_hash.py::TestDeepHash::test_deephash_repr
	tests/test_model.py::TestDiffLevel::test_repetition_attribute_and_repr
	tests/test_serialization.py::TestDeepDiffPretty::test_dict_keys
	"tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_and_loads[8-value7-<lambda>]"
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_dict_of_namedtuples_with_large_int
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_large_int_exceeding_64bit
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_large_int_in_nested_structure
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_large_negative_int
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_namedtuple_with_large_int
	tests/test_serialization.py::TestDeepDiffPretty::test_json_dumps_namedtuple_with_large_int_in_list
	tests/test_serialization.py::TestDeepDiffPretty::test_namedtuple_seriazliation
	tests/test_serialization.py::TestDeepDiffPretty::test_reversed_list
	tests/test_serialization.py::TestPickling::test_seriaize_property
	tests/test_serialization.py::TestSerialization::test_serialization_text_force_builtin_json
	tests/test_serialization.py::TestSerialization::test_serialize_custom_objects_throws_error
	tests/test_summarize.py::TestSummarize::test_list_summary
	tests/test_summarize.py::TestSummarize::test_long_value_truncation_in_dict
	tests/test_summarize.py::TestSummarize::test_nested_structure_summary1
	tests/test_summarize.py::TestSummarize::test_nested_structure_summary2
)

src_prepare() {
	distutils-r1_src_prepare

	# unpin dependencies
	sed -i -e 's:,<[0-9.]*::' pyproject.toml || die
}
