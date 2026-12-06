# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{14,15} )
inherit distutils-r1 pypi

DESCRIPTION="Tools for performing arithmetic on font data"
HOMEPAGE="https://github.com/robotools/fontMath https://pypi.org/project/fontMath/"
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="dev-python/fonttools[${PYTHON_USEDEP}]"
BDEPEND="dev-python/setuptools-scm[${PYTHON_USEDEP}]"
