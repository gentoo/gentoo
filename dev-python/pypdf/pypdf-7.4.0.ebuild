# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=flit-core
PYPI_VERIFY_REPO=https://github.com/py-pdf/pypdf
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 pypi

SAMPLE_COMMIT=80d67b91f3e28909756ca7807bbe8f43b599d12f
DESCRIPTION="Python library to work with PDF files"
HOMEPAGE="
	https://pypi.org/project/pypdf/
	https://github.com/py-pdf/pypdf/
"
SRC_URI+="
	test? (
		https://github.com/py-pdf/sample-files/archive/${SAMPLE_COMMIT}.tar.gz
			-> ${PN}-sample-files-${SAMPLE_COMMIT}.gh.tar.gz
	)
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~ppc ~ppc64 ~riscv ~x86"

BDEPEND="
	test? (
		>=dev-python/cryptography-43[${PYTHON_USEDEP}]
		dev-python/fonttools[${PYTHON_USEDEP}]
		>=dev-python/pillow-8.0.0[jpeg,jpeg2k,tiff,zlib,${PYTHON_USEDEP}]
		dev-python/pyyaml[${PYTHON_USEDEP}]
		media-libs/jbig2dec[png]
	)
"

EPYTEST_PLUGINS=( pytest-timeout )
EPYTEST_XDIST=1
distutils_enable_tests pytest

EPYTEST_DESELECT=(
	# probably requires extra deps
	tests/test_appearance_stream.py::test_appearance_stream_rtl
	# speed test, uses tons of memory
	tests/test_filters.py::test_flatedecode__decode_png_prediction__speed
	tests/text_extraction/test_layout_mode.py::test_add_tm__matrix_multiplications
	# apparently we get half the limit somehow?
	tests/generic/test_data_structures.py::test_dictionary_object__read_from_stream__missing_length__limit
	tests/generic/test_data_structures.py::test_dictionary_object__read_from_stream__read_unsized__limit
	tests/test_configuration.py::test_apply_configuration
	tests/test_configuration.py::test_apply_configuration__nested
	tests/test_configuration.py::test_get_configuration
	tests/test_configuration.py::test_overwrite_configuration
	# TODO
	tests/generic/test_appearance_stream.py::test_scale_text
)

src_unpack() {
	default
	if use test; then
		mv "sample-files-${SAMPLE_COMMIT}" "${S}"/sample-files || die
	fi
}

python_test() {
	epytest -o addopts= -m "not enable_socket"
}
