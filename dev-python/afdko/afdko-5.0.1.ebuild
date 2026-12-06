# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=scikit-build-core
PYTHON_COMPAT=( python3_{14,15} )
inherit distutils-r1 pypi

DESCRIPTION="Adobe Font Development Kit for OpenType"
HOMEPAGE="https://github.com/adobe-type-tools/afdko https://pypi.org/project/afdko/"
_antlr_commit="df4d68c09cdef73e023b8838a8bc7ca4dff1d1de"
SRC_URI+=" https://github.com/antlr/antlr4/archive/${_antlr_commit}.tar.gz -> antlr4-${_antlr_commit}.tar.gz"
LICENSE="Apache-2.0 BSD"
SLOT="0"
KEYWORDS="~amd64"
RESTRICT="test"

RDEPEND="
	app-arch/brotli[python,${PYTHON_USEDEP}]
	>=dev-python/booleanoperations-0.9.0[${PYTHON_USEDEP}]
	>=dev-python/defcon-0.10.3[${PYTHON_USEDEP}]
	>=dev-python/fontmath-0.9.4[${PYTHON_USEDEP}]
	>=dev-python/fonttools-4.59.0[${PYTHON_USEDEP}]
	>=dev-python/lxml-6.0.0[${PYTHON_USEDEP}]
	>=dev-python/tqdm-4.66.1[${PYTHON_USEDEP}]
	>=dev-python/ufonormalizer-0.6.2[${PYTHON_USEDEP}]
	>=dev-python/ufoprocessor-1.13.1[${PYTHON_USEDEP}]
	dev-python/unicodedata2[${PYTHON_USEDEP}]
	dev-python/zopfli[${PYTHON_USEDEP}]
	dev-libs/libxml2:=
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-build/cmake
	dev-build/ninja
	dev-python/cython[${PYTHON_USEDEP}]
	dev-python/setuptools-scm[${PYTHON_USEDEP}]
"

src_prepare() {
	grep -qx 'add_subdirectory(LibXml2)' third_party/CMakeLists.txt ||
		die "Upstream libxml2 integration changed"
	grep -qx 'add_subdirectory(third_party)' CMakeLists.txt ||
		die "Upstream libxml2 integration changed"
	sed -i '/^add_subdirectory(LibXml2)$/d' \
		third_party/CMakeLists.txt || die
	sed -i '/^add_subdirectory(third_party)$/i find_package(LibXml2 REQUIRED MODULE)' \
		CMakeLists.txt || die
	distutils-r1_src_prepare
}

python_configure_all() {
	DISTUTILS_ARGS=(
		"-DFETCHCONTENT_SOURCE_DIR_ANTLR4-RUNTIME=${WORKDIR}/antlr4-${_antlr_commit}"
		-DFETCHCONTENT_FULLY_DISCONNECTED=ON
	)
}
