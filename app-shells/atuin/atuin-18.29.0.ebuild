# Copyright 2023-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.98.0"

inherit cargo greadme shell-completion systemd

DESCRIPTION="Shell history manager supporting encrypted synchronisation"
HOMEPAGE="https://atuin.sh https://github.com/atuinsh/atuin"
SRC_URI="https://github.com/atuinsh/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
SRC_URI+=" https://github.com/gentoo-crate-dist/atuin/releases/download/v${PV}/${P}-crates.tar.xz"

LICENSE="MIT"
# Dependent crate licenses
# - openssl for ring crate
LICENSE+="
	Apache-2.0 BSD Boost-1.0 CC0-1.0 CDLA-Permissive-2.0 ISC MIT MPL-2.0 openssl
	Unicode-3.0 WTFPL-2 ZLIB
"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~riscv"
IUSE="ai +client +daemon server system-sqlite test +sync"
RESTRICT="!test? ( test )"
REQUIRED_USE="
	|| ( client server )
	ai? ( client )
	sync? ( client )
	test? ( client server sync )
"
DEPEND="
	app-arch/zstd
	system-sqlite? ( dev-db/sqlite:3 )
	dev-libs/openssl:=
"
RDEPEND="
	${DEPEND}
	server? ( acct-user/atuin )
"
BDEPEND="
	test? ( dev-db/postgresql )
	virtual/pkgconfig
"

QA_FLAGS_IGNORED="usr/bin/${PN}*"

GREADME_DISABLE_AUTOFORMAT=1

DOCS=( CONTRIBUTING.md CONTRIBUTORS README.md )

src_configure() {
	export OPENSSL_NO_VENDOR=1
	export ZSTD_SYS_USE_PKG_CONFIG=1
	# Using system-sqlite has a negative performance impact
	# see https://bugs.gentoo.org/959120
	use system-sqlite && export LIBSQLITE3_SYS_USE_PKG_CONFIG=1
	local myfeatures=(
		$(usev client)
		$(usev sync)
		$(usev daemon)
		$(usev ai)
		"pty-proxy"
	)
	cargo_src_configure --no-default-features
}

src_compile() {
	cargo_src_compile --bin ${PN}

	if use server; then
		cargo_src_compile --bin atuin-server
	fi

	ATUIN_BIN="$(cargo_target_dir)/${PN}"

	# Prepare shell completion generation
	mkdir completions || die
	local shell
	for shell in bash fish zsh; do
		"${ATUIN_BIN}" gen-completions \
					 -s ${shell} \
					 -o completions \
			|| die
	done

	if ! use client; then
		return 0
	fi

	mkdir shell-init || die
	for shell in bash fish zsh; do
		"${ATUIN_BIN}" init ${shell} > shell-init/${shell} || die
	done
}

src_test() {
	local CARGO_SKIP_TESTS=(
		# detects the system-installed atuin in /usr/bin
		on_path_2_OnPath__Nothing
		proxy_starts_only_when_atuin_runs_by_name::case_2_standalone_without_atuin
		proxy_starts_only_when_atuin_runs_by_name::case_7_after_init_without_atuin
		# relies on a debug_assert!, but tests are built in release mode
		command::client::wrapped::player::compose::tests::choice_without_options_panics
		# races with other tests on the global ERASER state
		command::client::wrapped::player::terminal::guard::tests::guard_restores_on_drop
		# hangs with RUST_TEST_THREADS=1: libtest prints the test name without a
		# newline first, so the parent never sees a line starting with "sleeper="
		command::client::wrapped::player::terminal::signals::tests::stopping_the_process_stops_its_group
	)

	local postgres_dir="${T}"/postgres
	initdb --auth-local=trust --auth-host=scram-sha-256 "${postgres_dir}" || die

	local port=11123
	# -h '' --> only socket connections allowed.
	postgres -D "${postgres_dir}" \
			 -k "${postgres_dir}" \
			 -p "${port}" &
	local postgres_pid=${!}

	local timeout_secs=30
	timeout "${timeout_secs}" bash -c \
			'until printf "" >/dev/tcp/${0}/${1} 2>> "${T}/portlog"; do sleep 1; done' \
			localhost "${port}" || die "Timeout waiting for postgres port ${port} to become available"

	psql -h "${postgres_dir}" -p "${port}" -d postgres <<-EOF || die "Failed to configure postgres"
	create database atuin;
	create user atuin with encrypted password 'pass';
	grant all privileges on database atuin to atuin;
	\connect atuin
	grant all on schema public to atuin;
	EOF

	# Subshell so that postgres_pid is in scope when the trap is executed.
	(
		cleanup() {
			kill "${postgres_pid}" || die "failed to send SIGTERM to postgres"
		}
		trap cleanup EXIT

		# Each e2e_ai_sessions test starts a daemon with several inotify
		# watchers, running them in parallel exhausts
		# fs.inotify.max_user_instances (EMFILE) and the tests time out.
		RUST_TEST_THREADS=1 \
		ATUIN_DB_URI="postgres://atuin:pass@localhost:${port}/atuin" cargo_src_test
	)
}

src_install() {
	dobin "${ATUIN_BIN}"

	if use server; then
		dobin "${ATUIN_BIN}-server"
		systemd_dounit "${FILESDIR}/atuin.service"
	fi

	dodoc -r "${DOCS[@]}"

	newbashcomp "completions/${PN}.bash" "${PN}"
	dozshcomp "completions/_${PN}"
	dofishcomp "completions/${PN}.fish"

	if use daemon; then
		systemd_douserunit "${FILESDIR}"/atuin-daemon.{service,socket}
	fi

	if ! use client; then
		return 0
	fi

	insinto "/usr/share/${PN}"
	doins -r shell-init

	# The following readme text is only relevant if USE=client.
	greadme_stdin <<-EOF
	Gentoo installs atuin's shell-init code under
	    /usr/share/atuin/shell-init/
	Therefore, instead of using, e.g., 'eval \"\$(atuin init zsh)\"' in
	your .zshrc you can simply put \"source /usr/share/atuin/shell-init/zsh\"
	there, which avoids the cost of forking a process.
	EOF
}
