# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

KFMIN=6.31.0
QTMIN=6.11.2
inherit ecm gear.kde.org

DESCRIPTION="Mahjongg library based on Qt/KDE Frameworks"

LICENSE="GPL-2" # TODO: CHECK
SLOT="6"
KEYWORDS="~amd64 ~arm64 ~loong ~riscv ~x86"
IUSE=""

DEPEND="
	>=dev-qt/qtbase-${QTMIN}:6[gui,widgets]
	>=dev-qt/qtsvg-${QTMIN}:6
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-frameworks/kconfigwidgets-${KFMIN}:6
	>=kde-frameworks/ki18n-${KFMIN}:6
	>=kde-frameworks/kwidgetsaddons-${KFMIN}:6
"
RDEPEND="${DEPEND}"
# TODO: 7zip
BDEPEND="app-alternatives/gzip"

src_prepare() {
	# TODO: Avoid automagic qttools[qdoc] dep
	sed -i -e '/include(ECMGenerateQDoc)/d' CMakeLists.txt || die
	sed -i -e '/ecm_generate_qdoc/d' src/CMakeLists.txt || die

	ecm_src_prepare
}
