# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit multiprocessing toolchain-funcs

COMMIT="b46cb0e6138d975e657857526839a3c7d8a1df20"

DESCRIPTION="An external lean checker with a proof of consistency"
HOMEPAGE="https://github.com/leanprover/con-leche"
SRC_URI="https://github.com/leanprover/con-leche/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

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

PATCHES=( "${FILESDIR}/${PN}-0_p20260910-lean-4.36.patch" )

src_compile() {
	# Lake only uses LEAN_CC and ignores other compiler environment variables.
	tc-export CC AR
	cat > "${T}/lean-cc" <<-'EOF' || die
		#!/bin/sh
		exec ${CC} "$@" ${CFLAGS} ${LDFLAGS}
	EOF
	chmod +x "${T}/lean-cc" || die
	export LEAN_CC="${T}/lean-cc" LEAN_AR="${AR}" LEAN_NUM_THREADS=$(makeopts_jobs)
	lake --no-cache build con-leche || die
}

src_test() {
	leanexport Init.Prelude > "${T}/export.ndjson" || die
	.lake/build/bin/con-leche "${T}/export.ndjson" || die
}

src_install() {
	dobin .lake/build/bin/con-leche
	einstalldocs
}
