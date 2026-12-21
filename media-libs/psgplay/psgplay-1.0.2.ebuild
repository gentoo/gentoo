# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit dot-a toolchain-funcs

DESCRIPTION="Music player for the Atari ST programmable sound generator (PSG) YM2149"
HOMEPAGE="https://github.com/frno7/psgplay"
if [[ ${PV} == *9999 ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/frno7/psgplay.git"
else
	CF2149_HASH="5a801f4f9f086b858c21333de357d362b38f17f8"
	CF300588_HASH="c1dc39861735e209fdc0e006ac54803e50597261"
	CF68901_HASH="9dc1319e549efebafb658f5ce5f23fb2602c4b02"
	TOSLIBC_HASH="162a2fb429879654e55dedd5b3abd14cece32e11"
	SRC_URI="
		https://github.com/frno7/psgplay/archive/refs/tags/v${PV}.tar.gz
			-> ${P}.tar.gz
		https://github.com/frno7/cf2149/archive/${CF2149_HASH}.tar.gz
			-> ${PN}-CF2149-${CF2149_HASH}.tar.gz
		https://github.com/frno7/cf300588/archive/${CF300588_HASH}.tar.gz
			-> ${PN}-CF300588-${CF300588_HASH}.tar.gz
		https://github.com/frno7/cf68901/archive/${CF68901_HASH}.tar.gz
			-> ${PN}-CF68901-${CF68901_HASH}.tar.gz
		https://github.com/frno7/toslibc/archive/${TOSLIBC_HASH}.tar.gz
			-> ${PN}-TOSLIBC-${TOSLIBC_HASH}.tar.gz
	"
	KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~ppc64 ~x86"
fi

LICENSE="GPL-2 LGPL-2.1 MIT"
SLOT="0"
IUSE="alsa portaudio static-libs"

DEPEND="
	alsa? ( media-libs/alsa-lib )
	portaudio? ( media-libs/portaudio )
"
RDEPEND="${DEPEND}"

src_unpack() {
	if [[ ${PV} == *9999 ]] ; then
		git-r3_src_unpack
	else
		default
		local a b
		for a in cf2149 cf300588 cf68901 toslibc; do
			b="${a^^}_HASH"
			rmdir "${S}/lib/${a}" || die
			ln -sfT "${WORKDIR}/${a}-${!b}" "${S}/lib/${a}" || die
		done
	fi
}

src_prepare() {
	default
	if [[ ${PV} != *9999 ]] ; then
		printf "%s" "${PV}" > version || die
	fi
}

src_compile() {
	use static-libs && lto-guarantee-fat
	local myemakeargs=(
		AR=$(tc-getAR)
		CC=$(tc-getCC)
		BUILD_CC=$(tc-getBUILD_CC)
		BUILD_CFLAGS="${BUILD_CFLAGS}"
		HOST_SOFLAGS="${LDFLAGS}"
		PKG_CONFIG=$(tc-getPKG_CONFIG)

		ALSA=$(usev alsa 1)
		PORTAUDIO=$(usev portaudio 1)

		# targets
		$(usev static-libs lib-static)
		lib-shared
		psgplay
	)
	emake V=1 "${myemakeargs[@]}"
}

src_test() {
	emake V=1 verify-trivial
}

src_install() {
	local myinstallargs=(
		DESTDIR="${D}"
		includedir="${EPREFIX}/usr/include"
		libdir="${EPREFIX}/usr/$(get_libdir)"
		prefix="${EPREFIX}/usr"

		# targets
		install-include
		install-lib-shared
		$(usev static-libs install-lib-static)
		install-man
		install-pkg-config
		install-psgplay
	)
	emake "${myinstallargs[@]}"
	einstalldocs
	use static-libs && strip-lto-bytecode
}
