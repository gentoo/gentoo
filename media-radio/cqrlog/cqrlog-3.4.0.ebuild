# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )

inherit multiprocessing optfeature python-any-r1 xdg

DESCRIPTION="CQRLOG is an advanced ham radio logger based on MySQL database"
HOMEPAGE="https://www.cqrlog.com/ https://github.com/ok2cqr/cqrlog"
SRC_URI="https://github.com/ok2cqr/cqrlog/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

BDEPEND="
	test? ( ${PYTHON_DEPS} )
	>=dev-lang/lazarus-4.8
	>=dev-lang/fpc-3.2.2
"
DEPEND="
	dev-libs/libqt6pas:=
	x11-libs/libX11
"
RDEPEND="
	${DEPEND}
	dev-qt/qtbase:6[X]
	virtual/mysql[server]
"

QA_FLAGS_IGNORED="usr/bin/cqrlog"
QA_PRESTRIPPED="${QA_FLAGS_IGNORED}"

pkg_setup() {
	# Makefile: test: python3 -m unittest
	use test && python-any-r1_pkg_setup
}

src_prepare() {
	default

	# Use default configuration (minus stripping) unless specifically requested otherwise
	if ! test ${PPC_CONFIG_PATH+set} ; then
		local FPCVER=$(fpc -iV)
		export PPC_CONFIG_PATH="${WORKDIR}"
		sed -e 's/^FPBIN=/#&/' /usr/lib/fpc/${FPCVER}/samplecfg |
			sh -s /usr/lib/fpc/${FPCVER} "${PPC_CONFIG_PATH}" || die
		# fix linker #767466
		echo "-XP${CHOST}-" >> "${PPC_CONFIG_PATH}"/fpc.cfg || die
	fi

	sed -i \
		-e '\@gzip tools/cqrlog.1@d' \
		-e 's:cqrlog.1.gz:cqrlog.1:g' \
		Makefile || die
}

src_compile() {
	local myemakeargs=(
		LAZBUILD="${BROOT}/usr/bin/lazbuild --max-process-count=$(get_makeopts_jobs) --lazarusdir=${BROOT}/usr/share/lazarus"
		ST=true
		WS=qt6
	)
	emake "${myemakeargs[@]}" cqrlog
}

src_install() {
	emake DESTDIR="${ED}/usr" install
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "monitoring radio settings" media-libs/hamlib
}
