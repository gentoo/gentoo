# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

JAVA_PKG_IUSE="doc source"

inherit cmake java-pkg-2 java-pkg-simple

DESCRIPTION="JNI bindings for Zstd native library"
HOMEPAGE="https://github.com/luben/zstd-jni"
SRC_URI="https://github.com/luben/zstd-jni/archive/v$(ver_rs 3 -).tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/zstd-jni-$(ver_rs 3 -)"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~ppc64"

DEPEND="
	>=dev-java/jetbrains-annotations-26.1.0:0
	>=virtual/jdk-25:*
"

RDEPEND=">=virtual/jre-1.8:*"

PATCHES=(
	"${FILESDIR}"/zstd-jni-1.5.7.6-cmake_minimum_required.patch
	"${FILESDIR}"/zstd-jni-1.6.0.1-gentoo.patch
)

JAVA_CLASSPATH_EXTRA="jetbrains-annotations"
JAVA_INTERMEDIATE_JAR_NAME="com.github.luben.zstd_jni"
JAVA_RELEASE_SRC_DIRS=(
	["9"]="src/main/java9"
	["22"]="src/main/java22"
)
JAVA_RESOURCE_DIRS="resources"
JAVA_SRC_DIR="src/main/java"

src_prepare() {
	cmake_src_prepare
	# https://github.com/luben/zstd-jni/blob/c1.5.2-5/build.gradle#L66
	cat > src/main/java/com/github/luben/zstd/util/ZstdVersion.java <<-EOF || die
		package com.github.luben.zstd.util;

		public class ZstdVersion
		{
			public static final String VERSION = "$(ver_rs 3 -)";
		}
	EOF

	mkdir -p resources/META-INF || die
	echo "Implementation-Version: $(ver_rs 3 -)" \
		> resources/META-INF/MANIFEST.MF || die

	# We have to use a hardcoded 'module-info.java' because the
	# command 'jdeps --generate-module-info' seems not to respect '_' in
	# 'com.github.luben.zstd_jni' but writes to 'com.github.luben.zstd.jni'
	mkdir -p src/main/java9 || die
	cat <<- MODULE-INFO > src/main/java9/module-info.java || die "MODULE-INFO"
		module com.github.luben.zstd_jni {
			requires java.base;
			exports com.github.luben.zstd;
			exports com.github.luben.zstd.util;
		}
	MODULE-INFO
}

src_configure() {
	local mycmakeargs=(
		-DJAVA_HOME="$(java-config -g JAVA_HOME)"
		# Resolve bug #776910
		# Reference: https://stackoverflow.com/a/51764145
		-DJAVA_AWT_LIBRARY="NotNeeded"
	)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	java-pkg-simple_src_compile

	# Upstream has 'module-info.class' in the root of the jar.
	# For multi-release jars, java-pkg-simple.eclass does not
	# suport this. So we move it there manually.
	mv target/classes/{META-INF/versions/9/,}module-info.class || die
	rmdir target/classes/META-INF/versions/9 || die
	echo 'Multi-Release: true' >> target/classes/META-INF/MANIFEST.MF || die "add true"
	jar cfm zstd-jni.jar target/classes/META-INF/MANIFEST.MF -C target/classes . || die
}

src_install() {
	java-pkg_doso "${BUILD_DIR}/libzstd-jni-$(ver_rs 3 -).so"
	java-pkg-simple_src_install
}
