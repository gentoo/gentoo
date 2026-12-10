# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES=""

declare -A GIT_CRATES=(
	[hf-hub]='https://github.com/huggingface/hf-hub;fda205e21db9be05bc0de80c73f82eca75d620a2;hf-hub-%commit%/hf-hub'
)

DISTUTILS_USE_PEP517=maturin
PYTHON_COMPAT=( python3_{13..14} )
DISTUTILS_SINGLE_IMPL=1
DISTUTILS_EXT=1
inherit cargo distutils-r1

DESCRIPTION="Build compute kernels and load them from the Hub"
HOMEPAGE="https://huggingface.co/docs/kernels/"
SRC_URI="https://github.com/huggingface/${PN}/archive/refs/tags/v${PV}.tar.gz
	-> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

if [[ ${PKGBUMPING} != ${PVR} ]]; then
	kup=https://distfiles.gentoo.org/pub/dev/tupone@gentoo.org/${CATEGORY}/${PN}
	SRC_URI+="
		${kup}/${PN}-python-${PV}-crates.tar.xz
	"
fi

S="${WORKDIR}/${P}/kernels"

LICENSE="Apache-2.0"
# Dependent crate licenses
LICENSE+="
	Apache-2.0-with-LLVM-exceptions BSD-2 BSD CC0-1.0
	CDLA-Permissive-2.0 ISC LGPL-3 MIT MPL-2.0 PSF-2 Unicode-3.0
	Unicode-DFS-2016 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="
	>=sci-ml/huggingface_hub-1.32.0[${PYTHON_SINGLE_USEDEP}]
	$(python_gen_cond_dep '
		dev-python/packaging[${PYTHON_USEDEP}]
		dev-python/pyyaml[${PYTHON_USEDEP}]
		dev-python/tomlkit[${PYTHON_USEDEP}]
	')
"
BDEPEND="test? (
	$(python_gen_cond_dep '
		<dev-python/sigstore-5[${PYTHON_USEDEP}]
	')
)"

EPYTEST_IGNORE=(
	tests/test_doctest.py
	tests/test_tvm_ffi.py
)
EPYTEST_DESELECT=(
	tests/test_basic.py::test_trust_remote_code_flag_allows_untrusted
	tests/test_basic.py::test_trust_remote_code_allowlist_allows_untrusted
	tests/test_layer.py::test_missing_kernel_build_falls_back
)

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

src_unpack() {
	cargo_src_unpack
}
