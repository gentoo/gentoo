# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{10..14} )
PYTHON_REQ_USE="threads(+)"
VERIFY_SIG_OPENPGP_KEY_PATH=/usr/share/openpgp-keys/samba.asc
inherit flag-o-matic waf-utils multilib-minimal python-single-r1 verify-sig

DESCRIPTION="Simple database API"
HOMEPAGE="https://tdb.samba.org/"
SRC_URI="
	https://samba.org/ftp/tdb/${P}.tar.gz
	verify-sig? ( https://samba.org/ftp/tdb/${P}.tar.asc )
"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="python test"

REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

RDEPEND="
	dev-libs/libbsd[${MULTILIB_USEDEP}]
	python? ( ${PYTHON_DEPS} )
"
DEPEND="
	${RDEPEND}
	virtual/libcrypt
"
BDEPEND="
	${PYTHON_DEPS}
	app-text/docbook-xml-dtd:4.2
	verify-sig? ( sec-keys/openpgp-keys-samba )
"

WAF_BINARY="${S}/buildtools/bin/waf"

src_unpack() {
	# Upstream sign the decompressed .tar
	if use verify-sig; then
		einfo "Unpacking ${P}.tar.gz ..."
		verify-sig_verify_detached - "${DISTDIR}/${P}.tar.asc" \
			< <(gzip -cd "${DISTDIR}/${P}.tar.gz" | tee >(tar -xf -))
		assert "Unpack failed"
	else
		default
	fi
}

src_prepare() {
	default

	python_fix_shebang .

	if use test ; then
		# TODO: Fix python tests to run w/ USE=python.
		truncate -s0 python/tests/simple.py || die
	fi

	multilib_copy_sources
}

multilib_src_configure() {
	#MAKEOPTS+=" -j1"

	local extra_opts=(
		--libdir="${EPREFIX}/usr/$(get_libdir)"
		--disable-dependency-tracking
		--disable-warnings-as-errors
	)

	if ! multilib_is_native_abi || ! use python ; then
		extra_opts+=( --disable-python )
	fi

	append-ldflags $(test-flags-CCLD -Wl,--undefined-version) # bug 914857

	waf-utils_src_configure "${extra_opts[@]}"
}

multilib_src_compile() {
	waf-utils_src_compile
}

multilib_src_test() {
	# the default src_test runs 'make test' and 'make check', letting
	# the tests fail occasionally (reason: unknown)
	emake check WAF_BIN="${WAF_BINARY}"
}

multilib_src_install() {
	waf-utils_src_install
	use python && python_optimize
}
