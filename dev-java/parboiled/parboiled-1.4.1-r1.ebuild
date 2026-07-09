# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

JAVA_PKG_IUSE="doc source test"
JAVA_TESTING_FRAMEWORKS="testng"

inherit java-pkg-2 java-pkg-simple

DESCRIPTION="Elegant parsing in Java and Scala - lightweight, easy-to-use, powerful"
HOMEPAGE="https://github.com/sirthias/parboiled"
SRC_URI="https://github.com/sirthias/parboiled/archive/${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

CP_DEPEND="dev-java/asm:0"

DEPEND="
	${CP_DEPEND}
	>=virtual/jdk-11:*
"

RDEPEND="
	${CP_DEPEND}
	>=virtual/jre-1.8:*
"

JAVADOC_SRC_DIRS=( parboiled-{core,java}/src/main/java )

# Todo: revisit test-failures.
JAVA_TEST_EXCLUDES=(
	org.parboiled.ActionTest
	org.parboiled.ActionVarTest
	org.parboiled.transform.InstructionGroupCreatorTest
	org.parboiled.VarFramingTest
	org.parboiled.transform.RuleMethodRewriterTest
)

JAVA_TEST_GENTOO_CLASSPATH="testng"
JAVA_TEST_RESOURCE_DIRS=( parboiled-core/src/test/resources )
JAVA_TEST_SRC_DIR=( parboiled-{core,java}/src/test/java )

src_prepare() {
	java-pkg-2_src_prepare

	# parboiled-core/src/test/java/CoreTest.java:3: error: package org.scalatestplus.testng does not exist
	# import org.scalatestplus.testng.TestNGWrapperSuite;
	#                                ^
	# parboiled-java/src/test/java/JavaTest.java:3: error: package org.scalatestplus.testng does not exist
	# import org.scalatestplus.testng.TestNGWrapperSuite;
	#                                ^
	# Could be downloaded from, but doesn't help.
	# https://repo1.maven.org/maven2/org/scalatestplus/scalatestplus-testng_2.13/1.0.0-M2/scalatestplus-testng_2.13-1.0.0-M2.jar
	# JAVA_GENTOO_CLASSPATH_EXTRA="${DISTDIR}"/scalatestplus-testng_2.13-1.0.0-M2.jar
	rm parboiled-core/src/test/java/CoreTest.java || die
	rm parboiled-java/src/test/java/JavaTest.java || die
}

src_compile() {
	einfo "Compiling parboiled-core"
	JAVA_JAR_FILENAME="parboiled-core.jar"
	JAVA_SRC_DIR="parboiled-core/src/main/java"
	java-pkg-simple_src_compile
	JAVA_GENTOO_CLASSPATH_EXTRA+=":parboiled-core.jar"
	rm -r target || die

	einfo "Compiling parboiled-java"
	JAVA_JAR_FILENAME="parboiled-java.jar"
	JAVA_SRC_DIR="parboiled-java/src/main/java"
	java-pkg-simple_src_compile
	JAVA_GENTOO_CLASSPATH_EXTRA+=":parboiled-java.jar"
	rm -r target || die

	JAVADOC_CLASSPATH="${JAVA_GENTOO_CLASSPATH}"
	use doc && ejavadoc
}

src_install() {
	JAVA_SRC_DIR=( parboiled-{core,java}/src/main/java/* ) # for the 'source' flag
	java-pkg_dojar parboiled-core.jar
	java-pkg-simple_src_install
}
