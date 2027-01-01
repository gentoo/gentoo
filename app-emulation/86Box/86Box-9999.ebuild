# Copyright 1999-2027 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

EGIT_REPO_URI="https://github.com/86Box/86Box"

inherit cmake desktop flag-o-matic git-r3 xdg-utils

DESCRIPTION="Emulator of x86-based machines based on PCem"
HOMEPAGE="https://github.com/86Box/86Box"

LICENSE="GPL-2+"
SLOT="0"
IUSE="discord experimental +fluidsynth +munt +qt6 test +threads vde vnc"
RESTRICT="!test? ( test )"

DEPEND="
	app-arch/libarchive:=
	app-arch/zstd:=
	dev-libs/libevdev
	dev-libs/libserialport
	media-libs/freetype
	media-libs/libpng:=
	media-libs/libsdl3
	media-libs/libsndfile
	media-libs/openal
	media-libs/rtmidi:=
	net-libs/libslirp
	virtual/zlib:=
	experimental? ( dev-util/vulkan-headers )
	fluidsynth? ( media-sound/fluidsynth:= )
	munt? ( media-libs/munt-mt32emu )
	qt6? (
		dev-libs/wayland
		dev-qt/qtbase:6=[gui,network,opengl,widgets]
		x11-libs/libX11
		x11-libs/libXi
		x11-libs/libxkbcommon
	)
	vnc? ( net-libs/libvncserver )
"
RDEPEND="
	${DEPEND}
	qt6? ( dev-qt/qttranslations:6 )
"
BDEPEND="
	virtual/pkgconfig
	qt6? ( kde-frameworks/extra-cmake-modules )
	test? ( dev-cpp/gtest )
	vde? ( net-misc/vde )
"

src_configure() {
	# LTO needs to be filtered
	# See https://bugs.gentoo.org/854507
	filter-lto
	append-flags -fno-strict-aliasing

	local mycmakeargs=(
		-DBUILD_TESTING="$(usex test)"
		-DCPPTHREADS="$(usex threads)"
		-DDEV_BRANCH="$(usex experimental)"
		-DDISCORD="$(usex discord)"
		-DDYNAREC="ON"
		-DENABLE_MODEM_ADVANCED_CONFIG="ON"
		-DENABLE_MODEM_IPV6="ON"
		-DENABLE_VSERVER_FTP="$(usex vde)"
		-DENABLE_VSERVER_IPX="$(usex vde)"
		-DENABLE_VSERVER_NETBEUI="$(usex vde)"
		-DENABLE_VSERVER_PPTP="$(usex vde)"
		-DENABLE_VSERVER_RARP="$(usex vde)"
		-DENABLE_VSERVER_SMB="$(usex vde)"
		-DENABLE_VSERVER_WINS="$(usex vde)"
		-DFLUIDSYNTH="$(usex fluidsynth)"
		-DHAS_VDE="$(usex vde "${EPREFIX}/usr/$(get_libdir)/libvdeplug.so" "HAS_VDE-NOTFOUND")"
		-DMINITRACE="OFF"
		-DMUNT="$(usex munt)"
		-DMUNT_EXTERNAL="$(usex munt)"
		-DPREFER_STATIC="OFF"
		-DQT="$(usex qt6)"
		-DRELEASE="ON"
		-DRTMIDI="ON"
		$(usex qt6 '-DUSE_QT6=ON' '')
		-DSDL_UI="$(usex !qt6)"
		-DVNC="$(usex vnc)"
	)

	cmake_src_configure
}

src_install() {
	cmake_src_install

	domenu src/unix/assets/net.86box.86Box.desktop
	for iconsize in 48 64 72 128 256; do
		doicon -s $iconsize src/unix/assets/${iconsize}x${iconsize}/net.86box.86Box.png
	done
}

pkg_postinst() {
	xdg_desktop_database_update
	xdg_icon_cache_update

	elog "In order to use 86Box, you will need some roms for various emulated systems."
	elog "See https://github.com/86Box/roms for more information."
}

pkg_postrm() {
	xdg_desktop_database_update
	xdg_icon_cache_update
}
