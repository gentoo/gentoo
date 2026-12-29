# Copyright 2020-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Add tinyasr@0.1.0 after 7.5.3
CRATES="
	autocfg@1.5.1
	hashbrown@0.17.2
	memchr@2.4.0
	num-integer@0.1.47
	once_cell@1.21.4
	phf@0.13.1
	phf_shared@0.13.1
	proc-macro2@1.0.107
	quote@1.0.47
	rustc-hash@2.1.3
	seq-macro@0.3.6
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	siphasher@1.0.4
	syn@2.0.119
	syn@3.0.10
	tinyvec@1.13.3
	unicode-ident@1.0.27
	xsum@0.1.6
"

declare -A GIT_CRATES=(
	[regress]="https://github.com/UnigramDev/regress;7c02c03a8a8c2fbddb74c167f15c3875247ebb69;"
)

PYTHON_COMPAT=( python3_{13..15} )

inherit cargo xdg cmake python-any-r1 optfeature flag-o-matic

DESCRIPTION="Official desktop client for Telegram"
HOMEPAGE="https://desktop.telegram.org https://github.com/telegramdesktop/tdesktop"

MY_P="tdesktop-${PV}-full"

SRC_URI="
	https://github.com/telegramdesktop/tdesktop/releases/download/v${PV}/${MY_P}.tar.gz
	${CARGO_CRATE_URIS}
"
S="${WORKDIR}/${MY_P}"

LICENSE="BSD GPL-3-with-openssl-exception LGPL-2+"
# Dependent crate licenses
LICENSE+=" MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"
IUSE="dbus enchant +fonts screencast wayland webkit +X"

CDEPEND="
	!net-im/telegram-desktop-bin
	app-arch/lz4:=
	dev-cpp/abseil-cpp:=
	dev-cpp/ada:=
	dev-cpp/cld3:=
	dev-cpp/toomanycooks
	dev-libs/glib:2
	dev-libs/libfido2:=
	dev-libs/openssl:=
	dev-libs/qr-code-generator:=
	dev-libs/xxhash
	>=dev-qt/qtbase-6.11:6=[dbus?,gui,network,opengl,ssl,wayland?,widgets]
	>=dev-qt/qtimageformats-6.11:6
	>=dev-qt/qtsvg-6.11:6
	gui-libs/tlottie:=
	kde-frameworks/kcoreaddons:6
	media-libs/libjpeg-turbo:=
	media-libs/openal
	media-libs/rnnoise:=
	>=media-libs/tg_owt-0_pre20261210:=[screencast=,X=]
	>=media-video/ffmpeg-6:=[opus,vpx,x264]
	net-libs/tdlib:=[tde2e]
	>=net-libs/wallet-engine-telegram-0.0.7_p20261122:=
	sys-apps/hwloc:=
	virtual/minizip:=
	x11-libs/pango
	>=app-text/hunspell-1.7:=
	enchant? ( app-text/enchant:= )
	webkit? ( wayland? (
		>=dev-qt/qtdeclarative-6.11:6
		>=dev-qt/qtwayland-6.11:6[compositor(+),qml]
	) )
"
RDEPEND="${CDEPEND}
	webkit? ( || ( net-libs/webkit-gtk:4.1 net-libs/webkit-gtk:6 ) )
"
DEPEND="${CDEPEND}
	>=dev-cpp/cppgir-2.0_p20240315
	dev-cpp/expected
	dev-cpp/expected-lite
	>=dev-cpp/ms-gsl-4.1.0
	dev-cpp/range-v3
	>=dev-libs/protobuf-21.12
	dev-libs/tmarkdown
	<=dev-libs/tmath-0.1.0_p20261210-r9999
	>=media-libs/tinyasr-0.1.0
"

BDEPEND="
	${PYTHON_DEPS}
	>=dev-build/cmake-3.16
	>=dev-cpp/cppgir-2.0_p20260226
	dev-qt/qtshadertools
	>=dev-util/gdbus-codegen-2.80.5-r1
	virtual/pkgconfig
	webkit? ( wayland? ( dev-util/wayland-scanner ) )
"
# NOTE: dev-cpp/expected-lite used indirectly by a dev-cpp/cppgir header file
# NOTE: sys-apps/hwloc is depended upon by dev-cpp/toomanycooks, but needs to
#       cause SLOT rebuilds here, as dev-cpp/toomanycooks is header-only

PATCHES=(
	"${FILESDIR}"/tdesktop-5.7.2-cstring.patch
	"${FILESDIR}"/tdesktop-5.8.3-cstdint.patch
	"${FILESDIR}"/tdesktop-5.14.3-system-cppgir.patch
)

pkg_pretend() {
	if [[ ${MERGE_TYPE} != binary ]]; then
		if has ccache ${FEATURES}; then
			ewarn "ccache does not work with ${PN} out of the box"
			ewarn "due to usage of precompiled headers"
			ewarn "check bug https://bugs.gentoo.org/715114 for more info"
			ewarn
		fi
	fi
}

src_prepare() {
	# Happily fail if libraries aren't found...
	find -type f \( -name 'CMakeLists.txt' -o -name '*.cmake' \) \
		\! -path './cmake/external/qt/package.cmake' \
		-print0 | xargs -0 sed -i \
		-e '/pkg_check_modules(/s/[^ ]*)/REQUIRED &/' \
		-e '/find_package(/s/)/ REQUIRED)/' \
		-e '/find_library(/s/)/ REQUIRED)/' \
		-e '/find_path(/s/)/ REQUIRED)/' || die
	# Make sure to check the excluded files for new
	# CMAKE_DISABLE_FIND_PACKAGE/CMAKE_REQUIRE_FIND_PACKAGE entries.

	# Change custom regress version to avoid collision.
	sed -i "s/0.12.0/0.11.0/" "${S}/Telegram/ThirdParty/nova-safe/regress/Cargo.toml" || die
	sed -i "s/0.12.0/0.11.0/" "${S}/Telegram/ThirdParty/nova-safe/Cargo.lock" || die

	# Can't work online in sandbox and ECARGO_OFFLINE is ineffective for this purpose
	sed -i "s/--locked/--offline/" "${S}/Telegram/cmake/build_widget_helper_rust.cmake" || die

	# Some packages are found through pkg_check_modules, rather than find_package
	sed -e '/find_package(lz4 /d' -i cmake/external/lz4/CMakeLists.txt || die
	sed -e '/find_package(xxHash /d' -i cmake/external/xxhash/CMakeLists.txt || die
	sed -e '/find_package(minizip /d' -i cmake/external/minizip/CMakeLists.txt || die
	sed -e '/find_package(Opus /d' -i cmake/external/opus/CMakeLists.txt || die

	# Greedily remove ThirdParty directories, keep only ones that interest us
	local keep=(
		libprisma  # Telegram-specific library, no stable releases
		tgcalls  # Telegram-specific library, no stable releases
		tinyasr
		tmarkdown
		tmath
		twidget  # Telegram-specific fork of litehtml, no stable releases
		nova-safe  # Telegram-specific fork of Nova JavaScript engine, no stable releases
		widget-sandbox  # Telegram-specific library
		xdg-desktop-portal  # Only a few xml files are used with gdbus-codegen
		zxcvbn  # TODO: Unbundleable, but hardcoded in cmakelists
				#       see Telegram/cmake/lib_zxcvbn.cmake (I'm tired, chief)
	)
	for x in Telegram/ThirdParty/*; do
		has "${x##*/}" "${keep[@]}" || rm -r "${x}" || die
	done

	# These libraries are used only for bundled ffmpeg, and don't need to be
	# available during build.
	: > cmake/external/openh264/CMakeLists.txt || die
	: > cmake/external/vpx/CMakeLists.txt || die

	# Control libdispatch dependency from here, as there's no
	# CMAKE_DISABLE_FIND_PACKAGE for find_library
	: > cmake/external/dispatch/CMakeLists.txt || die

	# This library is only ever used during development
	: > cmake/external/tdesktop_rust/CMakeLists.txt || die

	# Control QtDBus dependency from here, to avoid messing with QtGui.
	# QtGui will use find_package to find QtDbus as well, which
	# conflicts with the -DCMAKE_DISABLE_FIND_PACKAGE method.
	if ! use dbus; then
		sed -e '/find_package(Qt[^ ]* OPTIONAL_COMPONENTS/s/DBus *//' \
			-i cmake/external/qt/package.cmake || die
	fi

	# Control automagic dep only needed when USE="webkit wayland"
	if ! use webkit || ! use wayland; then
		sed -e 's/QT_CONFIG(wayland_compositor_quick)/0/' \
			-i Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h || die
	fi

	## Control automagic dependency on KF6WindowSystem, through USE=wayland
	## This dependency is only used for its KWaylandExtras module.
	#if ! use wayland; then
	# == Disabled for now, until -DDESKTOP_APP_DISABLE_PRIVATE_QT_API can be used.
	# 	 This dependency is only used in that build mode.
	# 	 Be sure to add "wayland? ( kde-frameworks/kwindowsystem:6[wayland] )"
	# 	   to the CDEPEND vairable, if enabling this.
	if true; then
		sed -e '/find_package(KF${QT_VERSION_MAJOR}WindowSystem /d' \
			-i Telegram/lib_base/CMakeLists.txt || die
	fi

	# Shut the CMake 4 QA checker up by removing unused CMakeLists files
	rm cmake/external/glib/cppgir/expected-lite/example/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/test/CMakeLists.txt || die
	rm cmake/external/glib/cppgir/expected-lite/CMakeLists.txt || die

	# Patch around CMake 4 requirement in cmark-gfm
	# (this patch is only valid with -DCMARK_TESTS=OFF, which telegram sets)
	#grep -q '^cmake_minimum_required(VERSION 3.0)$' \
	#	Telegram/ThirdParty/cmark-gfm/CMakeLists.txt \
	#	|| die 'Stale cmake patch, remove me'
	#sed -e '/^cmake_minimum_required(/s/3.0/4.0/' \
	#	-i Telegram/ThirdParty/cmark-gfm/CMakeLists.txt || die

	sed -e "\:-DHELPER_CARGO_HOME=:s:\$[^\)]*:'${CARGO_HOME}':" \
		-i Telegram/cmake/lib_widget_helper_rust.cmake || die

	# 7.5.4 has package collision in the lockfile
	# if there are two different instances of regress present
	# so we removed the oldest one.
#rm -rf Telegram/ThirdParty/nova-safe/regress
#ln -s ../regress-7c02c03a8a8c2fbddb74c167f15c3875247ebb69/ Telegram/ThirdParty/nova-safe/regress
	cmake_src_prepare
}

src_configure() {

	# Having user paths sneak into the build environment through the
	# XDG_DATA_DIRS variable causes all sorts of weirdness with cppgir:
	# - bug 909038: can't read from flatpak directories (fixed upstream)
	# - bug 920819: system-wide directories ignored when variable is set
	export XDG_DATA_DIRS="${ESYSROOT}/usr/share"

	# Evil flag (See https://bugs.gentoo.org/919201)
	filter-flags -fno-delete-null-pointer-checks

	# The ABI of media-libs/tg_owt breaks if the -DNDEBUG flag doesn't keep
	# the same state across both projects.
	# See https://bugs.gentoo.org/866055
	append-cppflags -DNDEBUG

	local no_webkit_wayland=$(use webkit && use wayland && echo no || echo yes)
	local use_webkit_wayland=$(use webkit && use wayland && echo yes || echo no)
	local mycmakeargs=(
		-DQT_VERSION_MAJOR=6
		-DDESKTOP_APP_DISABLE_QT_PLUGINS=ON

		# Use in the future, currently breaks some silly things.
		# This would allow us to remove the '=' in dev-qt/qtbase:6=,
		#   avoiding needless rebuilds of this already massive app.
		#-DDESKTOP_APP_DISABLE_PRIVATE_QT_API=ON

		## Use system fonts instead of bundled ones
		-DDESKTOP_APP_USE_PACKAGED_FONTS=$(usex !fonts)

		# Override new cmake.eclass defaults (https://bugs.gentoo.org/921939)
		# Upstream never tests this any other way
		-DCMAKE_DISABLE_PRECOMPILE_HEADERS=OFF

		# Control automagic dependencies on certain packages
		## These libraries are only used in lib_webview, for wayland
		## See Telegram/lib_webview/webview/platform/linux/webview_linux_compositor.h
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6Quick=${no_webkit_wayland}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6QuickWidgets=${no_webkit_wayland}
		-DCMAKE_DISABLE_FIND_PACKAGE_Qt6WaylandCompositor=${no_webkit_wayland}

		# Make sure dependencies that aren't patched to be REQUIRED in
		# src_prepare, are found.  This was suggested to me by the telegram
		# devs, in lieu of having explicit flags in the build system.
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6DBus=$(usex dbus)
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6Quick=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6QuickWidgets=${use_webkit_wayland}
		-DCMAKE_REQUIRE_FIND_PACKAGE_Qt6WaylandCompositor=${use_webkit_wayland}

		# Build against patched wallet-engine
		# and other libraries written in Rust
		-DDESKTOP_APP_TINYASR_INCLUDE_DIR="${ESYSROOT}/usr/include/tinyasr"
		-DDESKTOP_APP_TINYASR_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtinyasr.so"

		-DDESKTOP_APP_TINYLID_INCLUDE_DIR="${ESYSROOT}/usr/include/tinyasr"
		-DDESKTOP_APP_TINYLID_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtinyasr.so"

		-DDESKTOP_APP_TMARKDOWN_INCLUDE_DIR="${ESYSROOT}/usr/include/tmarkdown"
		-DDESKTOP_APP_TMARKDOWN_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtmarkdown_c.so"

		-DDESKTOP_APP_TMATH_INCLUDE_DIR="${ESYSROOT}/usr/include/tmath"
		-DDESKTOP_APP_TMATH_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libtmath_c.so"

		-DDESKTOP_APP_WALLET_ENGINE_INCLUDE_DIR="${ESYSROOT}/usr/include/wallet_engine-telegram"
		-DDESKTOP_APP_WALLET_ENGINE_LIBRARY="${ESYSROOT}/usr/$(get_libdir)/libwallet_engine-telegram.so"

		# end of dynamic libraries written in Rust

	)

	if [[ -n ${MY_TDESKTOP_API_ID} && -n ${MY_TDESKTOP_API_HASH} ]]; then
		einfo "Found custom API credentials"
		mycmakeargs+=(
			-DTDESKTOP_API_ID="${MY_TDESKTOP_API_ID}"
			-DTDESKTOP_API_HASH="${MY_TDESKTOP_API_HASH}"
		)
	else
		# https://github.com/telegramdesktop/tdesktop/blob/dev/snap/snapcraft.yaml
		# Building with snapcraft API credentials by default
		# Custom API credentials can be obtained here:
		# https://github.com/telegramdesktop/tdesktop/blob/dev/docs/api_credentials.md
		# After getting credentials you can export variables:
		#  export MY_TDESKTOP_API_ID="17349""
		#  export MY_TDESKTOP_API_HASH="344583e45741c457fe1862106095a5eb"
		# and restart the build"
		# you can set above variables (without export) in /etc/portage/env/net-im/telegram-desktop
		# portage will use custom variable every build automatically
		mycmakeargs+=(
			-DTDESKTOP_API_ID="611335"
			-DTDESKTOP_API_HASH="d524b414d21f4d37f08684c1df41ac9c"
		)
	fi

	cmake_src_configure
}

src_compile() {
	# The cppgir program causes the gen/gio/_types.hpp file to be updated.
	# Since this program can usually be invoked anywhere in the build process,
	# running it *after* some files depending on the header have been compiled
	# causes Telegram to be linked again during src_install().  This is a slow
	# process (especially with LTO), so we try to avoid it by running all
	# cppgir targets upfront.
	cmake_build $("${CMAKE_BINARY}" --build "${BUILD_DIR}" -t help | sed -n '/^[^/]*_cppgir:/s/:.*//p')
	cmake_build
	cmake_build  # Just in case, should say "no work to do"
}

pkg_postinst() {
	xdg_pkg_postinst
	if ! use X && ! use screencast; then
		ewarn "both the 'X' and 'screencast' USE flags are disabled, screen sharing won't work!"
		ewarn
	fi
	optfeature_header
	optfeature "AVIF, HEIF and JpegXL image support" kde-frameworks/kimageformats:6[avif,heif,jpegxl]
}
