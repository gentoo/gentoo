# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aho-corasick@1.1.4
	anyhow@1.0.102
	async-channel@2.5.0
	autocfg@1.5.0
	bitflags@2.11.0
	block@0.1.6
	cairo-rs@0.22.0
	cairo-sys-rs@0.22.0
	cc@1.2.57
	cfg-expr@0.20.7
	cfg-if@1.0.4
	chacha20@0.10.0
	concurrent-queue@2.5.0
	cpufeatures@0.3.0
	crossbeam-utils@0.8.21
	equivalent@1.0.2
	event-listener-strategy@0.5.4
	event-listener@5.4.1
	field-offset@0.3.6
	find-msvc-tools@0.1.9
	foldhash@0.1.5
	futures-channel@0.3.32
	futures-core@0.3.32
	futures-executor@0.3.32
	futures-io@0.3.32
	futures-macro@0.3.32
	futures-task@0.3.32
	futures-util@0.3.32
	gdk-pixbuf-sys@0.22.0
	gdk-pixbuf@0.22.0
	gdk4-sys@0.11.1
	gdk4@0.11.1
	getrandom@0.4.2
	gettext-rs@0.7.7
	gettext-sys@0.26.0
	gio-sys@0.22.0
	gio@0.22.2
	glib-macros@0.22.2
	glib-sys@0.22.3
	glib@0.22.3
	gobject-sys@0.22.0
	graphene-rs@0.22.0
	graphene-sys@0.22.0
	gsk4-sys@0.11.1
	gsk4@0.11.1
	gtk4-macros@0.11.0
	gtk4-sys@0.11.1
	gtk4@0.11.1
	hashbrown@0.15.5
	hashbrown@0.16.1
	heck@0.5.0
	id-arena@2.3.0
	indexmap@2.13.0
	itoa@1.0.17
	lazy_static@1.5.0
	leb128fmt@0.1.0
	libadwaita-sys@0.9.1
	libadwaita@0.9.1
	libc@0.2.183
	libglycin-gtk4-rebind-sys@0.1.0
	libglycin-gtk4-rebind@0.1.0
	libglycin-rebind-sys@0.1.0
	libglycin-rebind@0.1.0
	locale_config@0.3.0
	log@0.4.29
	malloc_buf@0.0.6
	memchr@2.8.0
	memoffset@0.9.1
	objc-foundation@0.1.1
	objc@0.2.7
	objc_id@0.1.1
	pango-sys@0.22.0
	pango@0.22.0
	parking@2.2.1
	pin-project-lite@0.2.17
	pkg-config@0.3.32
	prettyplease@0.2.37
	proc-macro-crate@3.5.0
	proc-macro2@1.0.106
	quote@1.0.45
	r-efi@6.0.0
	rand@0.10.0
	rand_core@0.10.0
	regex-automata@0.4.14
	regex-syntax@0.8.10
	regex@1.12.3
	rustc_version@0.4.1
	semver@1.0.27
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.149
	serde_spanned@1.0.4
	shlex@1.3.0
	slab@0.4.12
	smallvec@1.15.1
	syn@2.0.117
	system-deps@7.0.7
	target-lexicon@0.13.3
	temp-dir@0.1.16
	toml@0.9.12+spec-1.1.0
	toml_datetime@0.7.5+spec-1.1.0
	toml_datetime@1.0.0+spec-1.1.0
	toml_edit@0.25.4+spec-1.1.0
	toml_parser@1.0.9+spec-1.1.0
	toml_writer@1.0.6+spec-1.1.0
	unicode-ident@1.0.24
	unicode-xid@0.2.6
	version-compare@0.2.1
	wasip2@1.0.2+wasi-0.2.9
	wasip3@0.4.0+wasi-0.3.0-rc-2026-01-06
	wasm-encoder@0.244.0
	wasm-metadata@0.244.0
	wasmparser@0.244.0
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.2.1
	windows-sys@0.61.2
	winnow@0.7.15
	wit-bindgen-core@0.51.0
	wit-bindgen-rust-macro@0.51.0
	wit-bindgen-rust@0.51.0
	wit-bindgen@0.51.0
	wit-component@0.244.0
	wit-parser@0.244.0
	zmij@1.0.21
"

RUST_MIN_VER="1.92.0"

inherit cargo gnome.org gnome2-utils meson xdg

DESCRIPTION="Avoid the robots and make them crash into each other"
HOMEPAGE="https://gitlab.gnome.org/GNOME/gnome-robots"
SRC_URI+=" ${CARGO_CRATE_URIS}"

LICENSE="GPL-3+ CC-BY-SA-3.0"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv ~x86"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	>=dev-libs/glib-2.86:2
	>=gui-libs/gtk-4.20.0:4
	>=gui-libs/libadwaita-1.8:1
	media-libs/glycin:2[gtk]
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-util/itstool
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	test? (
		dev-libs/appstream
		dev-util/desktop-file-utils
	)
"

QA_FLAGS_IGNORED="usr/bin/gnome-robots"

src_configure() {
	sed -i '/gtk4-update-icon-cache/d' data/icons/meson.build || die

	local emesonargs=(
		-Dprofile=$(usex debug debug release)
	)
	meson_src_configure

	ln -s "${CARGO_HOME}" "${BUILD_DIR}/cargo-home" || die
}

src_compile() {
	cargo_env meson_src_compile
}

src_test() {
	cargo_env meson_src_test
}

src_install() {
	cargo_env meson_src_install
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
