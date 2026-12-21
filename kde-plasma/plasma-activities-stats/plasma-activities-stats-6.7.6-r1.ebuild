# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ECM_QTHELP="true"
ECM_TEST="true"
KFMIN=6.26.0
QTMIN=6.11.2
inherit ecm plasma.kde.org

DESCRIPTION="Library for accessing usage data collected by the activities system"

LICENSE="LGPL-2+"
SLOT="6"
KEYWORDS="amd64 arm64 ~ppc64 ~riscv ~x86"
IUSE=""

RDEPEND="
	>=dev-qt/qtbase-${QTMIN}:6[dbus,sql]
	>=kde-frameworks/kconfig-${KFMIN}:6
	>=kde-plasma/plasma-activities-${KDE_CATV}:6=
"
DEPEND="${RDEPEND}
	test? (
		dev-libs/boost
		>=kde-frameworks/kcoreaddons-${KFMIN}:6
		kde-plasma/kactivitymanagerd:6
	)
"

CMAKE_SKIP_TESTS=(
	PlasmaActivitiesStatsTest # permission denied; bug 970321
)
