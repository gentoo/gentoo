# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.88.0"

CRATES="
	${PN}@${PV}
	aho-corasick@1.1.5
	arrayvec@0.7.9
	autocfg@1.5.2
	bindgen@0.73.2
	bitflags@2.13.2
	boring-sys@5.7.2
	boring@5.7.2
	bytes@1.12.2
	cc@1.15.0
	cdylib-link-lines@0.1.5
	cexpr@0.6.0
	cfg-if@1.0.5
	clang-sys@1.9.1
	cmake@0.1.58
	darling@0.24.1
	darling_core@0.24.1
	darling_macro@0.24.1
	data-encoding@2.11.1
	debug_panic@0.2.1
	displaydoc@0.2.7
	either@1.19.0
	enum_dispatch@0.3.13
	equivalent@1.0.3
	find-msvc-tools@0.1.18
	foldhash@0.2.0
	foreign-types-macros@0.2.4
	foreign-types-shared@0.3.1
	foreign-types@0.5.0
	form_urlencoded@1.2.3
	fs_extra@1.3.0
	fslock@0.2.1
	futures-core@0.3.34
	futures-macro@0.3.34
	futures-task@0.3.34
	futures-timer@3.0.4
	futures-util@0.3.34
	getrandom@0.2.17
	glob@0.3.4
	hashbrown@0.17.2
	icu_collections@2.4.0
	icu_locale_core@2.4.0
	icu_normalizer@2.4.0
	icu_normalizer_data@2.4.0
	icu_properties@2.4.0
	icu_properties_data@2.4.0
	icu_provider@2.4.0
	ident_case@1.0.1
	idna@1.1.0
	idna_adapter@1.2.2
	indexmap@2.15.0
	intrusive-collections@0.10.3
	itoa@1.0.19
	jiff-core@1.1.1
	jiff-static@1.1.1
	jiff@1.1.1
	libc@0.2.189
	libloading@0.8.9
	libm@0.2.16
	litemap@0.8.3
	log@0.4.35
	memchr@2.8.4
	minimal-lexical@0.2.1
	mio@1.2.4
	nom@7.1.3
	num-traits@0.2.19
	octets@0.3.7
	once_cell@1.21.4
	openssl-macros@0.1.2
	percent-encoding@2.3.2
	pin-project-lite@0.2.19
	portable-atomic-util@0.2.8
	portable-atomic@1.15.0
	potential_utf@0.1.6
	proc-macro-crate@3.5.0
	proc-macro2@1.0.107
	qlog@0.18.3
	quote@1.0.47
	regex-automata@0.4.19
	regex-syntax@0.8.12
	regex@1.13.2
	relative-path@1.9.3
	ring@0.17.14
	rstest@0.26.1
	rstest_macros@0.26.1
	rust_decimal@1.43.0
	rustc-hash@2.1.5
	rustc_version@0.4.1
	semver@1.0.28
	serde@1.0.230
	serde_core@1.0.230
	serde_derive@1.0.230
	serde_json@1.0.157
	serde_with@3.25.0
	serde_with_macros@3.25.0
	sfv@0.9.4
	shlex@2.0.1
	slab@0.4.12
	smallvec@1.16.6
	stable_deref_trait@1.2.1
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.10
	synstructure@0.14.0
	tinystr@0.8.5
	toml_datetime@1.1.3+spec-1.1.0
	toml_edit@0.25.22+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	unicode-ident@1.0.27
	untrusted@0.9.0
	url@2.5.9
	utf8_iter@1.1.0
	utf_types@1.0.0
	wasi@0.11.1+wasi-snapshot-preview1
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.2.1
	windows-sys@0.52.0
	windows-sys@0.59.0
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winnow@1.0.5
	writeable@0.6.4
	yoke-derive@0.8.4
	yoke@0.8.4
	zerofrom-derive@0.1.8
	zerofrom@0.1.8
	zerotrie@0.2.5
	zerovec-derive@0.11.7
	zerovec@0.11.9
	zmij@1.0.23
"

RUST_MULTILIB=1

inherit cargo multilib-minimal

DESCRIPTION="Implementation of the QUIC transport protocol and HTTP/3"
HOMEPAGE="https://github.com/cloudflare/quiche"

if [[ ${PV} == *9999 ]] ; then
	EGIT_REPO_URI="https://github.com/cloudflare/${PN}.git"
	inherit git-r3
else
	SRC_URI="${CARGO_CRATE_URIS}"
	KEYWORDS="~amd64 ~arm ~arm64 ~ppc64 ~x86"
	S="${WORKDIR}/${P//_/-}"
fi

LICENSE="BSD-2"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD-2 BSD ISC MIT Unicode-3.0 ZLIB"
# BoringSSL (bundled in boring-sys)
LICENSE+=" openssl"
SLOT="0/0"
DOCS=( COPYING README.md )

BDEPEND="
	dev-build/cmake
	llvm-core/clang
"
BUILD_DIR="${WORKDIR}/${P}"

src_unpack() {
	if [[ "${PV}" == *9999* ]]; then
		git-r3_src_unpack
		cargo_live_src_unpack
	else
		cargo_src_unpack
		tar -xf "${DISTDIR}/${P//_/-}.crate" -C "${WORKDIR}" || die
	fi
}

src_prepare() {
	default
	multilib_copy_sources
}

src_configure() {
	multilib-minimal_src_configure
}

src_compile() {
	multilib-minimal_src_compile
}

multilib_src_compile() {
	cargo_src_compile --features "ffi pkg-config-meta"
}

src_test() {
	multilib-minimal_src_test
}

multilib_src_test() {
	cargo_src_test
}

src_install() {
	multilib-minimal_src_install
}

multilib_src_install() {
	sed -i -e "s:libdir=.\+:libdir=${EPREFIX}/usr/$(get_libdir):" -e "s:includedir=.\+:includedir=${EPREFIX}/usr/include:" "$(cargo_target_dir)"/quiche.pc || die
	insinto "/usr/$(get_libdir)/pkgconfig"
	doins "$(cargo_target_dir)"/quiche.pc
	doheader -r include/*
	# install libquiche.so as as .0.0.0
	newlib.so "$(cargo_target_dir)"/libquiche.so libquiche.so.0.0.0 || die
	# manually create .so symlinks: https://github.com/cloudflare/quiche/issues/165
	ln -s libquiche.so.0.0.0 "${ED}"/usr/$(get_libdir)/libquiche.so.0 || die
	ln -s  libquiche.so.0 "${ED}"/usr/$(get_libdir)/libquiche.so || die
}
