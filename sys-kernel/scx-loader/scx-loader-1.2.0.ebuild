# Copyright 2025-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.95"
CRATES="
	anstream@1.0.0
	anstyle-parse@1.0.0
	anstyle-query@1.1.5
	anstyle-wincon@3.0.11
	anstyle@1.0.14
	anyhow@1.0.105
	async-trait@0.1.92
	autocfg@1.5.1
	bitflags@2.13.2
	block2@0.6.2
	bumpalo@3.20.4
	bytes@1.12.2
	cfg-if@1.0.5
	cfg_aliases@0.2.2
	clap@4.6.10
	clap_builder@4.6.10
	clap_derive@4.6.9
	clap_lex@1.1.2
	colorchoice@1.0.5
	colored@3.1.1
	ctrlc@3.5.2
	dispatch2@0.3.1
	endi@1.1.1
	equivalent@1.0.3
	errno@0.3.15
	fastrand@2.5.0
	futures-core@0.3.34
	futures-io@0.3.34
	futures-sink@0.3.34
	futures-task@0.3.34
	futures-util@0.3.34
	getrandom@0.4.3
	hashbrown@0.17.2
	heck@0.5.0
	hex@0.4.3
	indexmap@2.14.2
	is_terminal_polyfill@1.70.2
	js-sys@0.3.107
	libc@0.2.191
	linux-raw-sys@0.12.1
	log@0.4.35
	memchr@2.8.3
	memoffset@0.9.1
	mio@1.2.5
	nix@0.31.4
	nix@0.32.0
	ntapi@0.4.3
	objc2-core-foundation@0.3.2
	objc2-encode@4.1.0
	objc2-io-kit@0.3.2
	objc2@0.6.4
	once_cell@1.21.4
	once_cell_polyfill@1.70.2
	ordered-stream@0.2.0
	pin-project-lite@0.2.18
	proc-macro2@1.0.107
	quote@1.0.47
	r-efi@6.0.0
	rustix@1.1.6
	rustversion@1.0.23
	serde@1.0.229
	serde_core@1.0.229
	serde_derive@1.0.229
	serde_repr@0.1.21
	serde_spanned@1.1.3
	shell-words@1.1.1
	signal-hook-registry@1.4.8
	slab@0.4.12
	socket2@0.6.5
	static_assertions@1.1.0
	strsim@0.11.1
	syn@2.0.119
	syn@3.0.10
	sysinfo@0.38.4
	tempfile@3.27.0
	terminal_size@0.4.4
	tokio-macros@2.7.2
	tokio-util@0.7.20
	tokio@1.54.1
	toml@1.2.3+spec-1.1.0
	toml_datetime@1.1.3+spec-1.1.0
	toml_parser@1.1.7+spec-1.1.0
	toml_writer@1.2.0+spec-1.1.0
	uds_windows@1.2.1
	unicase@2.10.0
	unicode-ident@1.0.27
	unicode-width@0.2.3
	utf8parse@0.2.2
	uuid@1.29.3
	wasi@0.11.1+wasi-snapshot-preview1
	wasm-bindgen-macro-support@0.2.130
	wasm-bindgen-macro@0.2.130
	wasm-bindgen-shared@0.2.130
	wasm-bindgen@0.2.130
	winapi-i686-pc-windows-gnu@0.4.0
	winapi-x86_64-pc-windows-gnu@0.4.0
	winapi@0.3.9
	windows-collections@0.3.2
	windows-core@0.62.2
	windows-future@0.3.2
	windows-implement@0.60.2
	windows-interface@0.59.3
	windows-link@0.2.1
	windows-numerics@0.3.1
	windows-result@0.4.1
	windows-strings@0.5.1
	windows-sys@0.61.2
	windows-threading@0.2.1
	windows@0.62.2
	winnow@1.0.5
	zbus@6.5.0
	zbus_macros@6.5.0
	zbus_polkit@7.0.0
	zbus_utils@6.1.0
	zcheapstr@1.4.0
	zruntime@0.2.4
"

inherit cargo systemd

DESCRIPTION="DBUS on-demand loader of sched-ext schedulers"
HOMEPAGE="https://github.com/sched-ext/scx-loader"
SRC_URI="
	https://github.com/sched-ext/scx-loader/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.tar.gz
	${CARGO_CRATE_URIS}
"

LICENSE="GPL-2"
# Dependent crate licenses
LICENSE+=" MIT MPL-2.0 Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND=">=sys-kernel/scx-1.1.5"

QA_PREBUILT="
	usr/bin/scx_loader
	usr/bin/scxctl
"

src_install() {
	einstalldocs
	newdoc crates/scx_loader/README.md scx_loader.md
	newdoc crates/scxctl/README.md scxctl.md

	cargo_src_install --path crates/scx_loader
	cargo_src_install --path crates/scxctl

	newinitd "${FILESDIR}"/scx_loader.initd scx_loader
	systemd_dounit services/scx_loader.service

	insinto /usr/share/dbus-1/system/
	doins services/org.scx.Loader.service

	insinto /usr/share/dbus-1/system.d/
	doins configs/org.scx.Loader.conf

	insinto /usr/share/dbus-1/interfaces/
	doins configs/org.scx.Loader.xml

	insinto /usr/share/polkit-1/actions/
	doins configs/org.scx.Loader.policy

	insinto /etc/scx_loader/
	newins configs/scx_loader.toml config.toml
}
