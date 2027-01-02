# Copyright 2026-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
# useless python_sbom crap wrapping meson-python
DISTUTILS_UPSTREAM_PEP517=standalone
DISTUTILS_USE_PEP517=meson-python
PYPI_VERIFY_REPO=https://github.com/tox-dev/turbohtml
# TODO: upstream claims to support freethreading
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

DESCRIPTION="A fast, fully typed HTML toolkit for Python, powered by a C-accelerated core"
HOMEPAGE="
	https://github.com/tox-dev/turbohtml/
	https://pypi.org/project/turbohtml/
"

LICENSE="MIT"
# upstream slopped out C code based on chardetng (MIT), libphonenumber
# (Apache-2.0), whatlang-rs (MIT) and whatwg tables (BSD-3)
LICENSE+=" Apache-2.0 BSD"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~ppc64 ~x86"

BDEPEND="
	test? (
		dev-python/beautifulsoup4[${PYTHON_USEDEP}]
		dev-python/chardet[${PYTHON_USEDEP}]
		dev-python/charset-normalizer[${PYTHON_USEDEP}]
		dev-python/cssselect[${PYTHON_USEDEP}]
		dev-python/docutils[${PYTHON_USEDEP}]
		dev-python/elementpath[${PYTHON_USEDEP}]
		dev-python/html5lib[${PYTHON_USEDEP}]
		dev-python/httpx2[${PYTHON_USEDEP}]
		dev-python/jinja2[${PYTHON_USEDEP}]
		dev-python/markdown-it-py[${PYTHON_USEDEP}]
		dev-python/soupsieve[${PYTHON_USEDEP}]
		dev-python/tenacity[${PYTHON_USEDEP}]
		dev-python/tinycss2[${PYTHON_USEDEP}]
	)
"

EPYTEST_PLUGINS=( pytest-mock )
EPYTEST_XDIST=1
distutils_enable_tests pytest

python_test() {
	local EPYTEST_IGNORE=(
		# benchmarks
		tests/benchmarks/
		tests/test_bench_*.py
		# require random submodules
		tests/conformance/
		tests/_html/url/test_idna.py
		tests/_html/tokenizer/test_tokenizer.py
		tests/encoding/test_encoding.py
		tests/serialize/test_unescape.py
		# fuzzing tests are slow, and some of them are plain broken
		tests/test_fuzz_*.py
	)
	local EPYTEST_DESELECT=(
		# xpass/strict, upstream tests against slop-chardet, our old
		# version is apparently better
		"tests/test_detect.py::test_encoding_result_bs4_preserves_decoded_text[bs4-legacy]"
		"tests/test_detect.py::test_encoding_result_chardet_detect_preserves_decoded_text[chardet-detect-legacy]"
		"tests/test_detect.py::test_encoding_result_chardet_stream_preserves_decoded_text[chardet-stream-legacy]"
	)

	epytest
}
