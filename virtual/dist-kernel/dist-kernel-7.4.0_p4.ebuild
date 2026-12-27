# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Virtual to depend on Gentoo and CachyOS kernels."
SLOT="0/${PVR}"
[[ ${PV} != *_rc* ]] && KEYWORDS="~amd64"

RDEPEND="
	|| (
		~sys-kernel/gentoo-kernel-${PV}
		~sys-kernel/gentoo-kernel-bin-${PV}
		~sys-kernel/cachyos-kernel-${PV}
		~sys-kernel/cachyos-mainline-kernel-${PV}
	)
"
