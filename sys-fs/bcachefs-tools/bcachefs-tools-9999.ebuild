# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( {20..23} )
MODULES_INITRAMFS_IUSE=+initramfs
MODULES_KERNEL_MIN=6.16
MODULES_OPTIONAL_IUSE=+modules
RUST_MIN_VER="1.89.0"
# The kernel module builds its own libcore
RUST_REQ_USE="rust-src"
VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/kentoverstreet.asc

inherit cargo linux-mod-r1 llvm-r2 rust-toolchain shell-completion sysroot
inherit systemd toolchain-funcs udev unpacker verify-sig

DESCRIPTION="Tools for bcachefs"
HOMEPAGE="https://bcachefs.org/"
if [[ ${PV} == "9999" ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://evilpiepirate.org/git/bcachefs-tools.git"
else
	# Upstream's vendored tarball, which also carries the many git crates
	# (and is what the DKMS module staging expects).
	SRC_URI="
		https://evilpiepirate.org/bcachefs-tools/bcachefs-tools-vendored-${PV}.tar.zst
		verify-sig? (
			https://evilpiepirate.org/bcachefs-tools/bcachefs-tools-vendored-${PV}.tar.sign
		)
	"
	KEYWORDS="~amd64 ~arm64"
fi

LICENSE="GPL-2"
# Dependent crate licenses
LICENSE+=" 0BSD Apache-2.0 BSD Boost-1.0 ISC MIT Unicode-3.0"
# fs/vendor/fiemap
LICENSE+=" BSD-2"
SLOT="0"
IUSE="debug verify-sig"

DEPEND="
	app-arch/lz4:=
	app-arch/zstd:=
	dev-libs/userspace-rcu:=
	sys-apps/util-linux
	virtual/udev
	virtual/zlib:=
"
RDEPEND="${DEPEND}"
# Clang is required for bindgen
BDEPEND="
	$(unpacker_src_uri_depends)
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
	')
	virtual/pkgconfig
	verify-sig? ( >=sec-keys/openpgp-keys-kentoverstreet-20241012 )
"

MODULE_SRC="module/${PN%-*}-${PV}"

# The Makefile always builds the release profile
_bcachefs_bin() {
	echo "target/$(tc-is-cross-compiler && echo "$(rust_abi)/")release/bcachefs"
}

pkg_setup() {
	llvm-r2_pkg_setup
	rust_pkg_setup
	if use modules; then
		# grep 'depends on\|select ' ${S}/fs/Kconfig | grep -v '^#'
		local CONFIG_CHECK="
			!BCACHEFS_FS
			BLOCK
			THREAD_INFO_IN_TASK
			EXPORTFS
			CRC32
			CRC64
			FS_POSIX_ACL
			LZ4_COMPRESS
			LZ4_DECOMPRESS
			LZ4HC_COMPRESS
			ZLIB_DEFLATE
			ZLIB_INFLATE
			ZSTD_COMPRESS
			ZSTD_DECOMPRESS
			CRYPTO_LIB_SHA256
			CRYPTO_LIB_CHACHA
			CRYPTO_LIB_POLY1305
			KEYS
			XXHASH
			SYMBOLIC_ERRNAME
			!RANDSTRUCT
		"
		local ERROR_RANDSTRUCT="CONFIG_RANDSTRUCT: bcachefs' Rust cannot match randomized struct layouts"
		linux-mod-r1_pkg_setup

		# See fs/scripts/rust-available.sh
		if linux_chkconfig_present CFI || linux_chkconfig_present CFI_CLANG; then
			linux_chkconfig_present RUST ||
				die "Kernel has CONFIG_CFI but not CONFIG_RUST, bcachefs' Rust cannot be built for it"
		fi
	fi
}

src_unpack() {
	if [[ ${PV} == "9999" ]]; then
		git-r3_src_unpack
		pushd "${S}" > /dev/null || die
		cargo_live_src_unpack
		popd > /dev/null || die
	else
		# Upstream signs the uncompressed tarball
		if use verify-sig; then
			verify-sig_verify_detached - "${DISTDIR}"/${PN}-vendored-${PV}.tar.sign \
				< <(zstd -fdc "${DISTDIR}"/${PN}-vendored-${PV}.tar.zst || die "zstd failed")
		fi
		unpacker ${PN}-vendored-${PV}.tar.zst
		# The tarball's .cargo/config.toml points cargo at its vendor/
		cargo_gen_config
	fi
}

src_prepare() {
	default

	# No .git, and we do not want to depend on jq for 'cargo metadata | jq'
	sed -i -e "s|^VERSION:=\$(shell cargo metadata .*|VERSION:=${PV}|" Makefile || die
	grep -q "^VERSION:=${PV}$" Makefile || die "VERSION sed failed"

	# Would override the RUSTFLAGS set by cargo_env, see src_compile
	sed -i -e '/^export RUSTFLAGS/d' Makefile || die
	grep -q 'RUSTFLAGS:=' Makefile && die "RUSTFLAGS sed failed"

	local f
	for f in udev/64-bcachefs.rules bcachefs-wait-devices@.service \
		dracut/90bcachefs/module-setup.sh
	do
		sed -e "s|@ROOT_SBINDIR@|${EPREFIX}/sbin|g" "${f}.in" > "${f}" || die
		grep -q '@[A-Z_]*@' "${f}" && die "unsubstituted placeholder in ${f}"
	done
}

src_configure() {
	cargo_src_configure

	# Builds and runs a host tool, so no cargo_env here.
	use modules && emake DESTDIR="${WORKDIR}" DKMSDIR="/${MODULE_SRC}" \
		$(usev debug BCACHEFS_DEBUG=1) install_dkms
}

src_compile() {
	export BUILD_VERBOSE=1

	local modlist=( "bcachefs=:../${MODULE_SRC}:../${MODULE_SRC}/src/fs/bcachefs" )
	local modargs=(
		KDIR=${KV_OUT_DIR}
	)

	# Upstream's RUSTFLAGS from the Makefile
	local RUSTFLAGS="${RUSTFLAGS} -C default-linker-libraries -C llvm-args=-hot-cold-split=true"
	# Makefile calls `cargo` directly, so make sure we set our rustflags (etc)
	cargo_env emake $(usev debug MAKE_DEBUG=1) bcachefs
	use modules && linux-mod-r1_src_compile

	local shell
	for shell in bash fish zsh; do
		sysroot_try_run_prefixed "$(_bcachefs_bin)" completions ${shell} > ${shell}.completion || die
	done
}

src_test() {
	local RUSTFLAGS="${RUSTFLAGS} -C default-linker-libraries -C llvm-args=-hot-cold-split=true"
	cargo_env emake check
}

src_install() {
	into /
	dosbin "$(_bcachefs_bin)"

	# Uses a crate-based implementation of FUSE, no dependency on sys-fs/fuse and unconditionally included.
	local tool fs
	for tool in fsck mkfs mount; do
		for fs in bcachefs fuse.bcachefs fuseblk.bcachefs; do
			dosym bcachefs /sbin/${tool}.${fs}
		done
	done

	[[ -s bash.completion ]] && newbashcomp bash.completion bcachefs
	[[ -s fish.completion ]] && newfishcomp fish.completion bcachefs.fish
	[[ -s zsh.completion ]] && newzshcomp zsh.completion _bcachefs

	doman bcachefs.8

	udev_dorules udev/64-bcachefs.rules

	systemd_dounit bcachefs-wait-devices@.service
	local generatordir="$(systemd_get_systemgeneratordir)"
	dosym -r /sbin/bcachefs "${generatordir#"${EPREFIX}"}"/bcachefs-mount-generator

	exeinto /usr/lib/dracut/modules.d/90bcachefs
	doexe dracut/90bcachefs/module-setup.sh

	use modules && linux-mod-r1_src_install
}

pkg_postinst() {
	linux-mod-r1_pkg_postinst
	udev_reload
}

pkg_postrm() {
	udev_reload
}
