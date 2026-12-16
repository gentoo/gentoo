# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

NEED_EMACS="29.1"

inherit elisp

DESCRIPTION="Emacs major mode for the Lean 4 theorem prover"
HOMEPAGE="https://github.com/leanprover-community/lean4-mode/"

if [[ ${PV} == *9999* ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/leanprover-community/${PN}"
else
	[[ ${PV} == *p20261031 ]] && COMMIT=32daa3e56120e6bfc88fcdfa297c4af04b3c08b0
	SRC_URI="https://github.com/leanprover-community/${PN}/archive/${COMMIT}.tar.gz
		-> ${P}.snapshot.gh.tar.gz"
	S="${WORKDIR}/${PN}-${COMMIT}"
	KEYWORDS="~amd64"
fi

LICENSE="Apache-2.0"
SLOT="0"

RDEPEND="
	>=app-emacs/dash-2.18.0
	>=app-emacs/lsp-mode-8.0.0
	>=app-emacs/magit-2.90.1
"
BDEPEND="
	${RDEPEND}
"

ELISP_REMOVE="
	./Makefile
"
PATCHES=(
	"${FILESDIR}/lean4-mode-1.1.2-data-directory.patch"
)

DOCS=( CHANGELOG.org README.org )
ELISP_TEXINFO="${PN}.texi"
SITEFILE="50${PN}-gentoo.el"

elisp-enable-tests ert ./test/

src_prepare() {
	elisp_src_prepare

	sed -i ./lean4-input.el -e "s|@SITEETC@|${SITEETC}/${PN}|g" || die
}

src_compile() {
	elisp_src_compile
	elisp-make-autoload-file
}

src_install() {
	elisp_src_install

	insinto "${SITEETC}/${PN}"
	doins -r ./data/.
}
