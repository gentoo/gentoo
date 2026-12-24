# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{12..15} )

inherit distutils-r1 optfeature

DESCRIPTION="Generates RFCs and IETF drafts from document source in XML"
HOMEPAGE="
	https://ietf-tools.github.io/xml2rfc/
	https://github.com/ietf-tools/xml2rfc/
	https://pypi.org/project/xml2rfc/
"
# To create the test-references tarball, run in the unpacked upstream source:
#   grep -o 'https://bib.ietf.org[^"]*' tests/input/elements.xml | wget -i - -P ${P}-test-references
#   tar -cJf ${P}-test-references.tar.xz ${P}-test-references
SRC_URI="
	https://github.com/ietf-tools/xml2rfc/archive/refs/tags/v${PV}.tar.gz
		-> ${P}.gh.tar.gz
	test? (
		https://dev.gentoo.org/~flow/distfiles/${PN}/${P}-test-references.tar.xz
	)
"

LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=dev-python/platformdirs-3.6.0[${PYTHON_USEDEP}]
	>=dev-python/configargparse-1.2.3[${PYTHON_USEDEP}]
	>=dev-python/intervaltree-3.1.0[${PYTHON_USEDEP}]
	>=dev-python/google-i18n-address-3.0.0[${PYTHON_USEDEP}]
	>=dev-python/jinja2-3.1.2[${PYTHON_USEDEP}]
	>=dev-python/lxml-5.3.0[${PYTHON_USEDEP}]
	>=dev-python/natsort-8.4.0[${PYTHON_USEDEP}]
	>=dev-python/pycountry-22.3.5[${PYTHON_USEDEP}]
	>=dev-python/pyyaml-5.3.1[${PYTHON_USEDEP}]
	>=dev-python/requests-2.5.0[${PYTHON_USEDEP}]
	>=dev-python/wcwidth-0.2.5[${PYTHON_USEDEP}]
"
BDEPEND="
	test? (
		>=dev-python/pypdf-4.1.0[${PYTHON_USEDEP}]
		dev-python/decorator[${PYTHON_USEDEP}]
		dev-python/dict2xml[${PYTHON_USEDEP}]
		dev-python/weasyprint[${PYTHON_USEDEP}]
		dev-python/pillow[lcms,${PYTHON_USEDEP}]
		media-fonts/noto
		media-fonts/noto-cjk
	)
"

distutils_enable_tests unittest

src_prepare() {
	default
	# Upstream bumps __version__ only after tagging, so the tag archive
	# still carries the previous version.
	sed -i "s/^__version__ = .*/__version__ = '${PV}'/" xml2rfc/__init__.py || die
}

src_test() {
	# PdfWriterTests needs references from bib.ietf.org, provide them via
	# xml2rfc's cache. Do not preserve the timestamps, as xml2rfc tries to
	# re-download old cache entries.
	cp -r "${WORKDIR}/${P}-test-references" "${T}/test-references" || die
	local -x IETF_TEST_CACHE_PATH="${T}/test-references"
	distutils-r1_src_test
}

pkg_postinst() {
	optfeature "PDF generation support" dev-python/weasyprint
}
