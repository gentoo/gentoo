# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Move transition for OBS Studio"
HOMEPAGE="https://github.com/exeldro/obs-move-transition"

if [[ ${PV} == 9999 ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/exeldro/obs-move-transition.git"
else
	SRC_URI="https://github.com/exeldro/obs-move-transition/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64 ~arm64"
fi

LICENSE="GPL-2"
SLOT="0"

DEPEND="
	>=media-video/obs-studio-33
"
RDEPEND="${DEPEND}"

src_install() {
	cmake_src_install

	# Upstream installs both the legacy and the OBS 33 layout, removing the
	# legacy plugin prevents a warning during load.
	rm -r "${ED}"/usr/$(get_libdir)/obs-plugins "${ED}"/usr/share/obs/obs-plugins || die
}
