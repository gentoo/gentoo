# Copyright 2024-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

CRATES="
"
RUST_MIN_VER=1.93.0

inherit cargo meson python-any-r1 rust-toolchain toolchain-funcs

MY_PV=${PV/_/.}
MY_P=glycin-${MY_PV}
TEST_IMAGE_COMMIT=75c95e4fe35d6d328a91f73d9225db9ee9e588d0

DESCRIPTION="Loaders for glycin clients (glycin crate or libglycin)"
HOMEPAGE="https://gitlab.gnome.org/GNOME/glycin/"
# upstream release tarballs are useless, as upstream is deliberately
# stripping glycin crate from them
SRC_URI="
	https://gitlab.gnome.org/GNOME/glycin/-/archive/${MY_PV}/${MY_P}.tar.bz2
	https://github.com/gentoo-crate-dist/glycin/releases/download/${MY_PV}/${MY_P}-crates.tar.xz
	test? (
		https://gitlab.gnome.org/sophie-h/test-images/-/archive/${TEST_IMAGE_COMMIT}/test-images-${TEST_IMAGE_COMMIT}.tar.bz2
			-> glycin-test-images-${TEST_IMAGE_COMMIT}.tar.bz2
	)
"
S=${WORKDIR}/${MY_P}

LICENSE="|| ( LGPL-2.1+ MPL-2.0 )"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD GPL-3+ IJG ISC
	LGPL-3+ MIT Unicode-3.0
	|| ( LGPL-2.1+ MPL-2.0 )
"
SLOT="2"
if [[ ${PV} != *_[ab]* ]]; then
	KEYWORDS="amd64 ~arm arm64 ~riscv x86"
fi
IUSE="heif jpegxl svg test"
RESTRICT="!test? ( test )"

RDEPEND="
	!>=media-libs/glycin-loaders-2:0
	>=dev-libs/glib-2.68.0:2
	>=sys-libs/libseccomp-2.5.0
	heif? ( >=media-libs/libheif-1.17.0:= )
	jpegxl? ( >=media-libs/libjxl-0.11.1:= )
	svg? (
		>=gnome-base/librsvg-2.52.0:2
		>=x11-libs/cairo-1.17.0
	)
"
DEPEND="
	${RDEPEND}
	test? (
		>=gui-libs/gtk-4.16.0:4
		>=media-libs/lcms-2.14:2
	)
"
BDEPEND="
	test? (
		${PYTHON_DEPS}
		sys-apps/bubblewrap
		sys-apps/dbus
	)
"

QA_FLAGS_IGNORED="usr/libexec/glycin-loaders/.*"

pkg_setup() {
	rust_pkg_setup

	# build-aux/setup-integration-test.py
	use test && python-any-r1_pkg_setup
}

src_unpack() {
	cargo_src_unpack

	if use test; then
		mv "test-images-${TEST_IMAGE_COMMIT}"/* \
			"${S}/tests/test-images/" || die
	fi
}

src_configure() {
	local formats=(
		$(usev heif glycin-heif)
		$(usev jpegxl glycin-jxl)
		$(usev svg glycin-svg)
		glycin-image-rs
		glycin-raw
	)
	local formats_s=${formats[*]}
	local skip_tests=(
			$(usev !heif "heic avif")
			$(usev !jpegxl jxl)
			$(usev !svg "svg svgz")
	)
	local skip_tests_s=${skip_tests[*]}
	local emesonargs=(
		-Dprofile=$(usex debug dev release)
		-Dglycin-loaders=true
		-Dloaders="${formats_s// /,}"
		-Dtest_skip_ext="${skip_tests_s// /,}"
		-Dtests=$(usex test true false)
		-Dlibglycin=false
		-Dlibglycin-gtk4=false
		-Dglycin-thumbnailer=false
	)

	if tc-is-cross-compiler; then
		# the build system passes the target to cargo from this property
		local cross_file="${T}"/meson.${CHOST}.${ABI}.ini.local
		cat >> ${cross_file} <<-EOF || die
			[properties]
			rust_target='$(rust_abi)'
		EOF
		emesonargs+=( --cross-file "${cross_file}" )
	fi

	meson_src_configure
	ln -s "${CARGO_HOME}" "${BUILD_DIR}/cargo-home" || die
}

src_compile() {
	cargo_env meson_src_compile
}

src_test() {
	# tests write to /proc/*/uid_map
	# apparently, "addpredict /" in Portage breaks it
	local -x SANDBOX_ON=0
	cargo_env meson_src_test
}

src_install() {
	cargo_env meson_src_install
}
