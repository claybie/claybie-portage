# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

LLVM_COMPAT=( 23 )

inherit cmake git-r3 llvm-r2

DESCRIPTION="LLVM Propeller profile generation utility"
HOMEPAGE="https://github.com/google/llvm-propeller"

EGIT_REPO_URI="https://github.com/google/llvm-propeller.git"
EGIT_BRANCH="main"

QUIPPER_COMMIT="f9eb05fcce80189c311a01341bb535a382d5d740"
QUIPPER_P="perf_data_converter-${QUIPPER_COMMIT}"

SRC_URI="
	https://github.com/google/perf_data_converter/archive/${QUIPPER_COMMIT}.tar.gz
		-> quipper-${QUIPPER_COMMIT}.tar.gz
"

LICENSE="Apache-2.0"
SLOT="0"
KEYWORDS=""

BDEPEND="
	>=dev-build/cmake-3.24
	dev-build/ninja
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
	')
"

DEPEND="
	$(llvm_gen_dep '
		llvm-core/clang:${LLVM_SLOT}
	')
	dev-cpp/abseil-cpp
	dev-libs/protobuf
	dev-libs/elfutils
	dev-libs/openssl
	virtual/zlib:=
"

RDEPEND="${DEPEND}"

pkg_setup() {
	llvm-r2_pkg_setup
}

src_unpack() {
	git-r3_src_unpack
	unpack "quipper-${QUIPPER_COMMIT}.tar.gz"
}

src_prepare() {
	cmake_src_prepare

	eapply "${FILESDIR}/0001-llvm-23-bbaddrmap-guid.patch"
	eapply "${FILESDIR}/0002-llvm-23-program-cfg-guid.patch"
	eapply "${FILESDIR}/0003-llvm-23-monolithic-link.patch"
	eapply "${FILESDIR}/0004-fix-densemap-initialization-llvm23.patch"
	eapply "${FILESDIR}/0005-fix-explicit-densemap-initialization-llvm23.patch"

	# Use the Gentoo system dependencies instead of upstream's
	# nested dependency downloads and builds.
	cp "${FILESDIR}/CMakeLists.txt" CMakeLists.txt ||
		die "Failed to install Gentoo CMake configuration"

	# The profile generator does not require the upstream test utilities.
	sed -i \
		'/# Build all CXX test utilities/,/# Build all CXX tests/d' \
		propeller/CMakeLists.txt ||
		die "Failed to disable unnecessary test utilities"
}

src_configure() {
	local llvm_bindir
	llvm_bindir="$(get_llvm_prefix -b)/bin"

	export CC="${llvm_bindir}/clang"
	export CXX="${llvm_bindir}/clang++"

	local mycmakeargs=(
		-DBUILD_TESTING=OFF
		-DLLVM_DIR="$(get_llvm_prefix -b)/lib/cmake/llvm"
		-DQUIPPER_SOURCE_DIR="${WORKDIR}/${QUIPPER_P}"
		-DCMAKE_INSTALL_LIBDIR="$(get_libdir)"
	)

	cmake_src_configure
}

src_install() {
	cmake_src_install
}
