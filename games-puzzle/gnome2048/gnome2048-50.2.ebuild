# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	aho-corasick@1.1.4
	anyhow@1.0.102
	async-channel@2.5.0
	autocfg@1.5.0
	bit-set@0.8.0
	bit-vec@0.8.0
	bitflags@2.11.1
	block@0.1.6
	cairo-rs@0.22.0
	cairo-sys-rs@0.22.0
	cc@1.2.60
	cfg-expr@0.20.7
	cfg-if@1.0.4
	concurrent-queue@2.5.0
	convert_case@0.11.0
	crossbeam-utils@0.8.21
	equivalent@1.0.2
	errno@0.3.14
	event-listener-strategy@0.5.4
	event-listener@5.4.1
	fastrand@2.4.1
	field-offset@0.3.6
	find-msvc-tools@0.1.9
	fnv@1.0.7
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
	gdk4-sys@0.11.2
	gdk4@0.11.2
	getrandom@0.3.4
	getrandom@0.4.2
	gettext-rs@0.7.7
	gettext-sys@0.26.0
	gio-sys@0.22.0
	gio@0.22.5
	glib-macros@0.22.2
	glib-sys@0.22.3
	glib@0.22.5
	gobject-sys@0.22.0
	graphene-rs@0.22.0
	graphene-sys@0.22.0
	gsk4-sys@0.11.1
	gsk4@0.11.1
	gtk4-macros@0.11.0
	gtk4-sys@0.11.2
	gtk4@0.11.2
	hashbrown@0.15.5
	hashbrown@0.17.0
	heck@0.5.0
	id-arena@2.3.0
	indexmap@2.14.0
	itoa@1.0.18
	lazy_static@1.5.0
	leb128fmt@0.1.0
	libadwaita-sys@0.9.1
	libadwaita@0.9.1
	libc@0.2.185
	linux-raw-sys@0.12.1
	locale_config@0.3.0
	log@0.4.29
	malloc_buf@0.0.6
	memchr@2.8.0
	memoffset@0.9.1
	num-traits@0.2.19
	objc-foundation@0.1.1
	objc@0.2.7
	objc_id@0.1.1
	once_cell@1.21.4
	pango-sys@0.22.0
	pango@0.22.4
	parking@2.2.1
	pin-project-lite@0.2.17
	pkg-config@0.3.33
	ppv-lite86@0.2.21
	prettyplease@0.2.37
	proc-macro-crate@3.5.0
	proc-macro2@1.0.106
	proptest-macro@0.5.0
	proptest@1.11.0
	quick-error@1.2.3
	quote@1.0.45
	r-efi@5.3.0
	r-efi@6.0.0
	rand@0.9.4
	rand_chacha@0.9.0
	rand_core@0.9.5
	rand_xorshift@0.4.0
	regex-automata@0.4.14
	regex-syntax@0.8.10
	regex@1.12.3
	rustc_version@0.4.1
	rustix@1.1.4
	rusty-fork@0.3.1
	semver@1.0.28
	serde@1.0.228
	serde_core@1.0.228
	serde_derive@1.0.228
	serde_json@1.0.149
	serde_spanned@1.1.1
	shlex@1.3.0
	slab@0.4.12
	smallvec@1.15.1
	syn@2.0.117
	system-deps@7.0.8
	target-lexicon@0.13.3
	temp-dir@0.1.16
	tempfile@3.27.0
	toml@1.1.2+spec-1.1.0
	toml_datetime@1.1.1+spec-1.1.0
	toml_edit@0.25.11+spec-1.1.0
	toml_parser@1.1.2+spec-1.1.0
	toml_writer@1.1.1+spec-1.1.0
	unarray@0.1.4
	unicode-ident@1.0.24
	unicode-segmentation@1.13.2
	unicode-xid@0.2.6
	version-compare@0.2.1
	wait-timeout@0.2.1
	wasip2@1.0.3+wasi-0.2.9
	wasip3@0.4.0+wasi-0.3.0-rc-2026-01-06
	wasm-encoder@0.244.0
	wasm-metadata@0.244.0
	wasmparser@0.244.0
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.2.1
	windows-sys@0.61.2
	winnow@1.0.2
	wit-bindgen-core@0.51.0
	wit-bindgen-rust-macro@0.51.0
	wit-bindgen-rust@0.51.0
	wit-bindgen@0.51.0
	wit-bindgen@0.57.1
	wit-component@0.244.0
	wit-parser@0.244.0
	zerocopy-derive@0.8.48
	zerocopy@0.8.48
	zmij@1.0.21
"

GNOME_ORG_MODULE="gnome-2048"
RUST_MIN_VER="1.92"

inherit cargo gnome.org gnome2-utils meson vala xdg

DESCRIPTION="Move the tiles until you obtain the 2048 tile"
HOMEPAGE="https://gitlab.gnome.org/GNOME/gnome-2048"
SRC_URI+=" ${CARGO_CRATE_URIS}"

LICENSE="GPL-3+ LGPL-3+"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0 ZLIB
"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

RDEPEND="
	>=dev-libs/glib-2.80.0:2
	>=gui-libs/gtk-4.16.0:4
	>=gui-libs/libadwaita-1.8:1
"
DEPEND="${RDEPEND}"
BDEPEND="
	$(vala_depend)
	dev-util/itstool
	gui-libs/libadwaita:1[vala]
	>=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	test? (
		dev-libs/appstream
		dev-util/desktop-file-utils
	)
"

QA_FLAGS_IGNORED="usr/bin/gnome-2048"

PATCHES=(
	# https://gitlab.gnome.org/GNOME/gnome-2048/-/work_items/57
	"${FILESDIR}/${PN}-50.2-meson-1.13.patch"
)

src_prepare() {
	default
	vala_setup
}

src_configure() {
	local emesonargs=(
		-Ddebug=$(usex debug true false)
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
