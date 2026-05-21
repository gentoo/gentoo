# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

JAVA_PKG_IUSE="doc source test"
JAVA_TESTING_FRAMEWORKS="junit-jupiter"

inherit java-pkg-2 java-pkg-simple junit5

DESCRIPTION="Open source Java library for PDF files"
HOMEPAGE="https://github.com/LibrePDF/OpenPDF"
SRC_URI="https://github.com/LibrePDF/OpenPDF/archive/${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/OpenPDF-${PV}/openpdf-core"

LICENSE="|| ( MPL-2.0 LGPL-2.1+ )"
SLOT="0"
KEYWORDS="~amd64"

CP_DEPEND=""

DEPEND="
	${CP_DEPEND}
	>=virtual/jdk-17:*
	>=dev-java/fop-2.11:0
	>=dev-java/bcpkix-1.84:0
	>=dev-java/bcprov-1.84:0
	>=dev-java/icu4j-78.3:11
	>=dev-java/objenesis-3.4:0
	test? (
		>=dev-java/asm-9.10.1:0
		>=dev-java/assertj-core-3.27.6:0
		>=dev-java/mockito-5.21.0:0
	)
"

# src/main/java/org/openpdf/text/pdf/GlyphLayoutFontManager.java:253:
# error: switch expressions are not supported in -source 11
#         return switch (fontCaching) {
#                ^
RDEPEND="
	${CP_DEPEND}
	>=virtual/jre-17:*
"

JAVA_CLASSPATH_EXTRA="asm bcpkix bcprov fop icu4j-11 objenesis"
JAVA_RESOURCE_DIRS=( src/main/resources{,-filtered} )
JAVA_SRC_DIR="src/main/java"

# org.junit.platform.commons.JUnitException: TestEngine with ID 'junit-jupiter' failed to discover tests
# Caused by: org.junit.platform.commons.JUnitException:
# ClassSelector [className = 'org.openpdf.text.Pdf20FeatureTests', classLoader = null] resolution failed
JAVA_TEST_EXCLUDES=( org.openpdf.text.Pdf20FeatureTests )
JAVA_TEST_GENTOO_CLASSPATH="assertj-core junit-5 mockito"
JAVA_TEST_RESOURCE_DIRS="src/test/resources"

# PDFValidationTest depends on verapdf which is not presently packaged.
JAVA_TEST_SRC_DIR=( src/test/java ! -name 'PDFValidationTest.java' )

src_prepare() {
	java-pkg-2_src_prepare
	sed -i "s:\${project.version}:${PV}:g" \
		src/main/resources-filtered/org/openpdf/text/version.properties || die
}
