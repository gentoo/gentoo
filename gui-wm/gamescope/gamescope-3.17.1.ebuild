# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit fcaps meson

MY_PV=$(ver_rs 3 -)
MY_PV="${MY_PV//_/-}"

DESCRIPTION="Efficient micro-compositor for running games"
HOMEPAGE="https://github.com/ValveSoftware/gamescope"
EGIT_SUBMODULES=( src/reshade subprojects/{libliftoff,vkroots} )

if [[ ${PV} == "9999" ]]; then
	EGIT_REPO_URI="https://github.com/ValveSoftware/${PN}.git"
	inherit git-r3
else
	RESHADE_COMMIT="696b14cd6006ae9ca174e6164450619ace043283"
	LIBLIFTOFF_COMMIT="0.5.0" # Upstream points at this release.
	VKROOTS_COMMIT="20733b938267dcac60f6ac105dbb757f9cc8df9c"
	SRC_URI="
		https://github.com/ValveSoftware/${PN}/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz
		https://gitlab.freedesktop.org/emersion/libliftoff/-/releases/v${LIBLIFTOFF_COMMIT}/downloads/libliftoff-${LIBLIFTOFF_COMMIT}.tar.gz
		https://github.com/Joshua-Ashton/reshade/archive/${RESHADE_COMMIT}.tar.gz -> reshade-${RESHADE_COMMIT}.tar.gz
		https://github.com/Joshua-Ashton/vkroots/archive/${VKROOTS_COMMIT}.tar.gz -> vkroots-${VKROOTS_COMMIT}.tar.gz
	"
	KEYWORDS="~amd64"
fi

S="${WORKDIR}/${PN}-${MY_PV}"
LICENSE="BSD-2"
SLOT="0"
IUSE="avif gui libei pipewire +sdl systemd test +wsi-layer"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-lang/luajit:2=
	>=dev-libs/libinput-1.14.0:=
	>=dev-libs/wayland-1.23.1
	gui-libs/libdecor
	gui-libs/wlroots:0.20[libinput,X]
	>=media-libs/libdisplay-info-0.4:=
	<media-libs/libdisplay-info-0.5:=
	media-libs/vulkan-loader
	sys-apps/hwdata
	sys-libs/libcap
	>=x11-libs/libdrm-2.4.109
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	>=x11-libs/libxkbcommon-1.8.0
	x11-libs/libXmu
	x11-libs/libXrender
	x11-libs/libXres
	x11-libs/libXtst
	x11-libs/libXxf86vm
	>=x11-libs/pixman-0.43.0
	virtual/libudev
	avif? ( >=media-libs/libavif-1.0.0:= )
	libei? ( dev-libs/libei )
	pipewire? ( >=media-video/pipewire-0.3:= )
	sdl? ( media-libs/libsdl2[video,vulkan] )
	systemd? ( sys-apps/systemd )
	wsi-layer? ( x11-libs/libxcb )
"
DEPEND="
	${RDEPEND}
	>=dev-libs/wayland-protocols-1.41
	>=dev-libs/stb-20240201-r1
	>=dev-util/vulkan-headers-1.4.335
	>=media-libs/glm-1.0.1
	dev-util/spirv-headers
	test? ( dev-cpp/catch:0 )
"
RDEPEND+="
	gui? ( gnome-extra/zenity )
"
BDEPEND="
	dev-util/glslang
	dev-util/wayland-scanner
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}"/${PN}-deprecated-stb.patch
	"${FILESDIR}"/${PN}-subprojects.patch
	"${FILESDIR}"/${PN}-no-git.patch
)

FILECAPS=(
	cap_sys_nice usr/bin/${PN}
)

src_prepare() {
	# ReShade is bundled as a git submodule, but it references an unofficial
	# fork, so we cannot unbundle it. Upstream have requested that we do not
	# unbundle libliftoff or vkroots. Symlink to the extracted sources when not
	# using the git submodules in 9999.
	if [[ ${PV} != "9999" ]]; then
		local dir name commit
		for dir in "${EGIT_SUBMODULES[@]}"; do
			rmdir "${dir}" || die
			name=${dir##*/}
			commit=${name^^}_COMMIT
			mv "../${name}-${!commit}" "${dir}" || die
		done
	fi

	# SPIRV-Headers is required by ReShade. It is bundled as a git submodule but
	# not wrapped with Meson, so we can symlink to our system-wide headers.
	# For 9999, this submodule is not included.
	mkdir -p thirdparty/SPIRV-Headers/include || die
	ln -snf "${ESYSROOT}"/usr/include/spirv thirdparty/SPIRV-Headers/include/ || die

	default
}

src_configure() {
	# systemd is automagic, but we can live with that.
	# Disabling DRM backend is currently broken.
	# https://github.com/ValveSoftware/gamescope/issues/1347
	local emesonargs=(
		$(meson_feature pipewire)
		-Ddrm_backend=enabled
		$(meson_feature sdl sdl2_backend)
		$(meson_feature avif avif_screenshots)
		$(meson_feature libei input_emulation)
		$(meson_use wsi-layer enable_gamescope_wsi_layer)
		-Denable_openvr_support=false
		$(meson_use test enable_tests)
		$(meson_use gui enable_zenity)
		-Dbenchmark=disabled
	)
	meson_src_configure
}

src_install() {
	meson_src_install --skip-subprojects
}
