# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit multiprocessing toolchain-funcs

MY_TAG="lean4-bundle-4.35"
BATTERIES_COMMIT="f8e1f4b2e1478e39113d32d0af75234aa86423fb"
EXPORT_COMMIT="411dce7db58a3afc60ecab2d211acd1042b593dc"

DESCRIPTION="Lean 4 kernel implementation written in Lean"
HOMEPAGE="https://github.com/Kha/lean4lean"
SRC_URI="
	https://github.com/Kha/lean4lean/archive/refs/tags/${MY_TAG}.tar.gz -> ${P}.tar.gz
	https://github.com/leanprover-community/batteries/archive/${BATTERIES_COMMIT}.tar.gz
		-> batteries-${BATTERIES_COMMIT}.tar.gz
	https://github.com/leanprover/lean4export/archive/${EXPORT_COMMIT}.tar.gz
		-> lean4export-${EXPORT_COMMIT}.tar.gz
"
S="${WORKDIR}/${PN}-${MY_TAG}"

LICENSE="Apache-2.0 MIT"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-libs/gmp-6.3.0:=
	dev-libs/libuv:=
	>=dev-libs/mimalloc-3.4.5:=
"
BDEPEND="~sci-mathematics/lean-4.36.0"
DEPEND="
	${RDEPEND}
	${BDEPEND}
	~sci-mathematics/cadical-2.2.1
"

PATCHES=(
	"${FILESDIR}/${PN}-0_p20260909-offline.patch"
	"${FILESDIR}/${PN}-0_p20260909-lean-4.36.patch"
)

src_prepare() {
	default
	# Ignore upstream's git manifest.
	rm lake-manifest.json || die
	ln -s "batteries-${BATTERIES_COMMIT}" "${WORKDIR}/batteries" || die
	ln -s "lean4export-${EXPORT_COMMIT}" "${WORKDIR}/lean4export" || die
}

src_compile() {
	# Lake only uses LEAN_CC and ignores other compiler environment variables.
	tc-export CC AR
	cat > "${T}/lean-cc" <<-'EOF' || die
		#!/bin/sh
		exec ${CC} "$@" ${CFLAGS} ${LDFLAGS}
	EOF
	chmod +x "${T}/lean-cc" || die
	export LEAN_CC="${T}/lean-cc" LEAN_AR="${AR}" LEAN_NUM_THREADS=$(makeopts_jobs)
	lake --keep-toolchain --no-cache build lean4lean || die
}

src_test() {
	leanexport Init.Prelude > "${T}/export.ndjson" || die
	.lake/build/bin/lean4lean --import "${T}/export.ndjson" || die
}

src_install() {
	dobin .lake/build/bin/lean4lean
	einstalldocs
}
