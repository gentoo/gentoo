# Copyright 2021-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1

MY_P=${P/_/.}
DESCRIPTION="Ahead of Time compiler for numeric kernels"
HOMEPAGE="
	https://pypi.org/project/pythran/
	https://github.com/serge-sans-paille/pythran/
"
SRC_URI="
	https://github.com/serge-sans-paille/pythran/archive/${PV/_/.}.tar.gz
		-> ${MY_P}.gh.tar.gz
"
S=${WORKDIR}/${MY_P}

LICENSE="BSD"
SLOT="0"
if [[ ${PV} != *_rc* ]]; then
	KEYWORDS="amd64 arm arm64 ~loong ppc64 ~riscv ~s390 ~sparc ~x86"
fi

RDEPEND="
	dev-libs/boost
	dev-cpp/xsimd
	>=dev-python/beniget-0.5[${PYTHON_USEDEP}]
	>=dev-python/gast-0.7[${PYTHON_USEDEP}]
	dev-python/numpy:=[${PYTHON_USEDEP}]
	>=dev-python/ply-3.4[${PYTHON_USEDEP}]
	>=dev-python/setuptools-73.0.1[${PYTHON_USEDEP}]
"
DEPEND="
	test? (
		dev-libs/boost
		dev-cpp/xsimd
	)
"
BDEPEND="
	test? (
		dev-python/pip[${PYTHON_USEDEP}]
		dev-python/packaging[${PYTHON_USEDEP}]
		dev-python/scipy[${PYTHON_USEDEP}]
		dev-python/wheel[${PYTHON_USEDEP}]
		virtual/cblas
		!!dev-python/setuptools-declarative-requirements
	)
"

EPYTEST_PLUGINS=()
EPYTEST_XDIST=1
distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# vendored C++ headers -- use system copies
	rm -r pythran/{boost,xsimd} || die

	# https://bugs.gentoo.org/916461
	sed -i \
		-e 's|blas=blas|blas=cblas|' \
		-e 's|libs=|libs=cblas|' \
		pythran/pythran-*.cfg || die

	# unpin dependencies
	sed -i -e 's:~=:>=:' requirements.txt || die
}

python_test() {
	local EPYTEST_DESELECT=(
		# multiple extra deps (meson, openblas)
		# also broken on pypy3*
		pythran/tests/test_distutils.py::TestMeson::test_meson_build
		# numpy.distutils is dead and broken
		pythran/tests/test_distutils.py::TestDistutils
		# numpy changes
		pythran/tests/test_numpy_func0.py::TestNumpyFunc0::test_cross1
		pythran/tests/test_numpy_func0.py::TestNumpyFunc0::test_cross4
	)
	local EPYTEST_IGNORE=(
		pythran/benchmarks
	)

	if ! has_version "dev-python/ipython[${PYTHON_USEDEP}]"; then
		EPYTEST_IGNORE+=(
			pythran/tests/test_ipython.py
		)
	fi

	case ${ARCH} in
		arm|x86)
			EPYTEST_DESELECT+=(
				pythran/tests/test_numpy_fft.py::TestNumpyFFT::test_fft_3d
				pythran/tests/test_numpy_fft.py::TestNumpyFFT::test_fft_3d_axis
				pythran/tests/test_numpy_fft.py::TestNumpyFFTN
			)
			;;
	esac

	case ${EPYTHON} in
		python3.15*)
			EPYTEST_DESELECT+=(
				pythran/tests/test_array.py::TestArray::test_typecodes
			)
			;;
	esac

	# can easily fill up ccache with no real benefit
	local -x CCACHE_DISABLE=1
	local -x COLUMNS=80
	epytest
}
