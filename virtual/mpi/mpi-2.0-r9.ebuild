# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual for Message Passing Interface (MPI) v2.0 implementation"

SLOT="0"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~ppc ~ppc64 ~riscv ~sparc ~x86"
IUSE="cxx fortran romio threads nullmpi"

RDEPEND="|| (
	>=sys-cluster/openmpi-4.1.2[cxx(-)?,fortran?,romio?,threads(+)?]
	>=sys-cluster/mpich-3.4.3[cxx?,fortran?,romio?,threads?]
	sys-cluster/native-mpi
	nullmpi? ( sys-cluster/nullmpi[cxx(-)?,fortran(-)?,romio(-)?,threads(-)?] )
)"
