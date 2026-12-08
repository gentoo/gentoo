# Copyright 2017-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: meson.eclass
# @MAINTAINER:
# base-system@gentoo.org
# @SUPPORTED_EAPIS: 7 8
# @BLURB: common ebuild functions for meson-based packages
# @DESCRIPTION:
# This eclass contains the default phase functions for packages which
# use the meson build system.
#
# @EXAMPLE:
# Typical ebuild using meson.eclass:
#
# @CODE
# EAPI=8
#
# inherit meson
#
# ...
#
# src_configure() {
# 	local emesonargs=(
# 		$(meson_use qt5)
# 		$(meson_feature threads)
# 		$(meson_use bindist official_branding)
# 	)
# 	meson_src_configure
# }
#
# ...
#
# @CODE

case ${EAPI} in
	7|8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ -z ${_MESON_ECLASS} ]]; then
_MESON_ECLASS=1

inherit flag-o-matic multiprocessing ninja-utils python-utils-r1 sysroot toolchain-funcs
[[ ${EAPI} != 7 ]] && inherit rust-toolchain

# @ECLASS_VARIABLE: _MESON_MIN_ECLASS_VER
# @INTERNAL
# @DESCRIPTION:
# lowest version of meson supported by eclass
_MESON_MIN_ECLASS_VER=1.2.3

# @ECLASS_VARIABLE: MESON_MIN_VER
# @PRE_INHERIT
# @DEFAULT_UNSET
# @DESCRIPTION:
# Lowest Meson version supported by the package.

# @ECLASS_VARIABLE: BUILD_DIR
# @DEFAULT_UNSET
# @DESCRIPTION:
# Build directory, location where all generated files should be placed.
# If this isn't set, it defaults to ${WORKDIR}/${P}-build.

# @ECLASS_VARIABLE: MESON_BACKEND
# @PRE_INHERIT
# @DESCRIPTION:
# Meson backend generator to use. Must be either "ninja" or "none". The latter
# can be used if the ebuild has no effective src_compile (zero build edges).
: "${MESON_BACKEND:=ninja}"

# @ECLASS_VARIABLE: MESON_USE_PKGCONFIG
# @PRE_INHERIT
# @DESCRIPTION:
# Meson packages typically use pkg-config almost exclusively for dependency
# lookup. By default, add virtual/pkgconfig to BDEPEND. Set to "NO" to disable
# if a package does not have any dependencies to look up.
: "${MESON_USE_PKGCONFIG:=YES}"

# @ECLASS_VARIABLE: MESON_VERBOSE
# @USER_VARIABLE
# @DESCRIPTION:
# Set to OFF to disable verbose messages during compilation
: "${MESON_VERBOSE:=ON}"

# @ECLASS_VARIABLE: EMESON_BUILDTYPE
# @DESCRIPTION:
# The buildtype value to pass to meson setup.
: "${EMESON_BUILDTYPE=plain}"

# @ECLASS_VARIABLE: EMESON_SOURCE
# @DEFAULT_UNSET
# @DESCRIPTION:
# The location of the source files for the project; this is the source
# directory to pass to meson.
# If this isn't set, it defaults to ${S}

# @VARIABLE: emesonargs
# @DEFAULT_UNSET
# @DESCRIPTION:
# Optional meson arguments as Bash array; this should be defined before calling
# meson_src_configure, meson_add_machine_file, or meson_add_native_file.

# @VARIABLE: MYMESONARGS
# @DEFAULT_UNSET
# @DESCRIPTION:
# User-controlled environment variable containing arguments to be passed to
# meson in meson_src_configure.

# @VARIABLE: EMESON_SKIP_TEST_SUITES
# @DEFAULT_UNSET
# @DESCRIPTION:
# Array of test suites that should be skipped.

# @VARIABLE: EMESON_SKIP_TESTS
# @DEFAULT_UNSET
# @DESCRIPTION:
# Array of tests that should be skipped.

_meson_set_globals() {
	debug-print-function ${FUNCNAME} "$@"

	local ninjadep= pkgconfigdep=

	if [[ -n ${MESON_MIN_VER} ]]; then
		if ver_test "${_MESON_MIN_ECLASS_VER}" -gt "${MESON_MIN_VER}"; then
			eqawarn "\${MESON_MIN_VER} is not greater than ${_MESON_MIN_ECLASS_VER}, using eclass defaults"
			MESON_MIN_VER="${_MESON_MIN_ECLASS_VER}"
		fi
	else
		MESON_MIN_VER="${_MESON_MIN_ECLASS_VER}"
	fi

	case ${MESON_BACKEND} in
		ninja) ninjadep="${NINJA_DEPEND}" ;;
		none) ;;
		*) die "invalid MESON_BACKEND value '${MESON_BACKEND}' (permitted values are 'ninja' and 'none')";;
	esac

	case ${MESON_USE_PKGCONFIG} in
		YES) pkgconfigdep="virtual/pkgconfig" ;;
		NO) ;;
		*) die "invalid MESON_USE_PKGCONFIG value '${MESON_USE_PKGCONFIG}' (permitted values are 'YES' and 'NO')";;
	esac


	BDEPEND="
		>=dev-build/meson-${MESON_MIN_VER}
		${ninjadep}
		${pkgconfigdep}
	"
}
_meson_set_globals
unset -f _meson_set_globals

# @FUNCTION: _meson_format_array
# @INTERNAL
# @DESCRIPTION:
# Internal helper function used by meson_format_array.
_meson_format_array() {
	local arg args=()
	for arg; do
		arg="${arg//\\/\\\\}" # escape backslashes
		arg="${arg//$'\n'/\\n}" # convert newline to \n
		arg="${arg//\'/\\\'}" # escape single quotes
		args+=( "'${arg}'" )
	done
	local IFS=,
	printf '%s\n' "[${args[*]}]"
}

# @FUNCTION: meson_format_array
# @DESCRIPTION:
# Parses the command line flags and converts them into an array suitable for
# use in a cross file.
#
# Input: --single-quote=\' --double-quote=\" --dollar=\$ --backtick=\`
#        --backslash=\\ --full-word-double="Hello World"
#        --full-word-single='Hello World'
#        --full-word-backslash=Hello\ World
#        --simple --unicode-8=© --unicode-16=𐐷 --unicode-32=𐤅
#
# Output: ['--single-quote=\'', '--double-quote="', '--dollar=$',
#          '--backtick=`', '--backslash=\\', '--full-word-double=Hello World',
#          '--full-word-single=Hello World',
#          '--full-word-backslash=Hello World', '--simple', '--unicode-8=©',
#          '--unicode-16=𐐷', '--unicode-32=𐤅']
#
meson_format_array() {
	# Need eval to handle embedded quotes
	eval _meson_format_array "$@" || die
}

# @FUNCTION: _meson_get_machine_info
# @USAGE: <tuple>
# @RETURN: system/cpu_family/cpu variables
# @INTERNAL
# @DESCRIPTION:
# Translate toolchain tuple into machine values for meson.
_meson_get_machine_info() {
	local tuple=$1

	# system roughly corresponds to uname -s (lowercase)
	case ${tuple} in
		*-darwin*)       system=darwin ;;
		*-linux*)        system=linux ;;
		mingw*|*-mingw*) system=windows ;;
		*-solaris*)      system=sunos ;;
		*-gnu)           system=gnu ;;
	esac

	cpu_family=$(tc-arch "${tuple}")
	case ${cpu_family} in
		amd64) cpu_family=x86_64 ;;
		arm64) cpu_family=aarch64 ;;
		riscv)
			case ${tuple} in
				riscv32*) cpu_family=riscv32 ;;
				riscv64*) cpu_family=riscv64 ;;
			esac ;;
	esac

	# This may require adjustment based on CFLAGS
	cpu=${tuple%%-*}
}

# @FUNCTION: _meson_create_cross_file
# @RETURN: path to cross file
# @INTERNAL
# @DESCRIPTION:
# Creates a cross file. meson uses this to define settings for
# cross-compilers. This function is called from meson_src_configure.
_meson_create_cross_file() {
	local system cpu_family cpu
	_meson_get_machine_info "${CHOST}"

	local fn=${T}/meson.${CHOST}.${ABI}.ini
	local CFLAGS_ABI=CFLAGS_${ABI:-${DEFAULT_ABI}}

	if has rust-toolchain ${INHERITED}; then
		local LD_A=( $(tc-getCC) ${LDFLAGS} )
		local RUSTC=( rustc --target="$(rust_abi)" --codegen=linker="${LD_A[0]}" )
		LD_A=( "${LD_A[@]:1}" )
		[[ ${LD_A[@]} ]] && RUSTC+=( "${LD_A[@]/#/--codegen=link-arg=}" )
	else
		unset RUSTC
	fi

	cat > "${fn}" <<-EOF || die "failed to create cross file"
	[binaries]
	ar = $(meson_format_array "$(tc-getAR)")
	c = $(meson_format_array "$(tc-getCC)")
	cpp = $(meson_format_array "$(tc-getCXX)")
	exe_wrapper = '$(sysroot_make_run_prefixed)'
	fortran = $(meson_format_array "$(tc-getFC)")
	llvm-config = '$(tc-getPROG LLVM_CONFIG llvm-config)'
	nm = $(meson_format_array "$(tc-getNM)")
	objc = $(meson_format_array "$(tc-getPROG OBJC cc)")
	objcopy = $(meson_format_array "$(tc-getOBJCOPY)")
	objcpp = $(meson_format_array "$(tc-getPROG OBJCXX c++)")
	# TODO: Cleanup 'pkgconfig' and keep just 'pkg-config' once we require
	# >=1.3.0.
	pkgconfig = '$(tc-getPKG_CONFIG)'
	pkg-config = '$(tc-getPKG_CONFIG)'
	rust = $(meson_format_array "${RUSTC[@]@Q}")
	strip = $(meson_format_array "$(tc-getSTRIP)")
	windres = $(meson_format_array "$(tc-getRC)")

	[built-in options]
	c_args = $(meson_format_array "${CFLAGS} ${CPPFLAGS}")
	c_link_args = $(meson_format_array "${CFLAGS} ${LDFLAGS}")
	cpp_args = $(meson_format_array "${CXXFLAGS} ${CPPFLAGS}")
	cpp_link_args = $(meson_format_array "${CXXFLAGS} ${LDFLAGS}")
	fortran_args = $(meson_format_array "${FCFLAGS}")
	fortran_link_args = $(meson_format_array "${FCFLAGS} ${LDFLAGS}")
	objc_args = $(meson_format_array "${OBJCFLAGS} ${CPPFLAGS}")
	objc_link_args = $(meson_format_array "${OBJCFLAGS} ${LDFLAGS}")
	objcpp_args = $(meson_format_array "${OBJCXXFLAGS} ${CPPFLAGS}")
	objcpp_link_args = $(meson_format_array "${OBJCXXFLAGS} ${LDFLAGS}")

	[properties]
	needs_exe_wrapper = $(tc-is-cross-compiler && echo true || echo false)
	pkg_config_libdir = '${PKG_CONFIG_LIBDIR:-${EPREFIX}/usr/$(get_libdir)/pkgconfig}'
	bindgen_clang_arguments = $(meson_format_array "${!CFLAGS_ABI}")
	sys_root = '${SYSROOT}'

	[host_machine]
	system = '${system}'
	cpu_family = '${cpu_family}'
	cpu = '${cpu}'
	endian = '$(tc-endian "${CHOST}")'
	EOF

	echo "${fn}"
}

# @FUNCTION: _meson_create_native_file
# @RETURN: path to native file
# @INTERNAL
# @DESCRIPTION:
# Creates a native file. meson uses this to define settings for
# native compilers. This function is called from meson_src_configure.
_meson_create_native_file() {
	local system cpu_family cpu
	_meson_get_machine_info "${CBUILD}"

	local fn=${T}/meson.${CBUILD}.ini

	local LD_A=( $(tc-getBUILD_CC) ${BUILD_LDFLAGS} )
	local RUSTC=( rustc --codegen=linker="${LD_A[0]}" )
	LD_A=( "${LD_A[@]:1}" )
	[[ ${LD_A[@]} ]] && RUSTC+=( "${LD_A[@]/#/--codegen=link-arg=}" )

	cat > "${fn}" <<-EOF || die "failed to create native file"
	[binaries]
	ar = $(meson_format_array "$(tc-getBUILD_AR)")
	c = $(meson_format_array "$(tc-getBUILD_CC)")
	cpp = $(meson_format_array "$(tc-getBUILD_CXX)")
	fortran = $(meson_format_array "$(tc-getBUILD_PROG FC gfortran)")
	llvm-config = '$(tc-getBUILD_PROG LLVM_CONFIG llvm-config)'
	nm = $(meson_format_array "$(tc-getBUILD_NM)")
	objc = $(meson_format_array "$(tc-getBUILD_PROG OBJC cc)")
	objcopy = $(meson_format_array "$(tc-getBUILD_OBJCOPY)")
	objcpp = $(meson_format_array "$(tc-getBUILD_PROG OBJCXX c++)")
	# TODO: Cleanup 'pkgconfig' and keep just 'pkg-config' once we require
	# >=1.3.0.
	pkgconfig = '$(tc-getBUILD_PKG_CONFIG)'
	pkg-config = '$(tc-getBUILD_PKG_CONFIG)'
	rust = $(meson_format_array "${RUSTC[@]@Q}")
	strip = $(meson_format_array "$(tc-getBUILD_STRIP)")
	windres = $(meson_format_array "$(tc-getBUILD_PROG RC windres)")

	[built-in options]
	c_args = $(meson_format_array "${BUILD_CFLAGS} ${BUILD_CPPFLAGS}")
	c_link_args = $(meson_format_array "${BUILD_CFLAGS} ${BUILD_LDFLAGS}")
	cpp_args = $(meson_format_array "${BUILD_CXXFLAGS} ${BUILD_CPPFLAGS}")
	cpp_link_args = $(meson_format_array "${BUILD_CXXFLAGS} ${BUILD_LDFLAGS}")
	fortran_args = $(meson_format_array "${BUILD_FCFLAGS}")
	fortran_link_args = $(meson_format_array "${BUILD_FCFLAGS} ${BUILD_LDFLAGS}")
	objc_args = $(meson_format_array "${BUILD_OBJCFLAGS} ${BUILD_CPPFLAGS}")
	objc_link_args = $(meson_format_array "${BUILD_OBJCFLAGS} ${BUILD_LDFLAGS}")
	objcpp_args = $(meson_format_array "${BUILD_OBJCXXFLAGS} ${BUILD_CPPFLAGS}")
	objcpp_link_args = $(meson_format_array "${BUILD_OBJCXXFLAGS} ${BUILD_LDFLAGS}")

	[properties]
	needs_exe_wrapper = false
	pkg_config_libdir = '${BUILD_PKG_CONFIG_LIBDIR:-${EPREFIX}/usr/$(get_libdir)/pkgconfig}'

	[build_machine]
	system = '${system}'
	cpu_family = '${cpu_family}'
	cpu = '${cpu}'
	endian = '$(tc-endian "${CBUILD}")'
	EOF

	echo "${fn}"
}

# @FUNCTION: meson_add_machine_file
# @USAGE: <name> < <data>
# @DESCRIPTION:
# Appends --native-file or --cross-file to emesonargs with the data given via
# standard input. Assumes emesonargs has already been defined as an array.
meson_add_machine_file() {
	local file=${T}/meson.${CHOST}.${ABI}.${1}.ini
	cat > "${file}" || die

	if tc-is-cross-compiler || [[ ${ABI} != "${DEFAULT_ABI}" ]]; then
		emesonargs+=( --cross-file "${file}" )
	else
		emesonargs+=( --native-file "${file}" )
	fi
}

# @FUNCTION: meson_add_native_file
# @USAGE: <name> < <data>
# @DESCRIPTION:
# Appends --native-file (never --cross-file) to emesonargs with the data given
# via standard input. Assumes emesonargs has already been defined as an array.
meson_add_native_file() {
	# Ensure the filename is unique by including the target tuple and ABI.
	local name=${CHOST}.${ABI}.${1} CHOST=${CBUILD} ABI=${DEFAULT_ABI}
	meson_add_machine_file "${name}"
}

# @FUNCTION: meson_use
# @USAGE: <USE flag> [option name]
# @DESCRIPTION:
# Given a USE flag and meson project option, outputs a string like:
#
#   -Doption=true
#   -Doption=false
#
# If the project option is unspecified, it defaults to the USE flag.
meson_use() {
	usex "$1" "-D${2-$1}=true" "-D${2-$1}=false"
}

# @FUNCTION: meson_feature
# @USAGE: <USE flag> [option name]
# @DESCRIPTION:
# Given a USE flag and meson project option, outputs a string like:
#
#   -Doption=enabled
#   -Doption=disabled
#
# If the project option is unspecified, it defaults to the USE flag.
meson_feature() {
	usex "$1" "-D${2-$1}=enabled" "-D${2-$1}=disabled"
}

# @FUNCTION: setup_meson_src_configure
# @DESCRIPTION:
# Calculate the command line which meson should use, and other relevant
# variables. Invoke via "${MESONARGS[@]}" in the calling environment.
# This function is called from meson_src_configure.
setup_meson_src_configure() {
	MESONARGS=()
	if tc-is-lto; then
		# We want to connect -flto in *FLAGS to the dedicated meson option,
		# to ensure that meson has visibility into what the user set. Although
		# it is unlikely projects will check `get_option('b_lto')` and change
		# their behavior, individual targets which are broken with LTO can
		# disable it per target. Injecting via *FLAGS means that meson cannot
		# strip -flto from that target.
		MESONARGS+=( -Db_lto=true )

		# respect -flto value, e.g. -flto=8, -flto=thin
		local v=$(get-flag flto)
		case ${v} in
			thin)
				MESONARGS+=( -Db_lto_mode=thin )
				;;
			''|*[!0-9]*)
				;;
			*)
				MESONARGS+=( -Db_lto_threads=${v} )
				;;
		esac

		if has_version -b ">=dev-build/meson-1.10.0" ; then
			local v=$(get-flag -flto-incremental=)
			v=${v#-flto-incremental=}
			if [[ ${v} ]] ; then
				MESONARGS+=(
					-Db_thinlto_cache=true
					-Db_thinlto_cache_dir=${v}
				)
			fi
		fi

		# finally, remove it from *FLAGS to avoid passing it:
		# - twice, with potentially different values
		# - on excluded targets
		#
		# But first, localize all *FLAGS changes to this function -- since the
		# values are frozen into machine files for Meson's own use, but we
		# don't want to mess with other code in an ebuild (that runs outside of
		# meson) or repeated calls to meson_src_configure (for multilib
		# builds).
		local x
		for x in $(all-flag-vars); do
			local -x "${x}=${!x}"
		done
		filter-lto
	else
		# Prevent projects from enabling LTO by default.  In Gentoo, LTO is
		# enabled via setting *FLAGS appropriately.
		MESONARGS+=( -Db_lto=false )
	fi

	local BUILD_CFLAGS=${BUILD_CFLAGS}
	local BUILD_CPPFLAGS=${BUILD_CPPFLAGS}
	local BUILD_CXXFLAGS=${BUILD_CXXFLAGS}
	local BUILD_FCFLAGS=${BUILD_FCFLAGS}
	local BUILD_OBJCFLAGS=${BUILD_OBJCFLAGS}
	local BUILD_OBJCXXFLAGS=${BUILD_OBJCXXFLAGS}
	local BUILD_LDFLAGS=${BUILD_LDFLAGS}
	local BUILD_PKG_CONFIG_LIBDIR=${BUILD_PKG_CONFIG_LIBDIR}
	local BUILD_PKG_CONFIG_PATH=${BUILD_PKG_CONFIG_PATH}

	if tc-is-cross-compiler; then
		: "${BUILD_CFLAGS:=-O1 -pipe}"
		: "${BUILD_CXXFLAGS:=-O1 -pipe}"
		: "${BUILD_FCFLAGS:=-O1 -pipe}"
		: "${BUILD_OBJCFLAGS:=-O1 -pipe}"
		: "${BUILD_OBJCXXFLAGS:=-O1 -pipe}"
	else
		: "${BUILD_CFLAGS:=${CFLAGS}}"
		: "${BUILD_CPPFLAGS:=${CPPFLAGS}}"
		: "${BUILD_CXXFLAGS:=${CXXFLAGS}}"
		: "${BUILD_FCFLAGS:=${FCFLAGS}}"
		: "${BUILD_LDFLAGS:=${LDFLAGS}}"
		: "${BUILD_OBJCFLAGS:=${OBJCFLAGS}}"
		: "${BUILD_OBJCXXFLAGS:=${OBJCXXFLAGS}}"
		: "${BUILD_PKG_CONFIG_LIBDIR:=${PKG_CONFIG_LIBDIR}}"
		: "${BUILD_PKG_CONFIG_PATH:=${PKG_CONFIG_PATH}}"
	fi

	MESONARGS+=(
		--prefix "${EPREFIX}/usr"
		--libdir "$(get_libdir)"
		--sysconfdir "${EPREFIX}/etc"
	)

	case ${EAPI} in
		7|8)
			# legacy behavior: emulate econf
			MESONARGS+=( --localstatedir "${EPREFIX}/var/lib" )
			;;
		*)
			MESONARGS+=(
				# https://bugs.gentoo.org/878913
				# meson defaults for prefix=/usr, but with EPREFIX added
				# https://mesonbuild.com/Builtin-options.html
				--localstatedir "${EPREFIX}/var"
				--sharedstatedir "${EPREFIX}/var/lib"

				# https://bugs.gentoo.org/870019
				--auto-features disabled
			)
			;;
	esac

	MESONARGS+=(
		--wrap-mode nodownload
		--build.pkg-config-path "${BUILD_PKG_CONFIG_PATH}${BUILD_PKG_CONFIG_PATH:+:}${EPREFIX}/usr/share/pkgconfig"
		--pkg-config-path "${PKG_CONFIG_PATH}${PKG_CONFIG_PATH:+:}${EPREFIX}/usr/share/pkgconfig"
		--native-file "$(_meson_create_native_file)"

		# gcc[pch] is masked in profiles due to consistent bugginess
		# without forcing this off, some packages may fail too (like gjs,
		# bug #839549), but in any case, we don't want to bother attempting
		# this.
		-Db_pch=false

		# It's Gentoo policy to not have builds die on blanket -Werror, as it's
		# an upstream development matter. bug #754279.
		-Dwerror=false

		"${ltoflags[@]}"
	)

	if [[ ${MESON_BACKEND} != ninja ]]; then
		# Nondefault backend, so override it. In theory we could also skip
		# setting up toolchain files, since the purpose of the *none* backend
		# (the only other one currently supported) is for packages that have no
		# compile phase (e.g. pure data install).  However this would make
		# MESONARGS much more complicated to generate, and only affects
		# *redundancy* of C/C++ settings. We still need pkgconfig, cross
		# definitions, and even specifying compilers in case configure-time
		# probes are used to layout a configure_file output for copying to
		# ${D}, so probably not worth it.
		MESONARGS+=( -Dbackend="${MESON_BACKEND}" )
	fi

	if [[ -n ${EMESON_BUILDTYPE} ]]; then
		MESONARGS+=( -Dbuildtype="${EMESON_BUILDTYPE}" )
	fi

	if tc-is-cross-compiler || [[ "${ABI}" != "${DEFAULT_ABI}" ]]; then
		MESONARGS+=( --cross-file "$(_meson_create_cross_file)" )
	fi

	# Handle quoted whitespace
	eval "local -a MYMESONARGS=( ${MYMESONARGS} )"

	MESONARGS+=(
		# Arguments from ebuild
		"${emesonargs[@]}"

		# Arguments passed to this function
		"$@"

		# Arguments from user
		"${MYMESONARGS[@]}"
	)

	# Used by symbolextractor.py
	# https://bugs.gentoo.org/717720
	tc-export NM
	tc-getPROG READELF readelf >/dev/null

	# https://bugs.gentoo.org/721786
	export BOOST_INCLUDEDIR="${BOOST_INCLUDEDIR-${ESYSROOT}/usr/include}"
	export BOOST_LIBRARYDIR="${BOOST_LIBRARYDIR-${ESYSROOT}/usr/$(get_libdir)}"

	if has_version -b ">=dev-build/meson-1.12.2"; then
		local meson_minimum=$(meson introspect --minimum-meson-version "${EMESON_SOURCE:-${S}}/meson.build")
		if [[ -n ${meson_minimum} ]] && ver_test "${meson_minimum}" -gt "${MESON_MIN_VER}"; then
			eqawarn "QA Notice: dev-build/meson required version is ${MESON_MIN_VER} but meson.build uses ${meson_minimum}."
			eqawarn
			eqawarn "This requires MESON_MIN_VER=\"${meson_minimum}\"."
		fi
	fi
}

# @FUNCTION: meson_src_configure
# @USAGE: [extra meson arguments]
# @DESCRIPTION:
# This is the meson_src_configure function.
meson_src_configure() {
	debug-print-function ${FUNCNAME} "$@"

	[[ -n "${NINJA_DEPEND}" ]] || ewarn "Unknown value '${NINJA}' for \${NINJA}"

	BUILD_DIR="${BUILD_DIR:-${WORKDIR}/${P}-build}"

	# https://bugs.gentoo.org/625396
	python_export_utf8_locale

	# We do this outside the subshell and localize any variables the function
	# itself sets, because it can internally die. If it ran inside the subshell,
	# then after dying, `meson setup` still runs after "If you need support, [...]"
	# and logs the command line followed by "ERROR: Cannot find specified native file:"
	local NM READELF BOOST_INCLUDEDIR BOOST_LIBRARYDIR
	setup_meson_src_configure "$@"

	(
		MESONARGS+=(
			# Source directory
			"${EMESON_SOURCE:-${S}}"

			# Build directory
			"${BUILD_DIR}"
		)

		export -n {C,CPP,CXX,F,OBJC,OBJCXX,LD}FLAGS PKG_CONFIG_{LIBDIR,PATH}
		echo meson setup "${MESONARGS[@]}" >&2
		meson setup "${MESONARGS[@]}"
	)
	local rv=$?
	[[ ${rv} -eq 0 ]] || die -n "configure failed"
	return ${rv}
}

# @FUNCTION: meson_src_compile
# @USAGE: [extra ninja arguments]
# @DESCRIPTION:
# This is the meson_src_compile function.
meson_src_compile() {
	debug-print-function ${FUNCNAME} "$@"

	if [[ ${MESON_BACKEND} = none ]]; then
		# no build.ninja has been generated
		return
	fi

	pushd "${BUILD_DIR}" > /dev/null || die

	case ${MESON_VERBOSE} in
		OFF) NINJA_VERBOSE=OFF eninja "$@" ;;
		*) eninja "$@" ;;
	esac
	local rv=$?

	popd > /dev/null || die
	return ${rv}
}

# @FUNCTION: meson_src_test
# @USAGE: [extra meson test arguments]
# @DESCRIPTION:
# This is the meson_src_test function.
meson_src_test() {
	debug-print-function ${FUNCNAME} "$@"

	pushd "${BUILD_DIR}" > /dev/null || die

	local mesontestargs=(
		--print-errorlogs
		--num-processes "$(makeopts_jobs "${MAKEOPTS}")"
	)

	if [[ -n ${EMESON_SKIP_TEST_SUITES} || -n ${EMESON_SKIP_TESTS} ]]; then
		if has_version -b ">=dev-build/meson-1.12.0"; then
			mesontestargs+=( "${EMESON_SKIP_TEST_SUITES[@]/#/--no-suite=}" "${EMESON_SKIP_TESTS[@]/#/--exclude=}" )
		else
			local -a tests=()
			readarray -t tests < <(meson test --list -C "${BUILD_DIR}" "${EMESON_SKIP_TEST_SUITES[@]/#/--no-suite=}" 2>/dev/null )

			local test_index
			for test_index in "${!tests[@]}"; do
				local test_name="${tests[${test_index}]}"

				# Strip test suites while keeping subproject name to match --exclude behavior later on
				test_name="${test_name##* - }"
				# Override test name, cannot call test with pretty printed suites included
				tests[${test_index}]="${test_name}"

				# --exclude matches subproject:testname or testname
				if [[ ${EMESON_SKIP_TESTS[@]} =~ ${test_name} ]] || \
					[[ ${EMESON_SKIP_TESTS[@]} =~ ${test_name##*:} ]]; then
					unset tests[${test_index}]
				fi
			done

			# Handle case where you skip everything. Otherwise every test would run instead
			if [[ ${#tests[@]} -eq 0 ]]; then
				ewarn "Skipped all tests or no tests defined."
				return 0
			fi
		fi
	fi

	set -- meson test "${mesontestargs[@]}" "$@"
	if [[ -z ${tests[@]} ]]; then
		echo "$@" >&2
		"$@"
	else
		# Address ARGS_MAX for older meson test skipping
		# Note: meson doesn't append to testlog.txt on new invocations, so logs may be lost.
		printf '%s\0' "${tests[@]}" | xargs -0 -t "$@"
	fi
	local rv=$?
	[[ ${rv} -eq 0 ]] || die -n "tests failed"

	popd > /dev/null || die
	return ${rv}
}

# @FUNCTION: meson_install
# @USAGE: [extra meson install arguments]
# @DESCRIPTION:
# Calls meson install with suitable arguments
meson_install() {
	debug-print-function ${FUNCNAME} "$@"

	pushd "${BUILD_DIR}" > /dev/null || die

	local mesoninstallargs=(
		--destdir "${D}"
		--no-rebuild
		"$@"
	)

	set -- meson install "${mesoninstallargs[@]}"
	echo "$@" >&2
	"$@"
	local rv=$?
	[[ ${rv} -eq 0 ]] || die -n "install failed"

	popd > /dev/null || die
	return ${rv}
}

# @FUNCTION: meson_src_install
# @USAGE: [extra meson install arguments]
# @DESCRIPTION:
# This is the meson_src_install function.
meson_src_install() {
	debug-print-function ${FUNCNAME} "$@"

	meson_install "$@"
	einstalldocs
}

fi

EXPORT_FUNCTIONS src_configure src_compile src_test src_install
