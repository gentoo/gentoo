# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

CRATES="
	adler2@2.0.1
	aho-corasick@1.1.5
	allocator-api2@0.2.21
	ansi_colours@1.2.3
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.104
	arc-swap@1.9.1
	assert_cmd@2.2.1
	autocfg@1.5.1
	base64@0.22.1
	bincode@1.3.3
	bit-set@0.8.0
	bit-vec@0.8.0
	bitflags@1.3.2
	bitflags@2.13.2
	block-buffer@0.12.1
	bstr@1.12.1
	bugreport@0.6.0
	bytemuck@1.25.0
	byteorder@1.5.0
	bytes@1.11.1
	bytesize@2.7.0
	cc@1.2.62
	cfg-if@1.0.5
	cfg_aliases@0.2.1
	clap@4.6.1
	clap_builder@4.6.0
	clap_lex@1.1.0
	clircle@0.6.1
	clru@0.6.3
	colorchoice@1.0.5
	console@0.16.4
	content_inspector@0.2.4
	convert_case@0.10.0
	core-foundation-sys@0.8.7
	cpufeatures@0.3.1
	crc32fast@1.5.2
	crossbeam-channel@0.5.15
	crossbeam-deque@0.8.6
	crossbeam-epoch@0.9.20
	crossbeam-utils@0.8.23
	crossterm@0.29.0
	crossterm_winapi@0.9.1
	crypto-common@0.2.2
	darling@0.23.0
	darling_core@0.23.0
	darling_macro@0.23.0
	dashmap@5.5.3
	dashmap@6.2.1
	defmt-macros@1.1.0
	defmt-parser@1.0.0
	defmt@0.3.101
	defmt@1.1.0
	deranged@0.5.8
	derive_more-impl@2.1.1
	derive_more@2.1.1
	difflib@0.4.0
	digest@0.11.3
	dissimilar@1.0.11
	document-features@0.2.12
	dunce@1.0.5
	either@1.15.0
	encode_unicode@1.0.0
	encoding_rs@0.8.35
	equivalent@1.0.3
	errno@0.3.14
	etcetera@0.11.0
	execute-command-macro-impl@0.3.0
	execute-command-macro@0.3.0
	execute-command-tokens@0.3.0
	execute@0.3.0
	expect-test@1.5.1
	fancy-regex@0.16.2
	faster-hex@0.10.1
	fastrand@2.5.0
	filetime@0.2.29
	find-msvc-tools@0.1.9
	flate2@1.1.9
	float-cmp@0.10.0
	fnv@1.0.7
	foldhash@0.2.0
	getrandom@0.4.3
	git-version-macro@0.3.9
	git-version@0.3.9
	gix-actor@0.44.1
	gix-attributes@0.37.1
	gix-bitmap@0.6.1
	gix-chunk@0.10.1
	gix-command@0.12.1
	gix-commitgraph@0.42.0
	gix-config-value@0.21.1
	gix-config@0.62.2
	gix-date@0.18.1
	gix-diff@0.70.0
	gix-discover@0.57.1
	gix-error@0.5.2
	gix-filter@0.36.1
	gix-fs@0.24.1
	gix-glob@0.29.1
	gix-hash@0.28.1
	gix-hashtable@0.18.1
	gix-ignore@0.24.1
	gix-imara-diff@0.3.3
	gix-index@0.58.0
	gix-lock@26.0.1
	gix-macros@0.2.1
	gix-note@0.3.1
	gix-object@0.66.1
	gix-odb@0.87.0
	gix-pack@0.77.0
	gix-packetline@0.24.1
	gix-parallel@0.50.1
	gix-path@0.14.1
	gix-pathspec@0.22.1
	gix-protocol@0.68.0
	gix-quote@0.10.1
	gix-ref@0.69.1
	gix-refspec@0.47.1
	gix-revision@0.52.0
	gix-revwalk@0.38.0
	gix-sec@0.16.1
	gix-shallow@0.15.1
	gix-submodule@0.36.1
	gix-tempfile@26.0.1
	gix-trace@0.3.1
	gix-transport@0.62.0
	gix-traverse@0.64.0
	gix-url@0.40.1
	gix-utils@0.5.2
	gix-validate@0.13.1
	gix-worktree-stream@0.39.0
	gix-worktree@0.59.0
	gix-zlib@0.4.0
	gix@0.90.0
	glob@0.3.3
	globset@0.4.20
	grep-cli@0.1.12
	hash32@0.3.1
	hashbrown@0.14.5
	hashbrown@0.16.1
	hashbrown@0.17.1
	heapless@0.8.0
	hybrid-array@0.4.15
	ident_case@1.0.1
	indexmap@2.14.2
	is_terminal_polyfill@1.70.2
	itertools@0.14.0
	itoa@1.0.18
	jiff-static@0.2.29
	jiff-tzdb-platform@0.1.3
	jiff-tzdb@0.1.6
	jiff@0.2.29
	lazy_static@1.5.0
	libc@0.2.191
	linked-hash-map@0.5.6
	linux-raw-sys@0.12.1
	litrs@1.0.0
	lock_api@0.4.14
	log@0.4.34
	memchr@2.8.3
	memmap2@0.9.11
	miniz_oxide@0.8.9
	minus@5.7.2
	mio@1.2.0
	nix@0.31.3
	nonempty@0.12.0
	normalize-line-endings@0.3.0
	ntapi@0.4.3
	nu-ansi-term@0.50.3
	num-conv@0.2.1
	num-traits@0.2.19
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	onig@6.5.3
	onig_sys@69.9.3
	parking_lot@0.12.5
	parking_lot_core@0.9.12
	path_abs@0.5.1
	percent-encoding@2.3.2
	pkg-config@0.3.33
	plist@1.10.0
	portable-atomic-util@0.2.7
	portable-atomic@1.13.1
	powerfmt@0.2.0
	predicates-core@1.0.10
	predicates-tree@1.0.13
	predicates@3.1.4
	prettyplease@0.2.37
	proc-macro-error-attr2@2.0.0
	proc-macro-error2@2.0.1
	proc-macro2@1.0.107
	prodash@31.0.1
	quick-xml@0.41.0
	quote@1.0.47
	r-efi@6.0.0
	rayon-core@1.13.0
	rayon@1.12.0
	redox_syscall@0.5.18
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	rgb@0.8.53
	rustc_version@0.4.1
	rustix@1.1.4
	rustversion@1.0.23
	ryu@1.0.23
	same-file@1.0.6
	scopeguard@1.2.0
	semver@1.0.28
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_json@1.0.154
	serde_spanned@1.1.1
	serde_with@3.21.0
	serde_with_macros@3.21.0
	serde_yaml@0.9.34+deprecated
	serial_test@2.0.0
	serial_test_derive@2.0.0
	sha1dc@0.1.5
	sha2@0.11.1
	shell-escape@0.1.5
	shell-words@1.1.1
	shlex@1.3.0
	signal-hook-mio@0.2.5
	signal-hook-registry@1.4.8
	signal-hook@0.3.18
	simd-adler32@0.3.9
	smallvec@1.15.2
	stable_deref_trait@1.2.1
	std_prelude@0.2.12
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.9
	syntect@5.3.0
	sysinfo@0.33.1
	tempfile@3.27.0
	termcolor@1.4.1
	terminal-colorsaurus@1.0.3
	terminal-trx@0.2.6
	terminal_size@0.4.4
	termtree@0.5.1
	textwrap@0.16.2
	thiserror-impl@2.0.21
	thiserror@2.0.21
	time-core@0.1.8
	time-macros@0.2.27
	time@0.3.47
	tinyvec@1.11.0
	tinyvec_macros@0.1.1
	toml@1.1.2+spec-1.1.0
	toml_datetime@1.1.1+spec-1.1.0
	toml_parser@1.1.2+spec-1.1.0
	toml_writer@1.1.1+spec-1.1.0
	typenum@1.20.1
	unicode-bom@2.0.3
	unicode-ident@1.0.27
	unicode-normalization@0.1.25
	unicode-segmentation@1.13.3
	unicode-width@0.2.2
	unsafe-libyaml@0.2.11
	utf8parse@0.2.2
	wait-timeout@0.2.1
	walkdir@2.5.0
	wasi@0.11.1+wasi-snapshot-preview1
	wild@2.2.1
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-core@0.56.0
	windows-core@0.57.0
	windows-implement@0.56.0
	windows-implement@0.57.0
	windows-interface@0.56.0
	windows-interface@0.57.0
	windows-link@0.2.1
	windows-result@0.1.2
	windows-sys@0.61.2
	windows-targets@0.52.6
	windows@0.56.0
	windows@0.57.0
	windows_aarch64_gnullvm@0.52.6
	windows_aarch64_msvc@0.52.6
	windows_i686_gnu@0.52.6
	windows_i686_gnullvm@0.52.6
	windows_i686_msvc@0.52.6
	windows_x86_64_gnu@0.52.6
	windows_x86_64_gnullvm@0.52.6
	windows_x86_64_msvc@0.52.6
	winnow@1.0.2
	xterm-color@1.0.2
	yaml-rust@0.4.5
	zlib-rs@0.6.8
	zmij@1.0.23
"
RUST_MIN_VER="1.87.0"

inherit cargo shell-completion

DESCRIPTION="cat(1) clone with syntax highlighting and Git integration"
HOMEPAGE="https://github.com/sharkdp/bat"
SRC_URI="
	https://github.com/sharkdp/${PN}/archive/v${PV}.tar.gz -> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="|| ( MIT Apache-2.0 )"
# Dependent crate licenses
LICENSE+=" Apache-2.0 BSD-2 BSD LGPL-3+ MIT Unicode-3.0 ZLIB"
SLOT="0"
KEYWORDS="~amd64 ~arm ~arm64 ~loong ~mips ~ppc64 ~riscv ~x86"

BDEPEND="virtual/pkgconfig"
DEPEND="
	dev-libs/oniguruma:=
	virtual/zlib:=
"
# >app-backup/bacula-9.2[qt6] has file collisions, #686118
RDEPEND="${DEPEND}
	!>app-backup/bacula-9.2-r0[qt6]
"

DOCS=( README.md CHANGELOG.md doc/alternatives.md )

QA_FLAGS_IGNORED="usr/bin/${PN}"

src_configure() {
	export RUSTONIG_SYSTEM_LIBONIG=1
	export PKG_CONFIG_ALLOW_CROSS=1
	sed -i -e 's/strip = true/strip = false/g' Cargo.toml || die
	cargo_src_configure
}

src_test() {
	# Set COLUMNS for deterministic help output, #913364
	local -x COLUMNS=100

	cargo_src_test
}

src_install() {
	cargo_src_install

	einstalldocs

	doman "$(find "${WORKDIR}" -type f -path "*/assets/manual/bat.1")"

	local completion_dir="$(dirname "$(find "${WORKDIR}" -type f -path "*/assets/completions/${PN}.bash")")"
	cd "${completion_dir}" || die "Cannot change directory to ${PN} completions"

	newbashcomp ${PN}.bash ${PN}
	newzshcomp ${PN}.zsh _${PN}
	dofishcomp ${PN}.fish
}
