# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion sysroot

get_orig_coursier_pv() {
	local orig_pv=$(ver_rs 3 -)
	orig_pv=${orig_pv/rc/RC}
	orig_pv=${orig_pv/pre/M}
	echo "${orig_pv}"
}

DESCRIPTION="Java/Scala artifact fetching, bundling and deploying"
HOMEPAGE="https://get-coursier.io/"
BASE_URI="https://github.com/coursier/coursier/releases/download/v$(get_orig_coursier_pv)"
SRC_URI="
	amd64? ( ${BASE_URI}/cs-x86_64-pc-linux.gz -> ${P}-amd64.gz )
	arm64? ( ${BASE_URI}/cs-aarch64-pc-linux.gz -> ${P}-arm64.gz )
"

S="${WORKDIR}"
LICENSE="Apache-2.0"
SLOT="0"

KEYWORDS="~amd64 ~arm64"

# The native image links against zlib, and is run in src_compile to
# generate the shell completions, hence zlib is also needed in DEPEND.
DEPEND="virtual/zlib:="
RDEPEND="
	${DEPEND}
	>=virtual/jre-8
"

QA_PREBUILT="usr/bin/coursier"

src_prepare() {
	default

	mv "${P}-${ARCH}" coursier || die
	chmod +x coursier || die
}

src_compile() {
	local shell
	for shell in bash fish zsh; do
		sysroot_try_run_prefixed ./coursier completions ${shell} \
			> coursier.${shell} || die
	done

	# The program name in the completion scripts is taken from argv[0].
	sed -i 's|\./coursier|coursier|g' coursier.{bash,fish,zsh} || die
}

src_install() {
	dobin coursier

	[[ -s coursier.bash ]] && newbashcomp coursier.bash coursier
	[[ -s coursier.fish ]] && newfishcomp coursier.fish coursier.fish
	[[ -s coursier.zsh ]] && newzshcomp coursier.zsh _coursier
}
