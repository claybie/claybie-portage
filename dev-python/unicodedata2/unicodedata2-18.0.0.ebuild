# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{14,15} )
inherit distutils-r1 pypi

DESCRIPTION="Python Unicode database with updated Unicode data"
HOMEPAGE="https://github.com/fonttools/unicodedata2 https://pypi.org/project/unicodedata2/"
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

BDEPEND=">=dev-python/setuptools-77.0.1[${PYTHON_USEDEP}]"
