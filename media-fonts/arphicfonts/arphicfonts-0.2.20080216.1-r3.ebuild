# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit font xdg-utils

DESCRIPTION="Chinese TrueType Arphic Fonts"
HOMEPAGE="http://www.arphic.com.tw/
	https://www.freedesktop.org/wiki/Software/CJKUnifonts"
SRC_URI="mirror://gnu/non-gnu/chinese-fonts-truetype/gkai00mp.ttf.gz
	mirror://gnu/non-gnu/chinese-fonts-truetype/bkai00mp.ttf.gz
	mirror://gnu/non-gnu/chinese-fonts-truetype/bsmi00lp.ttf.gz
	mirror://gnu/non-gnu/chinese-fonts-truetype/gbsn00lp.ttf.gz
	mirror://ubuntu/pool/main/t/ttf-arphic-uming/ttf-arphic-uming_${PV}.orig.tar.gz
	mirror://ubuntu/pool/main/t/ttf-arphic-ukai/ttf-arphic-ukai_${PV}.orig.tar.gz"
S="${WORKDIR}"

LICENSE="Arphic"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE=""

# No binaries, only fonts
RESTRICT="strip binchecks"

BDEPEND="media-gfx/fontforge"

PATCHES=( "${FILESDIR}"/${P}-fontconfig.patch )

FONT_CONF=(
	ukai/25-ttf-arphic-ukai-render.conf
	ukai/35-ttf-arphic-ukai-aliases.conf
	ukai/41-ttf-arphic-ukai.conf
	ukai/75-ttf-arphic-ukai-select.conf
	ukai/90-ttf-arphic-ukai-embolden.conf
	uming/25-ttf-arphic-uming-bitmaps.conf
	uming/25-ttf-arphic-uming-render.conf
	uming/35-ttf-arphic-uming-aliases.conf
	uming/41-ttf-arphic-uming.conf
	uming/64-ttf-arphic-uming.conf
	uming/90-ttf-arphic-uming-embolden.conf
)
FONT_SUFFIX="ttc ttf"

# ensure that we don't overwrite one font's docs with another's
src_unpack() {
	unpack {gk,bk}ai00mp.ttf.gz {bsmi,gbsn}00lp.ttf.gz

	do_unpack() {
		mkdir ${1} || die
		pushd ${1} > /dev/null || die
			unpack ttf-arphic-${1}_${PV}.orig.tar.gz
		popd > /dev/null || die
		mv ${1}/${1}.ttc . || die
	}
	do_unpack ukai
	do_unpack uming
}

src_prepare() {
	default

	# ----- START fix 02C8 ----
	# Fix spacing for unicode 02C8 glyph (vert line)
	# bug https://bugs.gentoo.org/300863
	#
	# UMING TTC
	# update width in hmtx table: 1024 -> 512 (0x0400 -> 0x0200)
	printf '\x02' | dd of=uming.ttc bs=1 seek=$((0x0131ea0d)) conv=notrunc || die

	# adjust hmtx table checksum for each font (0x06ffee08 -> 0x04ffee08)
	# only first byte needs changed
	printf '\x04' | dd of=uming.ttc bs=1 seek=$((0x010c)) conv=notrunc || die
	printf '\x04' | dd of=uming.ttc bs=1 seek=$((0x0268)) conv=notrunc || die
	printf '\x04' | dd of=uming.ttc bs=1 seek=$((0x03c4)) conv=notrunc || die
	printf '\x04' | dd of=uming.ttc bs=1 seek=$((0x0520)) conv=notrunc || die

	# UKAI TTC (same as above but different seek and checksum
	# update width in hmtx table: 1024 -> 512 (0x0400 -> 0x0200)
	printf '\x02' | dd of=ukai.ttc bs=1 seek=$((0x00f779f0)) conv=notrunc || die

	# adjust hmtx table checksum for each font (0xcaeb441a -> 0xc8eb441a)
	printf '\xc8' | dd of=ukai.ttc bs=1 seek=$((0x00dc)) conv=notrunc || die
	printf '\xc8' | dd of=ukai.ttc bs=1 seek=$((0x0208)) conv=notrunc || die
	printf '\xc8' | dd of=ukai.ttc bs=1 seek=$((0x0334)) conv=notrunc || die
	printf '\xc8' | dd of=ukai.ttc bs=1 seek=$((0x0460)) conv=notrunc || die
	# ----- END fix 02C8 ----

	xdg_environment_reset
	fontforge -script "${FILESDIR}"/${P}.pe b*.ttf || die
}

src_install() {
	font_src_install

	do_doc() {
		for doc in FONTLOG KNOWN_ISSUES TODO README README.Bitmap NEWS CONTRIBUTERS
		do
			[[ -f ${1}/${doc} ]] && newdoc ${1}/${doc} ${1}.${doc}
		done
	}
	do_doc ukai
	do_doc uming
}
