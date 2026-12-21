# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake udev xdg

DESCRIPTION="Advanced Digital DJ tool based on Qt"
HOMEPAGE="https://mixxx.org/"
if [[ ${PV} == *9999 ]] ; then
	inherit git-r3
	if [[ ${PV} == ?.?.9999 ]] ; then
		EGIT_BRANCH=${PV%.9999}
	fi
	EGIT_REPO_URI="https://github.com/mixxxdj/${PN}.git"
else
	SRC_URI="https://github.com/mixxxdj/${PN}/archive/${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64 ~arm64 ~x86"
fi

# Licenses for bundled-libs, see installed PACK_LICENSE
# BSD: qm-dsp
# GPL-2+: qm-dsp
# GPL-3: xwax
# GPL-3+: reverb
# LGPL-2+: libshout-jdc
# LGPL-2.1+: fidlib mp3guessenc replaygain
# MIT: kaitai portaudio rigtorp
# || ( EPL-2.0 MPL-2.0 LGPL-3 ): rekordbox
LICENSE="GPL-2+ BSD GPL-3 GPL-3+ LGPL-2+ LGPL-2.1+ MIT || ( EPL-2.0 MPL-2.0 LGPL-3 )"
SLOT="0"
IUSE="aac alsa benchmark experimental ffmpeg gles2-only keyfinder lv2 midi modplug mp3 mp4 opus"
IUSE+=" pipewire qtkeychain rubberband shout test upower wavpack +X"
REQUIRED_USE="
	benchmark? ( test )
	qtkeychain? ( shout )
	test? ( aac ffmpeg midi mp3 opus rubberband )
"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-db/sqlite:3
	dev-cpp/abseil-cpp:=
	>=dev-libs/hidapi-0.14.0
	dev-libs/protobuf:=
	dev-qt/qt5compat:6
	>=dev-qt/qtbase-6.10:6[concurrent,dbus,gles2-only=,gui,icu,network,opengl,sql,sqlite,ssl,widgets,xml,X?]
	dev-qt/qtdeclarative:6
	dev-qt/qtshadertools:6
	dev-qt/qtsvg:6
	media-libs/chromaprint:=
	media-libs/flac:=
	media-libs/libebur128:=
	media-libs/libglvnd[X?]
	media-libs/libogg
	media-libs/libsndfile
	media-libs/libsoundtouch:=
	media-libs/libvorbis
	media-libs/portaudio[alsa?]
	media-libs/taglib:=
	media-sound/lame
	virtual/libusb:1
	virtual/udev
	aac? (
		media-libs/faad2
		media-libs/libmp4v2
	)
	benchmark? (
		dev-cpp/benchmark:=
		dev-cpp/gtest:=
		dev-util/google-perftools:=
	)
	experimental? (
		dev-qt/qt5compat:6[qml]
		dev-qt/qtmultimedia:6[qml]
	)
	ffmpeg? ( media-video/ffmpeg:= )
	keyfinder? ( media-libs/libkeyfinder )
	lv2? ( media-libs/lilv )
	midi? ( media-libs/portmidi )
	modplug? ( media-libs/libmodplug )
	mp3? (
		media-libs/libid3tag:=
		media-libs/libmad
	)
	mp4? ( media-libs/libmp4v2 )
	opus? (
		media-libs/opus
		media-libs/opusfile
	)
	pipewire? ( media-video/pipewire:= )
	qtkeychain? ( >=dev-libs/qtkeychain-0.14.2:=[qt6(+)] )
	rubberband? ( media-libs/rubberband:= )
	shout? ( dev-libs/openssl:= )
	upower? (
		dev-libs/glib:2
		sys-power/upower:=
	)
	wavpack? ( media-sound/wavpack )
	X? ( x11-libs/libX11 )
"
DEPEND="
	${RDEPEND}
	dev-cpp/gtest
	dev-cpp/ms-gsl
"
BDEPEND="virtual/pkgconfig"

CMAKE_SKIP_TESTS=(
	# need HID controller
	LegacyControllerMappingValidationTest.HidMappingsValid
	# randomly fails
	# https://github.com/mixxxdj/mixxx/issues/12554
	EngineBufferE2ETest
)

src_prepare() {
	cmake_src_prepare

	# Always prefer xcb if available
	# see https://github.com/mixxxdj/mixxx/wiki/Troubleshooting#mixxx-on-wayland
	if use X; then
		sed -e '/Exec=.*/s@mixxx@mixxx -platform xcb@g' \
			-i res/linux/org.mixxx.Mixxx.desktop || die
	fi
}

src_configure() {
	local mycmakeargs=(
		-DBATTERY="$(usex upower)"
		-DBROADCAST="$(usex shout)"
		-DBUILD_SHARED_LIBS=ON
		-DBUILD_TESTING="$(usex test)"
		-DBUILD_BENCH="$(usex benchmark)"
		# prevent duplicate call
		-DCCACHE_SUPPORT=OFF
		-DCMAKE_DISABLE_FIND_PACKAGE_X11=$(usex !X)
		-DENGINEPRIME=OFF
		-DFAAD="$(usex aac)"
		-DFFMPEG="$(usex ffmpeg)"
		-DGPERFTOOLS="$(usex benchmark)"
		-DGPERFTOOLSPROFILER="$(usex benchmark)"
		-DHID=ON
		-DINSTALL_USER_UDEV_RULES=OFF
		-DKEYFINDER="$(usex keyfinder)"
		-DLILV="$(usex lv2)"
		-DMAD="$(usex mp3)"
		-DMODPLUG="$(usex modplug)"
		-DOPTIMIZE=OFF
		-DOPUS="$(usex opus)"
		-DPIPEWIRE="$(usex pipewire)"
		-DPORTMIDI="$(usex midi)"
		-DQGLES2="$(usex gles2-only)"
		# new QML-UI, experimental
		-DQML=$(usex experimental)
		-DQTKEYCHAIN="$(usex qtkeychain)"
		-DRUBBERBAND="$(usex rubberband)"
		-DVINYLCONTROL=ON
		-DWAVPACK="$(usex wavpack)"

		# Handle PA_USE_ALSA for PaAlsa_EnableRealtimeScheduling
		# See cmake/modules/FindPortAudio.cmake
		$(usev !alsa -DPortAudio_ALSA_H=)

		# respect userflags for linker
		-DLLD_SUPPORT=OFF
		-DMOLD_SUPPORT=OFF
	)

	# Define GIT_COMMIT_DATE to prevent gitinfo.h from being regenerated
	# with a different timestamp during installation, triggering a relink
	[[ ${PV} == *9999 ]] || mycmakeargs+=( -DGIT_COMMIT_DATE="$(date -u +"%Y-%m-%dT%H:%M:%S+00:00")" )

	cmake_src_configure
}

src_install() {
	cmake_src_install
	use benchmark && dobin "${BUILD_DIR}"/mixxx-test
	udev_newrules "${S}"/res/linux/mixxx-usb-uaccess.rules 69-mixxx-usb-uaccess.rules
}

pkg_postinst() {
	xdg_pkg_postinst
	udev_reload

	elog "Manuals are no longer part of the package."
	elog "Please refer to https://downloads.mixxx.org/manual/ for up-to-date manuals."
	if use benchmark; then
		elog ""
		elog "Launch benchmark : ${EROOT}/usr/bin/mixxx-test --benchmark"
		elog "Launch Unittests : ${EROOT}/usr/bin/mixxx-test"
		elog "Some test suites may not be available without source files."
	fi
	if use pipewire; then
		ewarn "PipeWire support is only available in the developer mode: mixxx --developer"
	fi

	if ! use X; then
		elog "The Qt Wayland backend may cause graphical performance issues. Consider enabling X as a workaround."
	fi
}

pkg_postrm() {
	xdg_pkg_postrm
	udev_reload
}
