# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit xdg

# See https://wiki.freepascal.org/Lazarus_3.0_fixes_branch for notes and
# changes in FPCVER. It *does* change between minor versions of lazarus.
FPCVER="3.2.2"

DESCRIPTION="feature rich visual programming environment emulating Delphi"
HOMEPAGE="https://www.lazarus-ide.org/"
SRC_URI="https://downloads.sourceforge.net/project/lazarus/${PN^}%20Zip%20_%20GZip/${PN^}%20${PV}/${P}-0.tar.gz"
SRC_URI+=" https://dev.gentoo.org/~sam/distfiles/${CATEGORY}/${PN}/${PN}-3.0-makefile.patch.xz"
S="${WORKDIR}/${PN}"

LICENSE="GPL-2 LGPL-2.1-with-linking-exception"
SLOT="0/3.0" # Note: Slotting Lazarus needs slotting fpc, see DEPEND.
KEYWORDS="~amd64 ~x86"
IUSE="extras gui qt6"

# Pascal ignores CFLAGS and does its own stripping. Nothing else can be done about it.
QA_FLAGS_IGNORED="
	usr/share/lazarus/startlazarus
	usr/share/lazarus/lazarus
	usr/share/lazarus/tools/lazres
	usr/share/lazarus/tools/lrstolfm
	usr/share/lazarus/tools/updatepofiles
	usr/share/lazarus/tools/svn2revisioninc
	usr/share/lazarus/lazbuild
	usr/share/lazarus/components/chmhelp/lhelp/lhelp
"
QA_PRESTRIPPED="${QA_FLAGS_IGNORED}"

DEPEND="
	>=dev-lang/fpc-${FPCVER}[source]
	>=sys-devel/binutils-2.19.1-r1:=
	gui? (
		!qt6? (
			app-accessibility/at-spi2-core:2
			dev-libs/glib:2[introspection]
			media-libs/harfbuzz:=[introspection]
			x11-libs/cairo[X]
			x11-libs/gdk-pixbuf:2
			x11-libs/gtk+:3[X]
			x11-libs/pango
		)
		qt6? (
			dev-libs/libqt6pas:0/4.8
			x11-libs/libX11
		)
	)
"
RDEPEND="${DEPEND}"

RESTRICT="strip" #269221

PATCHES=(
	"${WORKDIR}"/${PN}-3.0-makefile.patch
)

src_prepare() {
	default
	# Use default configuration (minus stripping) unless specifically requested otherwise
	if ! test ${PPC_CONFIG_PATH+set} ; then
		local FPCVER=$(fpc -iV)
		export PPC_CONFIG_PATH="${WORKDIR}"
		sed -e 's/^FPBIN=/#&/' /usr/lib/fpc/${FPCVER}/samplecfg |
			sh -s /usr/lib/fpc/${FPCVER} "${PPC_CONFIG_PATH}" || die
		# fix linker #785709
		echo "-XP${CHOST}-" >> "${PPC_CONFIG_PATH}"/fpc.cfg || die
	fi

	# do not try to install lazarus and startlazarus with gui disabled
	if ! use gui; then
		sed -e '/lazarus$(SRCEXEEXT)/d' -i Makefile || die
	fi
}

src_compile() {
	if use gui ; then
		emake -j1 LCL_PLATFORM=$(usex qt6 qt6 gtk3) all $(usev extras "bigide lhelp")
	else
		emake -j1 LCL_PLATFORM=nogui lazbuild
	fi
}

src_install() {
	# override COMPRESSED_FILES for manpages
	emake COMPRESSED_FILES="\$(SRC_FILES)" PREFIX="${ED}/usr" install

	exeinto /usr/share/lazarus/
	doexe "${S}"/lazbuild

	find "${D}" -type d \( -name '*.app' -o -name 'install' \) -exec rm -rf '{}' + || die
	find "${D}" -type f \( -iname 'COPYING*' -o -name '*.gitignore' -o -name '*.compiled' \) -delete || die
}
