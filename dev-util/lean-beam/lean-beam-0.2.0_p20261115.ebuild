# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit multiprocessing toolchain-funcs

COMMIT="10c7238efd7915bba2a7cca951c32b8485b8fa2e"

DESCRIPTION="Lean language server"
HOMEPAGE="https://github.com/leanprover/lean-beam"
SRC_URI="https://github.com/leanprover/lean-beam/archive/${COMMIT}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-${COMMIT}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-libs/mimalloc-3.4.5:=
	~sci-mathematics/lean-4.36.0
"
DEPEND="${RDEPEND}"
BDEPEND="
	>=dev-build/cmake-3.21
	~sci-mathematics/lean-4.36.0
"

PATCHES=(
	"${FILESDIR}/${PN}-0.2.0_p20261115-revision.patch"
	"${FILESDIR}/${PN}-0.2.0_p20261115-plugin-runpath.patch"
	"${FILESDIR}/${PN}-0.2.0_p20261115-io-abi.patch"
)

src_compile() {
	local prefix
	prefix=$(lean --print-prefix) || die
	# Lake only uses LEAN_CC and ignores other compiler environment variables.
	tc-export CC AR
	cat > "${T}/lean-cc" <<-'EOF' || die
		#!/bin/sh
		exec ${CC} "$@" ${CFLAGS} ${LDFLAGS}
	EOF
	chmod +x "${T}/lean-cc" || die
	export LEAN_CC="${T}/lean-cc" LEAN_AR="${AR}" LEAN_NUM_THREADS=$(makeopts_jobs)
	cmake -DLEAN_PREFIX="${prefix}" -DSOURCE_COMMIT="${COMMIT}" \
		-P scripts/build-toolchain.cmake || die
}

src_test() {
	.lake/toolchain-build/bin/beam-cli toolchain-build-info || die

	local lib=.lake/toolchain-build/lib plugin=libbeam_Beam_LSP.so
	mkdir -p "${lib}/lean-beam" || die
	cp "${lib}/${plugin}" "${lib}/lean-beam/" || die
	echo '#check Nat' > "${T}/BeamTest.lean" || die
	lean --plugin="${lib}/lean-beam/${plugin}" "${T}/BeamTest.lean" || die
}

src_install() {
	local prefix
	prefix=$(lean --print-prefix) || die
	cmake -DLEAN_PREFIX="${prefix}" -DPREFIX="${ED}/usr" \
		-P scripts/install-toolchain.cmake || die

	dostrip -x /usr/bin/{lean-beam,lean-beam-mcp,beam-daemon} /usr/lib/lean-beam
	einstalldocs
}
