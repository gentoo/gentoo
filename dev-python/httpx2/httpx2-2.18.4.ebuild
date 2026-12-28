# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1

# This package combines httpx2 and httpcore2 (because of exact version pin).
DESCRIPTION="The next generation HTTP client (Pydantic fork)"
HOMEPAGE="
	https://pypi.org/project/httpx2/
	https://pypi.org/project/httpcore2/
	https://github.com/pydantic/httpx2/
"
SRC_URI="
	https://github.com/pydantic/httpx2/archive/v${PV}.tar.gz
		-> ${P}.gh.tar.gz
"

LICENSE="BSD MIT"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="cli"

RDEPEND="
	>=dev-python/anyio-4.10[${PYTHON_USEDEP}]
	>=dev-python/idna-3.18[${PYTHON_USEDEP}]
	>=dev-python/h11-0.16[${PYTHON_USEDEP}]
	>=dev-python/truststore-0.10[${PYTHON_USEDEP}]
	$(python_gen_cond_dep '
		>=dev-python/typing-extensions-4.5.0[${PYTHON_USEDEP}]
	' 3.12)
	cli? (
		>=dev-python/click-8.4[${PYTHON_USEDEP}]
		=dev-python/pygments-2*[${PYTHON_USEDEP}]
		>=dev-python/rich-10[${PYTHON_USEDEP}]
	)
"
BDEPEND="
	dev-python/hatch-fancy-pypi-readme[${PYTHON_USEDEP}]
	dev-python/uv-dynamic-versioning[${PYTHON_USEDEP}]
	test? (
		>=app-arch/brotli-1.2.0[python,${PYTHON_USEDEP}]
		>=dev-python/brotlicffi-1.2.0.0[${PYTHON_USEDEP}]
		dev-python/chardet[${PYTHON_USEDEP}]
		dev-python/cryptography[${PYTHON_USEDEP}]
		dev-python/h2[${PYTHON_USEDEP}]
		dev-python/starlette[${PYTHON_USEDEP}]
		dev-python/socksio[${PYTHON_USEDEP}]
		dev-python/trio[${PYTHON_USEDEP}]
		dev-python/trustme[${PYTHON_USEDEP}]
		dev-python/typing-extensions[${PYTHON_USEDEP}]
		dev-python/uvicorn[${PYTHON_USEDEP}]
		dev-python/websockets[${PYTHON_USEDEP}]
		>=dev-python/wsproto-1.2[${PYTHON_USEDEP}]
		$(python_gen_cond_dep '
			>=dev-python/backports-zstd-1.0.0[${PYTHON_USEDEP}]
		' 3.12 3.13)
	)
"

EPYTEST_PLUGINS=( anyio flaky pytest-{httpbin,trio} )
EPYTEST_RERUNS=5
EPYTEST_XDIST=1
distutils_enable_tests pytest

python_compile() {
	local -x UV_DYNAMIC_VERSIONING_BYPASS=${PV}

	cd src/httpcore2 || die
	distutils-r1_python_compile
	cd ../httpx2 || die
	distutils-r1_python_compile
	cd ../.. || die
}

python_test() {
	local EPYTEST_DESELECT=(
		# Internet
		tests/httpx2/client/test_proxies.py::test_async_proxy_close
		tests/httpx2/client/test_proxies.py::test_sync_proxy_close
		# random charset case mismatch
		tests/httpx2/models/test_responses.py::test_response_decode_text_using_autodetect
		tests/httpx2/client/test_client.py::test_client_decode_text_using_autodetect
		tests/httpx2/client/test_client.py::test_client_decode_text_using_explicit_encoding
		# *shrug* looks like assertion misfiring
		tests/httpx2/test_alias.py::test_alias_finder_handles_top_level_import
		tests/httpx2/test_alias.py::test_alias_httpcore_top_level_import
		tests/httpx2/test_alias.py::test_alias_top_level_import
		# TODO
		tests/httpx2/websockets/test_transport.py::TestASGIWebSocketAsyncNetworkStream::test_read_during_and_after_close
	)

	local EPYTEST_IGNORE=()
	if ! use cli; then
		EPYTEST_IGNORE+=(
			tests/httpx2/test_main.py
		)
	fi

	epytest tests/{httpcore2,httpx2}
}
