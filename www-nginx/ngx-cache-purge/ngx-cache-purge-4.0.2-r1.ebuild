# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

MY_PN="ngx_cache_purge"

NGINX_MOD_OPENRESTY_TESTS=1
inherit nginx-module

DESCRIPTION="NGINX module allowing to purge the FastCGI, proxy, SCGI and uWSGI caches"
HOMEPAGE="https://github.com/nginx-modules/ngx_cache_purge"
SRC_URI="https://github.com/nginx-modules/${MY_PN}/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"
S=${WORKDIR}/${MY_PN}-${PV}

LICENSE="BSD-2"
SLOT="0"
KEYWORDS="~amd64 ~arm64"
IUSE="+http-fastcgi +http-proxy +http-scgi +http-uwsgi"
REQUIRED_USE="
	|| ( http-fastcgi http-proxy http-scgi http-uwsgi )
	test? ( http-proxy )
"

DEPEND="
	http-fastcgi? ( $(ngx_gen_dep http_fastcgi) )
	http-proxy? ( $(ngx_gen_dep http_proxy) )
	http-scgi? ( $(ngx_gen_dep http_scgi) )
	http-uwsgi? ( $(ngx_gen_dep http_uwsgi) )
"
RDEPEND="${DEPEND}"

src_prepare() {
	# Both tests require full NGINX sources, the latter also static NGINX
	rm t/native_helpers.t t/purge_runtime.t || die

	nginx-module_src_prepare
}

src_configure() {
	local mod
	for mod in fastcgi proxy scgi uwsgi; do
		ngx_usex_module "http-${mod}" "http_${mod}"
	done

	nginx-module_src_configure
}
