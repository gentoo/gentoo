# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.89.0"
CRATES="
	aho-corasick@1.1.5
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.104
	autocfg@1.5.1
	bitflags@2.13.2
	blocking-threadpool@1.0.3
	bstr@1.13.1
	bumpalo@3.20.3
	cfg-if@1.0.5
	chacha20@0.10.2
	clap@4.6.7
	clap_builder@4.6.7
	clap_derive@4.6.7
	clap_lex@1.1.1
	colorchoice@1.0.5
	console@0.16.6
	cpufeatures@0.3.1
	crossbeam-channel@0.5.17
	crossbeam-deque@0.8.8
	crossbeam-epoch@0.9.21
	crossbeam-utils@0.8.23
	deranged@0.5.9
	encode_unicode@1.0.0
	errno@0.3.14
	exacl@0.13.0
	fastrand@2.5.0
	fslock@0.2.1
	futures-core@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.4.3
	glob@0.3.4
	globset@0.4.20
	heck@0.5.0
	hermit-abi@0.5.3
	ignore@0.4.33
	indicatif@0.18.6
	is_terminal_polyfill@1.70.2
	js-sys@0.3.106
	lazy_static@0.2.11
	libc@0.2.191
	libm@0.2.16
	linux-raw-sys@0.12.1
	log@0.4.34
	memchr@2.8.3
	num-conv@0.2.2
	num-traits@0.2.19
	num_cpus@1.17.0
	num_threads@0.1.8
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	pin-project-lite@0.2.17
	portable-atomic@1.15.0
	powerfmt@0.2.1
	proc-macro2@1.0.107
	quote@1.0.47
	r-efi@6.0.0
	rand@0.10.3
	rand_core@0.10.1
	rand_distr@0.6.0
	rand_xorshift@0.5.0
	regex-automata@0.4.18
	regex-syntax@0.8.11
	regex@1.13.1
	rustix@1.1.5
	rustversion@1.0.23
	same-file@1.0.6
	scopeguard@1.2.0
	serde_core@1.0.229
	serde_derive@1.0.229
	simplelog@0.12.2
	slab@0.4.12
	strsim@0.11.1
	syn@3.0.9
	tempfile@3.27.0
	termcolor@1.4.1
	terminal_size@0.4.4
	test-case-core@3.4.0
	test-case-macros@3.4.0
	test-case@3.4.0
	thiserror-impl@2.0.21
	thiserror@2.0.21
	time-core@0.1.9
	time-macros@0.2.32
	time@0.3.55
	unbytify@0.2.0
	unicode-ident@1.0.27
	unicode-width@0.2.2
	unit-prefix@0.5.2
	utf8parse@0.2.2
	uuid@1.29.0
	walkdir@2.5.0
	wasm-bindgen-macro-support@0.2.129
	wasm-bindgen-macro@0.2.129
	wasm-bindgen-shared@0.2.129
	wasm-bindgen@0.2.129
	web-time@1.1.0
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-util@0.1.11
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-link@0.2.1
	windows-sys@0.61.2
	xattr@1.6.1
"

inherit cargo shell-completion

DESCRIPTION="A 'cp' alternative with user-friendly feedback and performance optimisations"
HOMEPAGE="https://github.com/tarka/xcp"
SRC_URI="
	https://github.com/tarka/xcp/archive/refs/tags/xcp-v${PV}.tar.gz
		-> xcp-${PV}.tar.gz
	${CARGO_CRATE_URIS}
"

S="${WORKDIR}/xcp-xcp-v${PV}"

LICENSE="GPL-3"
# Dependent crate licenses
LICENSE+=" Apache-2.0 MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"

src_install() {
	cargo_src_install

	dofishcomp completions/xcp.fish
	newzshcomp completions/xcp.zsh _xcp
	newbashcomp completions/xcp.bash xcp

	dodoc CHANGELOG.md README.md
}

src_test() {
	# reflink tests are unreliable on certain filesystems
	local CARGO_SKIP_TESTS=(
		test::file_copy_reflink_always::test_case_2_test_with_parallel_file_driver
		test::file_copy_reflink_always::test_case_1_test_with_parallel_block_driver
	)
	cargo_src_test
}
