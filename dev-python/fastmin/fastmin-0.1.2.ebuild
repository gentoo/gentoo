# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=maturin
PYTHON_COMPAT=( python3_{12..15} python3_{14..15}t )

CRATES="
	cc@1.14.0
	find-msvc-tools@0.1.18
	heck@0.5.0
	libc@0.2.191
	libmimalloc-sys@0.1.49
	mimalloc@0.1.52
	once_cell@1.21.4
	portable-atomic@1.15.0
	proc-macro2@1.0.107
	pyo3-build-config@0.30.1
	pyo3-ffi@0.30.1
	pyo3-macros-backend@0.30.1
	pyo3-macros@0.30.1
	pyo3@0.30.1
	quote@1.0.47
	shlex@2.0.1
	syn@3.0.10
	target-lexicon@0.13.6
	unicode-ident@1.0.27
"

inherit cargo distutils-r1 pypi

DESCRIPTION="Fast HTML, CSS and JavaScript minifier written in Rust"
HOMEPAGE="
	https://github.com/hamidfzm/fastmin/
	https://pypi.org/project/fastmin/
"
SRC_URI+="
	${CARGO_CRATE_URIS}
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+=" Apache-2.0-with-LLVM-exceptions MIT Unicode-3.0"
SLOT="0"
KEYWORDS="~amd64"

distutils_enable_tests unittest

QA_FLAGS_IGNORED="usr/lib.*/py.*/site-packages/fastmin/_fastmin.*.so"

src_test() {
	# Rust tests don't use pyo3
	cargo_src_test
	distutils-r1_src_test
}

python_test() {
	eunittest -s tests
}
