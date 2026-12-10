# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit dune

DESCRIPTION="A lightweight and colourful test framework"
HOMEPAGE="https://github.com/mirage/alcotest/"
SRC_URI="https://github.com/mirage/alcotest/archive/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="ISC"
SLOT="0/${PV}"
KEYWORDS="~amd64 ~arm ~arm64 ~ppc ~ppc64 ~x86"
IUSE="async lwt mirage +ocamlopt"

REQUIRED_USE="mirage? ( lwt )"

RDEPEND="
	dev-ml/astring:=
	>=dev-ml/cmdliner-1.2:=[ocamlopt?]
	dev-ml/fmt:=[ocamlopt?]
	dev-ml/re:=[ocamlopt?]
	async? (
		dev-ml/async:=[ocamlopt?]
		dev-ml/async_kernel:=[ocamlopt?]
		>=dev-ml/async_unix-0.15.0:=[ocamlopt?]
		dev-ml/base:=[ocamlopt?]
		>=dev-ml/core-0.15.0:=[ocamlopt?]
		>=dev-ml/core_unix-0.15.0:=[ocamlopt?]
	)
	lwt? (
		dev-ml/logs:=[lwt,ocamlopt?]
		dev-ml/lwt:=[ocamlopt?]
	)
	mirage? (
		dev-ml/duration:=[ocamlopt?]
		dev-ml/mirage-clock:=[ocamlopt?]
	)
"
DEPEND="${RDEPEND}"
BDEPEND=">=dev-ml/dune-3.17"

DUNE_PACKAGES=( alcotest )

src_configure() {
	use async  && DUNE_PACKAGES+=( alcotest-async )
	use lwt    && DUNE_PACKAGES+=( alcotest-lwt )
	use mirage && DUNE_PACKAGES+=( alcotest-mirage )
}

src_compile() {
	dune-compile "${DUNE_PACKAGES[@]}"
}

src_install() {
	dune-install "${DUNE_PACKAGES[@]}"
}

src_test() {
	# For unknown reasons, the following doesn't work as expected:
	#   dune-test --only-packages="$(IFS=,; echo "${DUNE_PACKAGES[*]}")"
	# So, we do the following instead:
	use async  || rm -rf examples/async test/e2e/alcotest-async
	use lwt    || rm -rf examples/lwt   test/e2e/alcotest-lwt
	use mirage || rm -rf                test/e2e/alcotest-mirage

	dune-test
}
