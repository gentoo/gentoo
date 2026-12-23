# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=maturin
PYTHON_COMPAT=( python3_{12..15} )

CRATES="
"

declare -A GIT_CRATES=(
	[allocative]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/allocative/allocative'
	[allocative_derive]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/allocative/allocative_derive'
	[cmp_any]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/cmp_any'
	[display_container]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/display_container'
	[dupe]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/dupe'
	[dupe_derive]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/dupe_derive'
	[gazebo]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/gazebo'
	[gazebo_derive]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/gazebo_derive'
	[starlark]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/starlark'
	[starlark_derive]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/starlark_derive'
	[starlark_map]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/starlark_map'
	[starlark_syntax]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/starlark_syntax'
	[strong_hash]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/strong_hash'
	[strong_hash_derive]='https://github.com/facebook/starlark-rust;db3b090a19f6134f2a79a727f70d80f68f8f7dc6;starlark-rust-%commit%/gazebo/strong_hash_derive'
)

inherit cargo distutils-r1 pypi

DESCRIPTION="Python bindings for starlark-rust (configuration language interpreter)"
HOMEPAGE="
	https://github.com/inducer/starlark-pyo3/
	https://pypi.org/project/starlark-pyo3/
"
SRC_URI+="
	${CARGO_CRATE_URIS}
	https://github.com/gentoo-crate-dist/starlark-pyo3/releases/download/v${PV}/${P}-crates.tar.xz
"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD-2 Boost-1.0 CC0-1.0
	MIT Unicode-3.0
"
SLOT="0"
KEYWORDS="~amd64 ~arm64"

EPYTEST_PLUGINS=()
distutils_enable_tests pytest

QA_FLAGS_IGNORED="usr/lib.*/py.*/site-packages/starlark/starlark.*.so"
