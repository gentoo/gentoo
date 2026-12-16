# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MAJOR="$(ver_cut 1)"
MIMALLOC_PV=3.4.5
CMAKE_MAKEFILE_GENERATOR="emake"

inherit check-reqs cmake flag-o-matic optfeature

DESCRIPTION="The Lean Theorem Prover"
HOMEPAGE="https://lean-lang.org/
	https://github.com/leanprover/lean4/"

# leanchecker-paranoid needs a static mimalloc built with MI_SECURE=3.
SRC_URI="
	https://github.com/leanprover/${PN}${MAJOR}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/microsoft/mimalloc/archive/refs/tags/v${MIMALLOC_PV}.tar.gz
		-> mimalloc-${MIMALLOC_PV}.tar.gz
"
S="${WORKDIR}/${PN}${MAJOR}-${PV}"

LICENSE="Apache-2.0 MIT"
SLOT="0/${MAJOR}"
KEYWORDS="~amd64"
IUSE="debug source test"
RESTRICT="!test? ( test )"

DEPEND="
	>=dev-libs/gmp-6.3.0:=
	dev-libs/libuv:=
	>=dev-libs/mimalloc-3.4.5:=
	>=dev-libs/openssl-3:=
	~sci-mathematics/cadical-2.2.1
"
RDEPEND="
	${DEPEND}
	dev-vcs/git
	net-misc/curl[ssl]
	sys-apps/bubblewrap
"
BDEPEND="
	virtual/pkgconfig
	test? ( dev-lang/perl )
"

CHECKREQS_DISK_BUILD="12G"
CHECKREQS_DISK_USR="4G"

# Placeholder libraries used for cross-platform builds come from empty.c
# The lean linker --gc-sections drops .GCC.command.line from these libraries
# https://github.com/leanprover/lean4/blob/v4.36.0/src/stdlib.make.in#L117-L126
# https://github.com/leanprover/lean4/blob/v4.36.0/src/stdlib.make.in#L161-L164

QA_FLAGS_IGNORED=(
	usr/lib/lean/libInit_shared.so
	usr/lib/lean/libleanshared_1.so
	usr/lib/lean/libleanshared_2.so
)

STAGE_PATCHES=(
	"${FILESDIR}/${P}-system-mimalloc.patch"
	"${FILESDIR}/${P}-stage-offline.patch"
	"${FILESDIR}/${P}-stage-fix-cxxflags.patch"
)
PATCHES=(
	"${FILESDIR}/${P}-offline.patch"
	"${FILESDIR}/${P}-stage0-args.patch"
	"${STAGE_PATCHES[@]}"
	"${FILESDIR}/${P}-checkers.patch"
	"${FILESDIR}/${P}-paranoid-mimalloc.patch"
	"${FILESDIR}/${P}-cadical-2.2.1-tests.patch"
)

src_prepare() {
	filter-lto

	# The bootstrap compiler has a separate copy of the runtime.
	eapply --directory=stage0 "${STAGE_PATCHES[@]}"
	cmake_src_prepare

	if grep -E 'GIT_REPOSITORY|DOWNLOAD|FetchContent_Declare' {,src/,stage0/src/}CMakeLists.txt ; then
		die "Unexpected upstream download in CMakeLists.txt"
	fi
}

src_configure() {
	local CMAKE_BUILD_TYPE=$(usex debug Debug Release)

	local -a mycmakeargs=(
		-DCCACHE=OFF
		-DSTAGE0_CCACHE=OFF
		-DUSE_GITHASH=OFF
		# Beam checks compiler git hash
		-DGIT_SHA1=611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9
		-DUSE_MIMALLOC=ON
		-DPARANOID_MIMALLOC_DIR="${WORKDIR}/mimalloc-${MIMALLOC_PV}"
		-DSTRIP_BINARIES=OFF
		-DSTAGE0_STRIP_BINARIES=OFF
		-DINSTALL_LICENSE=OFF

		-DSTAGE0_LEAN_PLATFORM_TARGET="${CHOST}"
		-DLEAN_PLATFORM_TARGET="${CHOST}"

		-DCADICAL="${ESYSROOT}/usr/bin/cadical"
		-DCADICAL_LIB="${ESYSROOT}/usr/$(get_libdir)/libcadical.a"
		-DCADICAL_INCLUDE_DIR="${ESYSROOT}/usr/include"
		-DINSTALL_CADICAL=OFF
		-DLEANSHARED_LINKER_FLAGS="-Wl,--exclude-libs,libcadical.a"

		-DINSTALL_LEANTAR=OFF
		-DSTAGE0_INSTALL_LEANTAR=OFF

		-DUSE_LAKE=OFF
		-DUSE_LAKE_CACHE=OFF
		-DSTAGE0_CMAKE_BUILD_TYPE=Release
		-DSTAGE0_LEANC_OPTS="${CFLAGS}"
		-DSTAGE0_LEAN_EXTRA_LINKER_FLAGS="${LDFLAGS}"
		-DLEANC_OPTS="${CFLAGS}"
		-DLEAN_EXTRA_LINKER_FLAGS="${LDFLAGS}"
		-DLEAN_EXTRA_MAKE_OPTS="-s 262144"
	)
	cmake_src_configure
}

src_compile() {
	ulimit -s 30000000 || ewarn "Failed to increase stack size. Build may fail!"

	cmake_src_compile
}

src_test() {
	# Run the solver and serialization tests.
	# The full test suite requires network access.
	local BUILD_DIR="${BUILD_DIR}/stage1"
	cmake_src_test -R '^(elab/(cadical|bv_decide)|compile/compact)'

	# Let leanexport use the correct Lean path.
	local -x LEAN_SYSROOT="${BUILD_DIR}"
	"${BUILD_DIR}/bin/leanexport" Init.Prelude > "${T}/export.ndjson" || die
	"${BUILD_DIR}/bin/leanchecker-paranoid" --silent --from-export "${T}/export.ndjson" || die
}

src_install() {
	cmake_src_install

	# leanc links against the system library with -lcadical.
	rm "${ED}/usr/lib/lean/libcadical.a" || die
	if ! use source ; then
		rm -r "${ED}/usr/src/lean" || die
	fi
}

pkg_postinst() {
	optfeature "packing and unpacking Lake's .ltar caches with leantar" ">=app-arch/leangz-0.1.20"
	optfeature "Beam's CLI and MCP server for Lean" "~dev-util/lean-beam-0.2.0_p20261115"

	# Lake requires all four external checkers. Suggest only the missing ones.
	optfeature "lake check --paranoid" "~sci-mathematics/con-leche-0_p20260910"
	optfeature "lake check --paranoid" "~sci-mathematics/con-ron-0.1.0_p20260913"
	optfeature "lake check --paranoid" "~sci-mathematics/lean4lean-0_p20260909"
	optfeature "lake check --paranoid" "~sci-mathematics/nanoda-0.4.17_p20260909"
}
