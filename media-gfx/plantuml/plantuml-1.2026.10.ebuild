# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

JAVA_PKG_IUSE="doc source test"
JAVA_TESTING_FRAMEWORKS="junit-jupiter"

inherit java-pkg-2 java-pkg-simple junit5 desktop xdg

DESCRIPTION="Draw UML diagrams using a simple and human readable text description"
HOMEPAGE="https://plantuml.com"
SRC_URI="https://github.com/${PN}/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="ant-task"

DEPEND="
	>=virtual/jdk-17:*
	>=dev-java/openpdf-3.0.4:0
	>=dev-java/teavm-0.14.0:0
	ant-task? ( >=dev-java/ant-1.10.18:0 )
	test? (
		>=dev-java/junit-pioneer-2.3.0:2
		>=dev-java/xmlunit-core-2.14.0:0
	)
"

# Min jre 17 because of openpdf.
RDEPEND="
	>=virtual/jre-17:*
	media-gfx/graphviz
	ant-task? ( >=dev-java/ant-1.10.18:0 )
"

PATCHES=(
	"${FILESDIR}"/plantuml-1.2026.10-StringBounderEmbeddedFontTest.patch
	"${FILESDIR}"/plantuml-1.2026.10-BundledSkinTest.patch
)

JAVA_AUTOMATIC_MODULE_NAME="net.sourceforge.plantuml"
JAVA_CLASSPATH_EXTRA="openpdf teavm"
JAVA_MAIN_CLASS="net.sourceforge.plantuml.Run"
JAVA_RESOURCE_DIRS="src/main/resources"
JAVA_SRC_DIR="src/main/java"
JAVA_TEST_GENTOO_CLASSPATH="junit-pioneer-2 xmlunit-core"
JAVA_TEST_RESOURCE_DIRS="src/test/resources"
JAVA_TEST_SRC_DIR="src/test/java"

src_prepare() {
	default # bug #780585
	java-pkg-2_src_prepare

	# using media-gfx/graphviz
	rm -r src/main/resources/net/sourceforge/plantuml/windowsdot/graphviz.dat || die

	if use ant-task; then
		# src/main/java/net/sourceforge/plantuml/ant/readme.md
		JAVA_GENTOO_CLASSPATH+="ant"
	else
		rm src/main/java/net/sourceforge/plantuml/ant/{CheckZip,PlantUml}Task.java || die
	fi
	mv -v src/test/java/net/sourceforge/plantuml/tim/builtin/RandomFun{,c}tionTest.java || die
}

src_test() {
	# Two test-classes needs to run first, otherwise they would fail.
	JAVA_TEST_RUN_ONLY=(
		nonreg.svg.ComponentEdgeLabelOrthoTest
		net.sourceforge.plantuml.picoweb.PicowebTest
	)
	# Skip these two from JAVA_TEST_RUN_LATER

	# Skip RunStatsTest, all 4 of 4 tests fail
	# java.lang.SecurityException: Could not lock User prefs. Lock file access denied.

	# Skip RunTildeIncludeTest, "1 tests started, 1 tests failed"
	# System.getProperty("user.home")
	# * This test checks that the CLI correctly resolves includes written with the
	# * tilde syntax (~/...) so that files located under the user home can be
	# * included from a diagram stored elsewhere.

	local JAVA_TEST_RUN_LATER=$(find src/test/java \
		! -name 'ComponentEdgeLabelOrthoTest.java' \
		! -name 'PicowebTest.java' \
		! -name 'RunStatsTest.java' \
		! -name 'RunTildeIncludeTest.java' \
		-name '*Test.java' -printf '%P\n')
	JAVA_TEST_RUN_LATER="${JAVA_TEST_RUN_LATER//.java}"

	# add the other tests to JAVA_TEST_RUN_ONLY
	JAVA_TEST_RUN_ONLY+=( ${JAVA_TEST_RUN_LATER//\//.} )
	junit5_src_test
}

src_install() {
	java-pkg-simple_src_install
	make_desktop_entry plantuml
}
