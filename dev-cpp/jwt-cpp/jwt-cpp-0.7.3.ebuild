# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="header only library for creating and validating JSON Web Tokens in C++11"
HOMEPAGE="https://thalhammer.github.io/jwt-cpp/"

if [[ ${PV} == *9999* ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/Thalhammer/jwt-cpp.git"
else
	SRC_URI="https://github.com/Thalhammer/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64 ~x86"
fi
DOXYGEN_AWESOME_CSS_VERSION=v2.4.1
SRC_URI="
	${SRC_URI}
	https://raw.githubusercontent.com/jothepro/doxygen-awesome-css/${DOXYGEN_AWESOME_CSS_VERSION}/doxygen-awesome.css -> ${DOXYGEN_AWESOME_CSS_VERSION}_doxygen-awesome.css
	https://raw.githubusercontent.com/jothepro/doxygen-awesome-css/${DOXYGEN_AWESOME_CSS_VERSION}/doxygen-awesome-sidebar-only.css -> ${DOXYGEN_AWESOME_CSS_VERSION}_doxygen-awesome-sidebar-only.css
"

LICENSE="MIT"
SLOT="0"
IUSE="doc +jsoncons +picojson test"

# reflectcpp-json would also be supported, but dev-cpp/reflect-cpp not packaged yet
# dev-cpp/glaze not in ~x86
DEPEND="
	dev-cpp/nlohmann_json
	dev-libs/boost
	dev-libs/jsoncpp
	dev-libs/openssl
	jsoncons? ( dev-cpp/jsoncons )
	picojson? ( dev-cpp/picojson )
"
RDEPEND="${DEPEND}"
BDEPEND="
	doc? ( app-text/doxygen[dot] )
	test? ( dev-cpp/gtest )
"
REQUIRED_USE="test? ( jsoncons picojson )"
RESTRICT="
	!jsoncons? ( test )
	!picojson? ( test )
	!test? ( test )
"
DOCS=( README.md docs/{faqs,ssl,traits}.md )

src_prepare() {
	# Unbundle dev-cpp/nlohmann_json.
	rm -vrf include/nhlomann || die
	# Unbundle dev-cpp/picojson and fix include paths.
	# See also: https://github.com/Thalhammer/jwt-cpp/issues/213
	rm -vrf include/picojson || die
	find -name '*.h' -type f -print0 | xargs -0 sed -r -e "s:picojson/picojson\.h:picojson.h:g" -i || die
	# Prevent installation of bundled dev-cpp/picojson.
	sed -i -e 's:^\s*install.*picojson/picojson\.h.*$::' CMakeLists.txt || die
	cp "${DISTDIR}"/"${DOXYGEN_AWESOME_CSS_VERSION}"_doxygen-awesome.css \
		docs/doxygen-awesome.css || die
	cp "${DISTDIR}"/"${DOXYGEN_AWESOME_CSS_VERSION}"_doxygen-awesome-sidebar-only.css \
		docs/doxygen-awesome-sidebar-only.css || die
	# Restore compat with dev-cpp/jsoncons >=1.5.0
	# see https://github.com/Thalhammer/jwt-cpp/issues/427
	use jsoncons && (sed -i 's#.*JSONCONS_NO_DEPRECATED##' \
		include/jwt-cpp/traits/danielaparker-jsoncons/traits.h || die)
	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
			-DJWT_EXTERNAL_NLOHMANN_JSON=YES
			-DJWT_DISABLE_PICOJSON="$(usex !picojson)"
			-DJWT_BUILD_DOCS="$(usex doc)"
			# Not useful for now, asks for non-existent CMake module.
			#-DJWT_EXTERNAL_PICOJSON="$(usex picojson)"
			# Examples are not installed and for development only.
			-DJWT_BUILD_EXAMPLES=NO
			-DJWT_BUILD_TESTS="$(usex test)"
			-DJWT_CMAKE_FILES_INSTALL_DIR="${EPREFIX}"/usr/share/cmake
			)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	use doc && cmake_src_compile jwt-docs
}

src_test() {
	local gtest_filter=()

	# some tests not yet compatible with openssl-4, already fixed upstream
	if has_version ">=dev-libs/openssl-4"; then
		gtest_filter+=(
			"OpenSSLErrorTest.ExtractPubkeyFromCert"
			"OpenSSLErrorTest.ExtractPubkeyFromCertErrorCode"
			"OpenSSLErrorTest.ECDSACertificate"
			"OpenSSLErrorTest.EdDSACertificate"
		)
	fi

	local test_args=()
	if [[ ${#gtest_filter[@]} -gt 0 ]]; then
		local IFS=":"
		test_args+=( "--gtest_filter=-${gtest_filter[*]}" )
	fi

	"${BUILD_DIR}"/tests/jwt-cpp-test "${test_args[@]}" || die
}

src_install() {
	cmake_src_install
	use doc && local HTML_DOCS=(./build/html/.)
	einstalldocs
}
