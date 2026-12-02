# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PIL="pil21"
LLVM_COMPAT=( {20..24} )

inherit llvm-r2 shell-completion

DESCRIPTION="Open source Lisp dialect based on LLVM"
HOMEPAGE="https://picolisp.com/wiki/
	https://github.com/picolisp/pil21/"

if [[ "${PV}" == *9999* ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/picolisp/${PIL}.git"
else
	SRC_URI="https://software-lab.de/picoLisp-${PV}.tgz"
	S="${WORKDIR}/${PIL}"
	KEYWORDS="~amd64 ~x86"
fi

LICENSE="MIT"
SLOT="0/${PIL}"

RDEPEND="
	>=dev-libs/libffi-3:=
	>=dev-libs/openssl-3:=
	>=sys-libs/ncurses-6:=
	>=sys-libs/readline-8:=
"
DEPEND="
	${RDEPEND}
"
BDEPEND="
	virtual/pkgconfig
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
		llvm-core/llvm:${LLVM_SLOT}
	')
"

# False positives because of assembler
QA_FLAGS_IGNORED="
.*/ext.so
.*/ht.so
"

src_prepare() {
	default

	sed -i ./src/Makefile \
		-e "s|^.SILENT:||g" \
		-e "s|\$(CC) |\$(CC) ${CFLAGS} ${LDFLAGS} -Wall -Wextra |g" \
		-e "s| -O3 | |g" \
		|| die
}

src_configure() {
	local llvm_prefix="$(get_llvm_prefix -b)"

	export CC="${llvm_prefix}/bin/clang-${LLVM_SLOT}"
	export LLC="${llvm_prefix}/bin/llc"
	export LINK="${llvm_prefix}/bin/llvm-link"
}

src_compile() {
	emake -C src \
		  CC="${CC}" LLC="${LLC}" LINK="${LINK}" \
		  STRIP=":"
}

src_test() {
	./pil ./lib/test.l -bye + </dev/null 2>&1 \
		|| die "tests failed"
}

src_install() {
	local pil_home="/usr/lib/${PN}-${PIL}"
	dodir "${pil_home}"

	local -a inst_files=(
		./bin ./lib ./loc  # dirs
		./*.l              # extra libs
		./pil ./vip        # extra exes
	)
	cp -r "${inst_files[@]}" "${D}/${pil_home}/" || die

	dosym -r "${pil_home}" "/usr/lib/${PN}"
	dosym -r "${pil_home}" "/usr/share/${PN}"

	dosym -r "${pil_home}/bin/${PN}" "/usr/bin/${PN}"
	dosym -r "${pil_home}/bin/pil" "/usr/bin/${PIL}"
	dosym -r "${pil_home}/bin/pil" /usr/bin/pil

	dobashcomp ./lib/bash_completion
	doman ./man/man1/{picolisp,pil}.1

	docompress -x "/usr/share/doc/${PF}"
	dodoc -r ./doc/*
	einstalldocs
}
