# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop edo java-pkg-2 multiprocessing xdg

# gradle-deps tarball is tied to this gradle version (kotlin-dsl plugin)
GRADLE_PV=9.8.1
# gradle projects to build and install
JABREF_APPS=( jabgui jabkit jabls-cli jabsrv-cli )

VER_ABBRV=49328907c09ce2620dded6ef21f5cf5ab0c4d73b
VER_LOCALES=21a175a1d84cc1792dd73f5a627de004fba5b207
VER_LTWA=880536620bc5c42f48647fb66c87fec181e107d3
VER_STYLES=1b1c4f0b53b95838aeeb568f3cc3922bf60147c4
VER_THEMES=d5bfe73c275af7b76bfef656990141c4b0bd85ec

DESCRIPTION="Graphical Java application for managing BibTeX and biblatex (.bib) databases"
HOMEPAGE="https://www.jabref.org/ https://github.com/JabRef/jabref"
SRC_URI="
	https://github.com/JabRef/jabref/archive/v${PV}.tar.gz -> ${P}.tar.gz
	https://distfiles.gentoo.org/pub/dev/arthurzam@gentoo.org/app-text/${PN}/${P}-gradle-deps.tar.xz
	https://github.com/JabRef/abbrv.jabref.org/archive/${VER_ABBRV}.tar.gz -> ${P}-abbrv.tar.gz
	https://github.com/citation-style-language/locales/archive/${VER_LOCALES}.tar.gz -> ${P}-locales.tar.gz
	https://github.com/JabRef/ltwa/archive/${VER_LTWA}.tar.gz -> ${P}-ltwa.tar.gz
	https://github.com/citation-style-language/styles/archive/${VER_STYLES}.tar.gz -> ${P}-styles.tar.gz
	https://github.com/JabRef/themes.jabref.org/archive/${VER_THEMES}.tar.gz -> ${P}-themes.tar.gz
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

DEPEND="virtual/jdk:25"
RDEPEND=">=virtual/jre-25:*"
BDEPEND="
	dev-java/gradle-bin:${GRADLE_PV}
	dev-java/java-config
"

src_unpack() {
	default
	cp -a "${WORKDIR}"/abbrv.jabref.org-${VER_ABBRV}/. "${S}"/jablib/src/main/abbrv.jabref.org/ || die
	cp -a "${WORKDIR}"/locales-${VER_LOCALES}/. "${S}"/jablib/src/main/resources/csl-locales/ || die
	cp -a "${WORKDIR}"/ltwa-${VER_LTWA}/. "${S}"/jablib/src/main/resources/ltwa/ || die
	cp -a "${WORKDIR}"/styles-${VER_STYLES}/. "${S}"/jablib/src/main/resources/csl-styles/ || die
	cp -a "${WORKDIR}"/themes.jabref.org-${VER_THEMES}/. "${S}"/jabgui/src/main/themes.jabref.org/ || die
}

src_prepare() {
	default # bug #780585
	java-pkg-2_src_prepare

	# dupport any JDK
	sed -i '/vendor = jdkVendor/d' \
		build-logic/src/main/kotlin/org.jabref.gradle.feature.compile.gradle.kts || die
}

src_compile() {
	local -x JAVA_HOME="$(java-config --jdk-home || die)"
	local -x HOME="${T}/home"
	mkdir -p "${HOME}" || die
	local -x JAVA_TOOL_OPTIONS="-Duser.home=${HOME}"
	# JBang is used during build to generate resources
	local -x JBANG_DIR="${WORKDIR}/gradle-deps/jbang"
	local -x JBANG_REPO="${WORKDIR}/gradle-deps/m2"
	einfo "Using JAVA_HOME: ${JAVA_HOME}"

	local GRADLE_ARGS=(
		--offline
		--console=plain
		--no-daemon
		--no-watch-fs
		--no-build-cache
		--no-configuration-cache
		--parallel --max-workers="$(get_makeopts_jobs)"
		--gradle-user-home="${WORKDIR}/gradle-deps"
		--project-cache-dir="${T}/gradle-project-cache"
		-Porg.gradle.java.installations.auto-download=false
		-PprojVersion="${PV}"
		-PprojVersionInfo="${PV}--Gentoo"
		-Ptagbuild=true
	)
	local tasks=( "${JABREF_APPS[@]/#/:}" )
	edo gradle-bin-${GRADLE_PV} "${GRADLE_ARGS[@]}" "${tasks[@]/%/:installDist}"
}

src_install() {
	doicon -s scalable jabgui/src/main/resources/icons/jabref.svg
	domenu "${FILESDIR}"/jabref.desktop
	newbin "${FILESDIR}"/jabref-6.sh JabRef
	local cmd
	for cmd in jabref jabkit jabls jabsrv; do
		dosym JabRef /usr/bin/${cmd}
	done

	local app
	for app in "${JABREF_APPS[@]}"; do
		pushd ${app}/build/install/${app} >/dev/null || die
		insinto /usr/share/${PN}
		doins -r lib
		exeinto /usr/share/${PN}/bin
		doexe bin/${app}
		popd >/dev/null || die
	done
}
