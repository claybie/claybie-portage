# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{14,15} )
PYPI_PN=MutatorMath
inherit distutils-r1 pypi

DESCRIPTION="Interpolation of font data"
HOMEPAGE="https://github.com/LettError/MutatorMath https://pypi.org/project/MutatorMath/"
SRC_URI="$(pypi_sdist_url --no-normalize "${PYPI_PN}" "${PV}" .zip)"
S="${WORKDIR}/MutatorMath-${PV}"
LICENSE="BSD"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="
	dev-python/defcon[${PYTHON_USEDEP}]
	dev-python/fontmath[${PYTHON_USEDEP}]
	dev-python/fonttools[${PYTHON_USEDEP}]
"
BDEPEND="app-arch/unzip"
