# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

JAVA_PKG_IUSE="doc source test"
JAVA_TESTING_FRAMEWORKS="junit-jupiter"

inherit java-pkg-2 java-pkg-simple junit5

DESCRIPTION="Templating engine for Java"
HOMEPAGE="https://pebbletemplates.io"
SRC_URI="https://github.com/PebbleTemplates/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}/${PN}"

LICENSE="BSD"
SLOT="0" # namespace is not compatible with ~net-p2p/freenet-0.7.5_p1507
KEYWORDS="~amd64 ~arm64"

CP_DEPEND="
	dev-java/caffeine:0
	dev-java/jakarta-servlet-api:6
	dev-java/javax-servlet-api:2.5
	dev-java/slf4j-api:0
	dev-java/unbescape:0
"
DEPEND="
	${CP_DEPEND}
	>=virtual/jdk-1.8:*
	test? (
		>=dev-java/assertj-core-3.27.7:0
	)
"
RDEPEND="
	${CP_DEPEND}
	>=virtual/jre-1.8:*
"

JAVA_AUTOMATIC_MODULE_NAME="io.pebbletemplates"
JAVA_SRC_DIR="src/main/java"
JAVA_TEST_GENTOO_CLASSPATH="assertj-core"
JAVA_TEST_RESOURCE_DIRS="src/test/resources"
JAVA_TEST_SRC_DIR="src/test/java"
