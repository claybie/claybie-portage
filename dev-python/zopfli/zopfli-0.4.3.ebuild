# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{14,15} )
inherit distutils-r1 pypi

DESCRIPTION="Python bindings for Zopfli compression"
HOMEPAGE="https://github.com/fonttools/py-zopfli https://pypi.org/project/zopfli/"
LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="app-arch/zopfli:="
DEPEND="${RDEPEND}"
BDEPEND="dev-python/setuptools-scm[${PYTHON_USEDEP}]"

python_compile() {
	local -x USE_SYSTEM_ZOPFLI=1
	distutils-r1_python_compile
}
