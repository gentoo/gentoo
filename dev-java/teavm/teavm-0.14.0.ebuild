# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

JAVA_PKG_IUSE="doc source"

inherit java-pkg-2 java-pkg-simple

DESCRIPTION="Compiles Java bytecode to JavaScript, Webassembly and C"
HOMEPAGE="https://teavm.org"
SRC_URI="https://github.com/konsoletyper/teavm/archive/${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${P}"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"

DEPEND=">=virtual/jdk-11:*"
RDEPEND=">=virtual/jre-11:*"

JAVADOC_SRC_DIRS=( {interop/core,jso/apis,jso/core}/src/main/java )

src_compile() {
	find interop/core jso/apis jso/core -type f -name '*.java' \
		> sources.lst || die
	ejavac -d intermediate @sources.lst
	jar cf teavm-interop.jar -C intermediate org/teavm/interop || die

	JAVA_GENTOO_CLASSPATH_EXTRA="intermediate"

	JAVA_AUTOMATIC_MODULE_NAME="org.teavm.jso"
	JAVA_JAR_FILENAME="teavm-jso.jar"
	JAVA_SRC_DIR=( jso/core -path '*/jso/JS*.java' )
	java-pkg-simple_src_compile
	rm -r target || die

	JAVA_AUTOMATIC_MODULE_NAME="org.teavm.jso.apis"
	JAVA_JAR_FILENAME="teavm-jso-apis.jar"
	JAVA_SRC_DIR=( jso/apis -path '*/**/*.java' )
	java-pkg-simple_src_compile
	rm -r target || die

	use doc && ejavadoc
}

src_install() {
	JAVA_SRC_DIR=( {{interop,jso}/core,jso/apis}/src/main/java )
	java-pkg-simple_src_install # installs teavm-jso-apis.jar
	java-pkg_dojar teavm-{interop,jso}.jar
}
