# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# These don't necessarily have to align with the upstream release.
BUILD_DEPS_COMMIT="v2026.910.121303"
DISPLAYDEV_COMMIT="v2026.630.230908"
ENET_COMMIT="aca87840b57f045a1f7f9299e4b1b9b8e2a5e2f1"
GLAD_COMMIT="v2.0.8"
LZBC_COMMIT="v2026.905.172735"
MOONLIGHT_COMMIT="62e066388f1a1b133e0bee947b9a374311a3354b"
NANORS_COMMIT="b1e3c22ca0cdc0bb83e3cd6ed1a2fc77869ed99a"
TRAY_COMMIT="v2026.906.164042"
VHID_COMMIT="v2026.914.1218.10"
SWS_COMMIT="546895a93a29062bb178367b46c7afb72da9881e"
WLRP_COMMIT="bf4fc79abc359eea5a0edec0ac6d4a2b2955f82a"
FFMPEG_VERSION="9.1"

# To make the assets tarball:
# PV=
# EGIT_OVERRIDE_COMMIT_LIZARDBYTE_SUNSHINE=v$PV ebuild sunshine-9999.ebuild clean compile
# XZ_OPT=-9 gtar --xform="s:^:Sunshine-$PV/:" -Jcf /var/cache/distfiles/sunshine-assets-$PV.tar.xz -C /var/tmp/portage/net-misc/sunshine-9999/work/sunshine-9999 assets/

if [[ ${PV} = 9999* ]]; then
	inherit git-r3
else
	SRC_URI="
		https://github.com/LizardByte/Sunshine/archive/refs/tags/v${PV}.tar.gz
			-> ${P}.tar.gz
		https://github.com/LizardByte/build-deps/archive/${BUILD_DEPS_COMMIT}.tar.gz
			-> LizardByte-build-deps-${BUILD_DEPS_COMMIT}.tar.gz
		https://github.com/LizardByte/libdisplaydevice/archive/${DISPLAYDEV_COMMIT}.tar.gz
			-> libdisplaydevice-${DISPLAYDEV_COMMIT#v}.tar.gz
		https://github.com/cgutman/enet/archive/${ENET_COMMIT}.tar.gz
			-> moonlight-enet-${ENET_COMMIT}.tar.gz
		https://github.com/Dav1dde/glad/archive/${GLAD_COMMIT}.tar.gz
			-> glad-${GLAD_COMMIT}.tar.gz
		https://github.com/LizardByte/lizardbyte-common/archive/${LZBC_COMMIT}.tar.gz
			-> lizardbyte-common-${LZBC_COMMIT}.tar.gz
		https://github.com/moonlight-stream/moonlight-common-c/archive/${MOONLIGHT_COMMIT}.tar.gz
			-> moonlight-common-c-${MOONLIGHT_COMMIT}.tar.gz
		https://github.com/sleepybishop/nanors/archive/${NANORS_COMMIT}.tar.gz
			-> nanors-${NANORS_COMMIT}.tar.gz
		https://github.com/LizardByte/tray/archive/${TRAY_COMMIT}.tar.gz
			-> LizardByte-tray-${TRAY_COMMIT}.tar.gz
		https://github.com/LizardByte/libvirtualhid/archive/${VHID_COMMIT}.tar.gz
			-> libvirtualhid-${VHID_COMMIT}.tar.gz
		https://gitlab.com/eidheim/Simple-Web-Server/-/archive/${SWS_COMMIT}/Simple-Web-Server-${SWS_COMMIT}.tar.bz2
		https://gitlab.freedesktop.org/wlroots/wlr-protocols/-/archive/${WLRP_COMMIT}/wlr-protocols-${WLRP_COMMIT}.tar.bz2
		https://ffmpeg.org/releases/ffmpeg-${FFMPEG_VERSION}.tar.xz
		https://dev.gentoo.org/~chewi/distfiles/${PN}-assets-${PV}.tar.xz
	"
	KEYWORDS="~amd64 ~arm64"
	S="${WORKDIR}/Sunshine-${PV}"
fi

PYTHON_COMPAT=( python3_{12..15} )

inherit cmake fcaps flag-o-matic optfeature python-any-r1 systemd toolchain-funcs udev xdg

DESCRIPTION="Self-hosted game stream host for Moonlight"
HOMEPAGE="https://github.com/LizardByte/Sunshine"
LICENSE="GPL-3"
SLOT="0"
IUSE="cuda debug kde +libdrm pipewire svt-av1 systemd trayicon vaapi vulkan wayland X x264 x265"

# Strings for CPU features in the useflag[:configure_option] form
# if :configure_option isn't set, it will use 'useflag' as configure option
ARM_CPU_FEATURES=(
	cpu_flags_arm_thumb:armv5te
	cpu_flags_arm_v6:armv6
	cpu_flags_arm_thumb2:armv6t2
	cpu_flags_arm_neon:neon
	cpu_flags_arm_vfp:vfp
	cpu_flags_arm_vfpv3:vfpv3
	cpu_flags_arm_v8:armv8
	cpu_flags_arm_asimddp:dotprod
	cpu_flags_arm_i8mm:i8mm
)
ARM_CPU_REQUIRED_USE="
	arm64? ( cpu_flags_arm_v8 )
	cpu_flags_arm_v8? ( cpu_flags_arm_vfpv3 cpu_flags_arm_neon )
	cpu_flags_arm_neon? (
		cpu_flags_arm_vfp
		arm? ( cpu_flags_arm_thumb2 )
	)
	cpu_flags_arm_vfpv3? ( cpu_flags_arm_vfp )
	cpu_flags_arm_thumb2? ( cpu_flags_arm_v6 )
	cpu_flags_arm_v6? (
		arm? ( cpu_flags_arm_thumb )
	)
"
PPC_CPU_FEATURES=( cpu_flags_ppc_altivec:altivec cpu_flags_ppc_vsx:vsx cpu_flags_ppc_vsx2:power8 )
PPC_CPU_REQUIRED_USE="
	cpu_flags_ppc_vsx? ( cpu_flags_ppc_altivec )
	cpu_flags_ppc_vsx2? ( cpu_flags_ppc_vsx )
"
X86_CPU_FEATURES_RAW=( 3dnow:amd3dnow 3dnowext:amd3dnowext aes:aesni avx:avx avx2:avx2 fma3:fma3 fma4:fma4 mmx:mmx
					   mmxext:mmxext sse:sse sse2:sse2 sse3:sse3 ssse3:ssse3 sse4_1:sse4 sse4_2:sse42 xop:xop )
X86_CPU_FEATURES=( ${X86_CPU_FEATURES_RAW[@]/#/cpu_flags_x86_} )
X86_CPU_REQUIRED_USE="
	cpu_flags_x86_avx2? ( cpu_flags_x86_avx )
	cpu_flags_x86_fma4? ( cpu_flags_x86_avx )
	cpu_flags_x86_fma3? ( cpu_flags_x86_avx )
	cpu_flags_x86_xop?  ( cpu_flags_x86_avx )
	cpu_flags_x86_avx?  ( cpu_flags_x86_sse4_2 )
	cpu_flags_x86_aes? ( cpu_flags_x86_sse4_2 )
	cpu_flags_x86_sse4_2?  ( cpu_flags_x86_sse4_1 )
	cpu_flags_x86_sse4_1?  ( cpu_flags_x86_ssse3 )
	cpu_flags_x86_ssse3?  ( cpu_flags_x86_sse3 )
	cpu_flags_x86_sse3?  ( cpu_flags_x86_sse2 )
	cpu_flags_x86_sse2?  ( cpu_flags_x86_sse )
	cpu_flags_x86_sse?  ( cpu_flags_x86_mmxext )
	cpu_flags_x86_mmxext?  ( cpu_flags_x86_mmx )
	cpu_flags_x86_3dnowext?  ( cpu_flags_x86_3dnow )
	cpu_flags_x86_3dnow?  ( cpu_flags_x86_mmx )
"

CPU_FEATURES_MAP=(
	${ARM_CPU_FEATURES[@]}
	${PPC_CPU_FEATURES[@]}
	${X86_CPU_FEATURES[@]}
)
IUSE="${IUSE}
	${CPU_FEATURES_MAP[@]%:*}"

CPU_REQUIRED_USE="
	${ARM_CPU_REQUIRED_USE}
	${PPC_CPU_REQUIRED_USE}
	${X86_CPU_REQUIRED_USE}
"

REQUIRED_USE="
	${CPU_REQUIRED_USE}
	|| ( cuda libdrm wayland X )
	kde? ( pipewire wayland )
	pipewire? ( wayland )
"

CDEPEND="
	>=dev-libs/boost-1.89:=[nls]
	dev-libs/glib:2
	dev-libs/libevdev
	dev-libs/openssl:=
	media-libs/opus
	net-libs/miniupnpc:=
	net-misc/curl
	sys-libs/libcap
	|| (
		media-libs/libpulse
		media-sound/apulse[sdk]
	)
	libdrm? ( x11-libs/libdrm )
	pipewire? ( media-video/pipewire:= )
	svt-av1? ( media-libs/svt-av1:= )
	trayicon? (
		dev-libs/libayatana-appindicator
		x11-libs/libnotify
	)
	vaapi? ( media-libs/libva:=[wayland?,X?] )
	wayland? (
		dev-libs/wayland
		x11-libs/libdrm
	)
	X? ( x11-libs/libX11 )
	x264? ( media-libs/x264:= )
	x265? ( media-libs/x265:= )
"

RDEPEND="
	${CDEPEND}
	media-libs/mesa[vaapi?]
	cuda? ( x11-drivers/nvidia-drivers )
	kde? ( kde-plasma/kwin[screencast(-)] )
	vulkan? ( media-libs/vulkan-loader )
	X? (
		x11-libs/libxcb
		x11-libs/libXfixes
		x11-libs/libXrandr
		x11-libs/libXtst
	)
"

# Ensure that the minimum Clang version permitted supports the maximum
# nvidia-cuda-toolkit version permitted. See PARTIALLY_SUPPORTED in Clang's
# Basic/Cuda.h. Also check the minimum CUDA version required by Sunshine in
# linux.cmake. It's okay if Clang doesn't support the latest CUDA versions.

DEPEND="
	${CDEPEND}
	dev-cpp/nlohmann_json
	>=media-libs/amf-headers-1.5.2
	=media-libs/nv-codec-headers-13*
	cuda? (
		>=dev-util/nvidia-cuda-toolkit-12
		<dev-util/nvidia-cuda-toolkit-13.5
	)
	kde? ( >=dev-libs/plasma-wayland-protocols-1.21 )
	pipewire? ( x11-libs/libdrm )
	vulkan? (
		>=dev-util/vulkan-headers-1.4.317
		x11-libs/libdrm
	)
	wayland? (
		dev-libs/wayland-protocols
		x11-libs/libdrm
	)
"

BDEPEND="
	${PYTHON_DEPS}
	net-libs/nodejs[npm]
	virtual/pkgconfig
	cpu_flags_x86_mmx? ( >=dev-lang/nasm-2.13 )
	cuda? ( >=llvm-core/clang-23[llvm_targets_NVPTX] )
	wayland? ( dev-util/wayland-scanner )
	$(python_gen_any_dep '
		dev-python/jinja2[${PYTHON_USEDEP}]
	')
"

PATCHES=(
	"${FILESDIR}"/${PN}-cpm.patch
)

# Make this mess a bit simpler.
CMAKE_IN_SOURCE_BUILD=1

# Make npm behave.
export npm_config_audit=false
export npm_config_color=false
export npm_config_foreground_scripts=true
export npm_config_loglevel=verbose
export npm_config_optional=true # https://github.com/npm/cli/issues/4828
export npm_config_progress=false
export npm_config_save=false

python_check_deps() {
	# needed for glad
	python_has_version "dev-python/jinja2[${PYTHON_USEDEP}]"
}

src_unpack() {
	if [[ ${PV} = 9999* ]]; then
		local EGIT_REPO_URI="https://github.com/LizardByte/Sunshine.git"
		local EGIT_SUBMODULES=( third-party/lizardbyte-common )
		git-r3_src_unpack

		# The following must download things in src_unpack to avoid the sandbox.
		cd "${S}" || die

		cmake -P /dev/stdin <<-EOF | tee "${T}"/cmake-git.sh >/dev/null || die
		include(cmake/cpm/CPM.cmake)
		include(package-lock.cmake)
		foreach(PKG IN ITEMS build_deps glad libdisplaydevice libvirtualhid moonlight-common-c simple_web_server tray wlr_protocols)
			cmake_parse_arguments(PKG "" "GIT_REPOSITORY;GIT_TAG;DOWNLOAD_ONLY;GIT_CONFIG;GIT_SHALLOW;GIT_SUBMODULES_RECURSE;NAME" "GIT_SUBMODULES" \${CPM_DECLARATION_\${PKG}})
			list(JOIN PKG_GIT_SUBMODULES " " PKG_GIT_SUBMODULES)
			string(REPLACE "-" "_" PKG_ENV_NAME "\${PKG}")
			file(WRITE /dev/stdout "
				local EGIT_REPO_URI='\${PKG_GIT_REPOSITORY}'
				local EGIT_COMMIT='\${PKG_GIT_TAG}'
				local EGIT_SUBMODULES=( \${PKG_GIT_SUBMODULES} )
				local EGIT_CHECKOUT_DIR='${WORKDIR}/\${PKG}'
				unset EGIT_BRANCH
				git-r3_src_unpack
				export CPM_\${PKG_ENV_NAME}_SOURCE=\"\\\${EGIT_CHECKOUT_DIR}\"
			")
		endforeach()
		EOF

		source "${T}"/cmake-git.sh || die
		npm install || die

		cd "${CPM_build_deps_SOURCE}" || die
		cmake -P /dev/stdin <<-EOF | tee "${T}"/cmake-git.sh >/dev/null || die
			$(grep -Fi 'set(FFMPEG_TAG' package-lock.cmake)
			file(WRITE /dev/stdout "local EGIT_COMMIT='\${FFMPEG_TAG}'")
		EOF

		# Use upstream server like our ffmpeg package does, not GitHub.
		local EGIT_REPO_URI="https://git.ffmpeg.org/ffmpeg.git"
		local EGIT_SUBMODULES=()
		local EGIT_CHECKOUT_DIR="${WORKDIR}/FFmpeg"
		local EGIT_BRANCH="release/$(ver_cut 1-2 ${FFMPEG_VERSION})"
		source "${T}"/cmake-git.sh || die
		git-r3_src_unpack
		export CPM_ffmpeg_SOURCE="${EGIT_CHECKOUT_DIR}"
	else
		default
		find moonlight-common-c-${MOONLIGHT_COMMIT} "${S}"/third-party \
			build-deps-${BUILD_DEPS_COMMIT#v}/third-party/FFmpeg -mindepth 1 -type d -empty -delete || die

		mv enet-${ENET_COMMIT} moonlight-common-c-${MOONLIGHT_COMMIT}/enet || die
		mv nanors-${NANORS_COMMIT} moonlight-common-c-${MOONLIGHT_COMMIT}/nanors || die

		mv build-deps-${BUILD_DEPS_COMMIT#v} "${S}"/third-party/build-deps || die
		mv libdisplaydevice-${DISPLAYDEV_COMMIT#v} "${S}"/third-party/libdisplaydevice || die
		mv glad-${GLAD_COMMIT#v} "${S}"/third-party/glad || die
		mv lizardbyte-common-${LZBC_COMMIT#v} "${S}"/third-party/lizardbyte-common || die
		mv moonlight-common-c-${MOONLIGHT_COMMIT} "${S}"/third-party/moonlight-common-c || die
		mv tray-${TRAY_COMMIT#v} "${S}"/third-party/tray || die
		mv libvirtualhid-${VHID_COMMIT#v} "${S}"/third-party/libvirtualhid || die
		mv Simple-Web-Server-${SWS_COMMIT} "${S}"/third-party/Simple-Web-Server || die
		mv wlr-protocols-${WLRP_COMMIT} "${S}"/third-party/wlr-protocols || die
		mv ffmpeg-${FFMPEG_VERSION} "${S}"/third-party/build-deps/third-party/FFmpeg/FFmpeg || die
	fi
}

src_prepare() {
	pushd "${CPM_ffmpeg_SOURCE}" >/dev/null || die
	eapply "${CPM_build_deps_SOURCE}"/patches/FFmpeg/FFmpeg/*/*.patch
	popd >/dev/null || die

	CMAKE_USE_DIR="${CPM_build_deps_SOURCE}" cmake_src_prepare
	default_src_prepare() { :; } # Hack to avoid double patching! :(
	CMAKE_USE_DIR="${S}" cmake_src_prepare
}

src_configure() {
	# The build assumes these files are bundled.
	export CPM_plasma_wayland_protocols_SOURCE="${WORKDIR}"/plasma-wayland-protocols
	mkdir -p "${CPM_build_deps_SOURCE}"/dist/ffmpeg/include "${CPM_plasma_wayland_protocols_SOURCE}"/src || die
	ln -snf "${ESYSROOT}"/usr/include/ffnvcodec "${CPM_build_deps_SOURCE}"/dist/ffmpeg/include/ || die
	ln -snf "${ESYSROOT}"/usr/share/plasma-wayland-protocols "${CPM_plasma_wayland_protocols_SOURCE}"/src/protocols || die

	local mycmakeargs=(
		-DBASH_EXECUTABLE="${BROOT}"/bin/true
		-DBUILD_ALL_SUNSHINE=no
		-DBUILD_ALL=no
		-DBUILD_FFMPEG=on
		-DBUILD_FFMPEG_AMF=no
		-DBUILD_FFMPEG_CBS=yes
		-DBUILD_FFMPEG_DAV1D=no
		-DBUILD_FFMPEG_LIBVA=no
		-DBUILD_FFMPEG_MF=no
		-DBUILD_FFMPEG_NV_CODEC_HEADERS=no
		-DBUILD_FFMPEG_OPUS=no
		-DBUILD_FFMPEG_SVT_AV1=no
		-DBUILD_FFMPEG_TOOLS=no
		-DBUILD_FFMPEG_VULKAN=no
		-DBUILD_FFMPEG_X264=no
		-DBUILD_FFMPEG_X265=no
		-DBUILD_SHARED_LIBS=no
		-DCMAKE_INSTALL_PREFIX="${CPM_build_deps_SOURCE}"/dist
	)
	CMAKE_USE_DIR="${CPM_build_deps_SOURCE}" cmake_src_configure

	local myconf=(
		--prefix="${CPM_build_deps_SOURCE}"/FFmpeg
		--cc="$(tc-getCC)"
		--cxx="$(tc-getCXX)"
		--ar="$(tc-getAR)"
		--nm="$(tc-getNM)"
		--strip="$(tc-getSTRIP)"
		--ranlib="$(tc-getRANLIB)"
		--pkg-config="$(tc-getPKG_CONFIG)"
		--optflags="${CFLAGS}"
		--disable-all
		--disable-autodetect
		--disable-cuda-nvcc
		--disable-error-resilience
		--disable-everything
		--disable-faan
		--disable-iconv
		--disable-network
		--disable-optimizations
		--disable-stripping
		--enable-amf
		--enable-avcodec
		--enable-ffnvcodec
		--enable-gpl
		--enable-nvenc
		--enable-static
		--enable-swscale
		--enable-v4l2_m2m
		--enable-vulkan-static
		$(use_enable cuda)
		$(use_enable cuda cuda_llvm)
		$(use_enable svt-av1 libsvtav1)
		$(use_enable vaapi)
		$(use_enable vulkan)
		$(use_enable x264 libx264)
		$(use_enable x265 libx265)
		$(usev svt-av1 --enable-encoder=libsvtav1)
		$(usev vaapi --enable-encoder=h264_vaapi,hevc_vaapi,av1_vaapi)
		$(usev vulkan --enable-encoder=h264_vulkan,hevc_vulkan,av1_vulkan)
		$(usev x264 --enable-encoder=libx264)
		$(usev x265 --enable-encoder=libx265)
		--enable-encoder=h264_amf,hevc_amf,av1_amf
		--enable-encoder=h264_nvenc,hevc_nvenc,av1_nvenc
		--enable-encoder=h264_v4l2m2m,hevc_v4l2m2m
	)

	# CPU features
	for i in "${CPU_FEATURES_MAP[@]}" ; do
		use ${i%:*} || myconf+=( --disable-${i#*:} )
	done

	# Try to get cpu type based on CFLAGS.
	# Bug #172723
	# We need to do this so that features of that CPU will be better used
	# If they contain an unknown CPU it will not hurt since ffmpeg's configure
	# will just ignore it.
	for i in $(get-flag mcpu) $(get-flag march) ; do
		[[ ${i} = native ]] && i="host" # bug #273421
		myconf+=( --cpu=${i} )
		break
	done

	# cross compile support
	if tc-is-cross-compiler ; then
		myconf+=( --enable-cross-compile --arch=$(tc-arch-kernel) --cross-prefix=${CHOST}- --host-cc="$(tc-getBUILD_CC)" )
		case ${CHOST} in
			*mingw32*)
				myconf+=( --target-os=mingw32 )
				;;
			*linux*)
				myconf+=( --target-os=linux )
				;;
		esac
	fi

	cd "${CPM_ffmpeg_SOURCE}" || die
	echo ./configure "${myconf[@]}"
	./configure "${myconf[@]}" || die

	local mycmakeargs=(
		-DBUILD_SHARED_LIBS=no
		-DBOOST_USE_STATIC=no
		-DBUILD_DOCS=no
		-DBUILD_TESTS=no
		-DFFMPEG_PLATFORM_LIBRARIES="$(usev svt-av1 SvtAv1Enc);$(usev vaapi 'va;va-drm');$(usev vulkan);$(usev x264);$(usev x265)"
		-DFFMPEG_PREPARED_BINARIES="${CPM_build_deps_SOURCE}"/dist/ffmpeg
		-DGLAD_SKIP_PIP_INSTALL=yes
		-DSUNSHINE_ASSETS_DIR=share/${PN}
		-DSUNSHINE_ENABLE_CUDA=$(usex cuda)
		-DSUNSHINE_ENABLE_DRM=$(usex libdrm)
		-DSUNSHINE_ENABLE_KWIN=$(usex kde)
		-DSUNSHINE_ENABLE_PORTAL=$(usex pipewire)
		-DSUNSHINE_ENABLE_VAAPI=$(usex vaapi)
		-DSUNSHINE_ENABLE_VULKAN=$(usex vulkan)
		-DSUNSHINE_ENABLE_WAYLAND=$(usex wayland)
		-DSUNSHINE_ENABLE_X11=$(usex X)
		-DSUNSHINE_ENABLE_TRAY=$(usex trayicon)
		-DSUNSHINE_SYSTEM_WAYLAND_PROTOCOLS=yes
		-DSUNSHINE_SYSTEM_VULKAN_HEADERS=yes
		-DUDEV_RULES_INSTALL_DIR=$(get_udevdir)/rules.d
	)

	if use cuda; then
		mycmakeargs+=(
			-DCMAKE_CUDA_COMPILER=clang++
			-DCUDA_INHERIT_COMPILE_OPTIONS=no
		)
	fi

	if use systemd; then
		mycmakeargs+=( -DSYSTEMD_USER_UNIT_INSTALL_DIR=$(systemd_get_userunitdir) )
	fi

	if [[ ${PV} != 9999* ]]; then
		mycmakeargs+=( -DNPM="${BROOT}"/bin/true )
		local -x BUILD_VERSION=v${PV} BRANCH=master COMMIT=
	fi

	CMAKE_USE_DIR="${S}" cmake_src_configure
}

src_compile() {
	emake -C "${CPM_ffmpeg_SOURCE}" V=1
	emake -C "${CPM_ffmpeg_SOURCE}" V=1 install
	CMAKE_USE_DIR="${CPM_build_deps_SOURCE}" cmake_src_compile cbs
	CMAKE_USE_DIR="${CPM_build_deps_SOURCE}" cmake_build install cbs
	CMAKE_USE_DIR="${S}" npm_config_offline=1 cmake_src_compile
}

pkg_postinst() {
	udev_reload
	xdg_pkg_postinst

	local caps="cap_sys_nice"
	use libdrm && caps+=",cap_sys_admin"
	fcaps "${caps}+p" usr/bin/${PN}

	optfeature "hardware encoding with AMD's Advanced Media Framework" media-video/amdgpu-pro-amf

	elog "At upstream's request, please report any issues to https://bugs.gentoo.org"
	elog "rather than going directly to them."
}

pkg_postrm() {
	udev_reload
	xdg_pkg_postrm
}
