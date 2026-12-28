# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop go-module shell-completion xdg-utils

DESCRIPTION="Use any Linux distribution inside your terminal (powered by docker/podman)"
HOMEPAGE="https://distrobox.it/
	https://github.com/89luca89/distrobox/"

SRC_URI="
	https://github.com/89luca89/${PN}/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.gh.tar.gz
	https://dev.gentoo.org/~xgqt/distfiles/deps/${PN}-2.0.0-deps.tar.xz
"

LICENSE="GPL-3"  # GPL-3.0-only !
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~riscv ~x86"
IUSE="gui"
RESTRICT="test"  # of course it tries to spawn docker or podman, who would have guessed

RDEPEND="
	|| (
		app-containers/docker
		app-containers/podman
	)
"
BDEPEND="
	>=dev-lang/go-1.26.0
"

src_compile() {
	mkdir -p bin || die

	local -a go_buildargs=(
		-o bin
		"./cmd/${PN}"
	)
	ego build "${go_buildargs[@]}"
}

src_install() {
	dobin "bin/${PN}"
	doman ./man/man1/*.1
	dobashcomp ./completions/bash/${PN}
	dozshcomp ./completions/zsh/_${PN}

	if use gui ; then
	   local icon_size=""
	   for icon_size in 16 22 24 32 36 48 64 72 96 256 128 ; do
		   doicon -s ${icon_size} ./icons/hicolor/${icon_size}x${icon_size}/*
	   done
	fi
}

pkg_postinst() {
	if use gui ; then
		xdg_icon_cache_update
	fi
}

pkg_postrm() {
	if use gui ; then
		xdg_icon_cache_update
	fi
}
