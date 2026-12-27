# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

COMMIT="9a8cb2d334708d72c698b8e223cad92acd7e0695"
PYTHON_COMPAT=( python3_{13..15} )
RUST_MIN_VER="1.77.0"

inherit cargo meson python-any-r1

DESCRIPTION="Transparent network proxy for Wayland compositors"
HOMEPAGE="https://gitlab.freedesktop.org/mstoeckl/waypipe"

SRC_URI="
	https://gitlab.freedesktop.org/mstoeckl/waypipe/-/archive/v${PV}/${P}-${COMMIT}.tar.bz2
	https://github.com/gentoo-crate-dist/${PN}/releases/download/v${PV}/${P}-crates.tar.xz
"
S="${WORKDIR}/${PN}-v${PV}-${COMMIT}"

LICENSE="GPL-3+"
# Dependent crate licenses
LICENSE+=" ISC MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64"
IUSE="debug ffmpeg +lz4 +man +opengl +vulkan +zstd"

# The video feature requires Vulkan, even with software encoding/decoding.
REQUIRED_USE="|| ( opengl vulkan ) ffmpeg? ( vulkan )"

# The README says that vulkan-layers are required for the tests, but their
# presence seems to make no difference.

DEPEND="
	ffmpeg? ( media-video/ffmpeg:=[x264] )
	lz4? ( app-arch/lz4:= )
	opengl? ( media-libs/mesa[opengl,wayland] )
	vulkan? ( media-libs/vulkan-loader[wayland] )
	zstd? ( app-arch/zstd:= )
"

RDEPEND="
	${DEPEND}
	virtual/openssh
	debug? ( vulkan? ( media-libs/vulkan-layers ) )
"

BDEPEND="
	${PYTHON_DEPS}
	virtual/pkgconfig
	ffmpeg? (
		dev-util/bindgen
		media-libs/shaderc
	)
	lz4? ( dev-util/bindgen )
	man? ( app-text/scdoc )
	opengl? ( dev-util/bindgen )
	zstd? ( dev-util/bindgen )
"

QA_FLAGS_IGNORED="usr/bin/${PN}"

PATCHES=(
	"${FILESDIR}"/${PN}-cargo-cross.patch
	"${FILESDIR}"/${PN}-feature-logic.patch
)

src_configure() {
	local emesonargs=(
		$(meson_feature man man-pages)
		$(meson_feature ffmpeg with_video)
		$(meson_feature vulkan with_dmabuf)
		$(meson_feature lz4 with_lz4)
		$(meson_feature zstd with_zstd)
		$(meson_feature opengl with_gbm)
		$(meson_use debug)
	)
	meson_src_configure
}

src_compile() {
	cargo_env meson_src_compile
}

src_test() {
	cargo_env meson_src_test
}
