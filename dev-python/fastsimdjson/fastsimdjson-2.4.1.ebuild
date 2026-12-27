# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} python3_{14,15}t )
PYTHON_TESTED=( python3_{12..15} )
DISTUTILS_EXT=1

inherit flag-o-matic distutils-r1 pypi

DESCRIPTION="fast JSON in Python"
HOMEPAGE="
	https://pypi.org/project/fastsimdjson/
	https://github.com/simdjson/fastpysimdjson
"

SIMDJSON_DATA_HASH="351949906abde446f0314bf79606fb5d884f5be7"
SRC_URI+="
	test? (
		https://github.com/simdjson/simdjson-data/archive/${SIMDJSON_DATA_HASH}.tar.gz
			-> simdjson-data-${SIMDJSON_DATA_HASH}.tar.gz
	)
"

LICENSE="Apache-2.0 MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-libs/simdjson-5.0.2:=[nan]
	>=dev-cpp/simdutf-9.2:=
	dev-libs/zmij:=
	app-arch/libdeflate:=
	app-arch/zstd:=
"
DEPEND="
	${RDEPEND}
	test? (
		dev-python/mypy[${PYTHON_USEDEP}]
	)
	$(python_gen_cond_dep '
		test? (
			dev-python/arrow[${PYTHON_USEDEP}]
			dev-python/msgspec[${PYTHON_USEDEP}]
		)
		' "${PYTHON_TESTED[@]}"
	)
"
# there is an optional test dep on dev-python/orjson, left that out since it's marked as deprecated
# also left out an optional test dep on dev-python/polars

PATCHES=(
	"${FILESDIR}/fastsimdjson-2.2.0-unbundle.patch"
)

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

python_prepare_all() {
	# remove bundled deps other than same author deps with no other rdeps in the tree
	# if these ever get added to the tree for other packages then should unbundle them
	local -a protected=(
		simdjson_arrow
		simdjson_msgpack
	)

	local regex
	regex="^vendor/($(IFS='|'; printf '%s\n' "${protected[*]}"))[[:graph:]]*[.](h|cpp)+$"
	echo $regex

	find vendor/ -mindepth 1 -maxdepth 1 -regextype 'posix-extended' \
		-not -regex "${regex}" | xargs rm -rf || die

	# avoid patching out include
	touch vendor/simdjson.cpp || die

	# suppress usless visibility warnings
	append-cxxflags -Wno-subobject-linkage

	distutils-r1_python_prepare_all
}

python_test() {
	ln -sfn "${WORKDIR}/simdjson-data-${SIMDJSON_DATA_HASH}" "simdjson-data" || die

	distutils-r1_python_test
}
