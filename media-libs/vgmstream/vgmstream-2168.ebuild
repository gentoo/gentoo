# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Library for playback of various streamed audio formats used in video games"
HOMEPAGE="https://vgmstream.org/"
SRC_URI="https://github.com/vgmstream/vgmstream/archive/r${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-r${PV}"

# see history of COPYING for some libs (e.g libacm)
LICENSE="ISC"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~ppc64 ~x86"
IUSE="audacious ffmpeg mpg123 player speex vorbis"

DEPEND="
	audacious? (
		dev-libs/glib:2
		media-sound/audacious
	)
	ffmpeg? ( media-video/ffmpeg:= )
	mpg123? ( media-sound/mpg123-base )
	player? ( media-libs/libao )
	vorbis? ( media-libs/libvorbis )
	speex? ( media-libs/speex )
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

PATCHES=(
	"${FILESDIR}"/${PN}-2168-rm_relic.patch

	# merged
	"${FILESDIR}"/${P}-audacious.patch
	"${FILESDIR}"/${P}-shared.patch
)

src_prepare() {
	# remove code based on licensed work in relic_mixfft.c
	# maybe it could be replaced by free implementation of fft
	rm \
		src/coding/libs/relic_lib.{c,h} \
		src/coding/libs/relic_mixfft.c \
		src/coding/relic_decoder.c \
		src/meta/{fda,wxh_wxd,bnk_relic}.c \
		|| die

	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DBUILD_AUDACIOUS=$(usex audacious)
		-DBUILD_CLI=ON
		-DBUILD_V123=$(usex player)
		-DUSE_CELT=OFF # .fsb files
		-DUSE_FFMPEG=$(usex ffmpeg)
		-DUSE_G719=OFF # some Namco files, license to check
		-DUSE_G7221=OFF # some Namco files, license to check
		-DUSE_MPEG=$(usex mpg123)
		-DUSE_VORBIS=$(usex vorbis)
		-DUSE_SPEEX=$(usex speex)
		-DVGMSTREAM_VERSION=r${PV}
	)
	cmake_src_configure
}

src_test() {
	# see doc/TXTH.md
	cat > "${T}"/test.pcm.txth <<-_EOF_ || die
		codec = PCM16LE
		channels = 1
		sample_rate = 8000
		num_samples = data_size
	_EOF_
	printf '\x00\x50\x00\x50\x00\x50\x00\xb0%.0s' {1..2000} > "${T}"/test.pcm || die
	# basic runtime tests
	"${BUILD_DIR}"/cli/vgmstream-cli -o "${T}"/test.wav "${T}"/test.pcm || die
	"${BUILD_DIR}"/cli/vgmstream-cli -m "${T}"/test.wav || die
}

src_install() {
	cmake_src_install
	dodoc doc/*.md
}
