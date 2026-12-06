# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{14,15} )
inherit distutils-r1 pypi

DESCRIPTION="A collection of pens for manipulating font outlines"
HOMEPAGE="https://github.com/robotools/fontPens https://pypi.org/project/fontPens/"
LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND=">=dev-python/fonttools-4.40[${PYTHON_USEDEP}]"
BDEPEND="dev-python/hatch-vcs[${PYTHON_USEDEP}]"
