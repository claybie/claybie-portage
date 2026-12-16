# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{14,15} )
inherit git-r3 multiprocessing python-single-r1

DESCRIPTION="CachyOS Proton compatibility tool for Steam (native libraries version)"
HOMEPAGE="https://github.com/CachyOS/proton-cachyos"
EGIT_REPO_URI="https://github.com/CachyOS/proton-cachyos.git"
EGIT_BRANCH="cachyos_11.0_20261203/main_native"
EGIT_COMMIT="7a3ff6b327224428b6097e3fe664d0ad049d7027"
# The "../wine" submodule resolves to CachyOS/wine, which is not publicly
# fetchable; the same commits are published as CachyOS/wine-cachyos.
EGIT_SUBMODULES=( '*' '-wine' )
_openblas_version="0.3.34"
_onnxruntime_version="1.14.1"
_onnxruntime_archive="onnxruntime-linux-x64-${_onnxruntime_version}.tgz"
SRC_URI="
	https://github.com/OpenMathLib/OpenBLAS/archive/v${_openblas_version}.tar.gz -> OpenBLAS-${_openblas_version}.tar.gz
	https://proton-archive.steamos.cloud/download/onnx/${_onnxruntime_archive}
"

LICENSE="BSD BSD-2 GPL-2+ LGPL-2.1+ MIT MPL-2.0 OFL-1.1 ZLIB"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+mnative mgeneric o2 +o3"
REQUIRED_USE="^^ ( mnative mgeneric ) ^^ ( o2 o3 ) ${PYTHON_REQUIRED_USE}"

RESTRICT="test network-sandbox"

RDEPEND="
	${PYTHON_DEPS}
	dev-libs/glib:2[abi_x86_32,abi_x86_64]
	dev-libs/gmp:0[abi_x86_32,abi_x86_64]
	dev-libs/jsoncpp:=[abi_x86_32,abi_x86_64]
	dev-libs/libgcrypt:0[abi_x86_32,abi_x86_64]
	dev-libs/libusb:1[abi_x86_32,abi_x86_64]
	dev-libs/libxml2:2[abi_x86_32,abi_x86_64]
	dev-libs/ocl-icd[abi_x86_32,abi_x86_64]
	dev-libs/wayland[abi_x86_32,abi_x86_64]
	media-libs/alsa-lib[abi_x86_32,abi_x86_64]
	media-libs/flac[abi_x86_32,abi_x86_64]
	media-libs/fontconfig[abi_x86_32,abi_x86_64]
	media-libs/freetype:2[abi_x86_32,abi_x86_64]
	media-libs/libglvnd[X,abi_x86_32,abi_x86_64]
	media-libs/libogg[abi_x86_32,abi_x86_64]
	media-libs/libpng:0[abi_x86_32,abi_x86_64]
	media-libs/libpulse[abi_x86_32,abi_x86_64]
	media-libs/libsdl2[abi_x86_32,abi_x86_64]
	media-libs/libtheora[abi_x86_32,abi_x86_64]
	media-libs/libvorbis[abi_x86_32,abi_x86_64]
	media-libs/libvpx[abi_x86_32,abi_x86_64]
	media-libs/libwebp[abi_x86_32,abi_x86_64]
	media-libs/opus[abi_x86_32,abi_x86_64]
	media-libs/speex[abi_x86_32,abi_x86_64]
	media-libs/speexdsp[abi_x86_32,abi_x86_64]
	media-libs/vulkan-loader[abi_x86_32,abi_x86_64]
	media-sound/mpg123[abi_x86_32,abi_x86_64]
	net-libs/gnutls[abi_x86_32,abi_x86_64]
	net-libs/libpcap[abi_x86_32,abi_x86_64]
	sys-apps/dbus[abi_x86_32,abi_x86_64]
	sys-libs/libunwind[abi_x86_32,abi_x86_64]
	virtual/blas
	virtual/lapack
	virtual/libudev[abi_x86_32,abi_x86_64]
	virtual/zlib[abi_x86_32,abi_x86_64]
	x11-libs/libX11[abi_x86_32,abi_x86_64]
	x11-libs/libXcomposite[abi_x86_32,abi_x86_64]
	x11-libs/libXcursor[abi_x86_32,abi_x86_64]
	x11-libs/libXext[abi_x86_32,abi_x86_64]
	x11-libs/libXfixes[abi_x86_32,abi_x86_64]
	x11-libs/libXi[abi_x86_32,abi_x86_64]
	x11-libs/libXinerama[abi_x86_32,abi_x86_64]
	x11-libs/libXrandr[abi_x86_32,abi_x86_64]
	x11-libs/libXrender[abi_x86_32,abi_x86_64]
	x11-libs/libXxf86vm[abi_x86_32,abi_x86_64]
	x11-libs/libxkbcommon[abi_x86_32,abi_x86_64]
"
DEPEND="
	${RDEPEND}
	app-arch/bzip2
	dev-libs/wayland-protocols
	media-libs/libjpeg-turbo[abi_x86_32,abi_x86_64]
	x11-base/xorg-proto
"
BDEPEND="
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		dev-python/afdko[${PYTHON_USEDEP}]
		dev-python/fonttools[${PYTHON_USEDEP}]
		dev-python/mako[${PYTHON_USEDEP}]
		dev-python/pefile[${PYTHON_USEDEP}]
	')
	dev-lang/rust[abi_x86_32]
	dev-build/autoconf
	dev-build/automake
	dev-build/cmake
	dev-build/libtool
	dev-build/meson
	dev-build/ninja
	dev-lang/perl
	dev-perl/JSON
	dev-util/mingw64-toolchain[abi_x86_32,abi_x86_64,bin-symlinks]
	dev-util/wayland-scanner
	>=dev-vcs/git-1.8.2.1[curl]
	media-gfx/fontforge
	net-misc/curl
	net-misc/wget
	net-misc/rsync
	sys-devel/bison
	sys-devel/flex
	sys-devel/gcc
	sys-devel/gettext
	dev-lang/nasm
	app-arch/unzip
	virtual/pkgconfig
"

python_check_deps() {
	python_has_version "dev-python/afdko[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/fonttools[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/mako[${PYTHON_USEDEP}]" &&
		python_has_version "dev-python/pefile[${PYTHON_USEDEP}]"
}

src_unpack() {
	git-r3_src_unpack

	local wine_commit
	wine_commit=$(git -C "${S}" rev-parse HEAD:wine) ||
		die "Unable to determine the pinned wine commit"

	# Submodule commits may not be on the Wine repository's default branch.
	local EGIT_BRANCH="" EGIT_COMMIT_DATE="" EGIT_MIN_CLONE_TYPE=mirror
	git-r3_fetch https://github.com/CachyOS/wine-cachyos.git "${wine_commit}" \
		"${CATEGORY}/${PN}/${SLOT%/*}/wine"
	git-r3_checkout https://github.com/CachyOS/wine-cachyos.git "${S}/wine" \
		"${CATEGORY}/${PN}/${SLOT%/*}/wine"

	unpack "OpenBLAS-${_openblas_version}.tar.gz"
	unpack "${_onnxruntime_archive}"
	[[ -f ${WORKDIR}/onnxruntime-linux-x64-${_onnxruntime_version}/include/onnxruntime_cxx_api.h &&
	   -f ${WORKDIR}/onnxruntime-linux-x64-${_onnxruntime_version}/lib/libonnxruntime.so ]] ||
		die "ONNX Runtime archive is missing its header or shared library"
}

pkg_setup() {
	python-single-r1_pkg_setup
}

src_prepare() {
	default

	local ffmpeg_vulkan="ffmpeg/libavutil/hwcontext_vulkan.c"
	[[ $(grep -Fxc 'static const VulkanOptExtension optional_device_exts[] = {' "${ffmpeg_vulkan}") == 1 ]] ||
		die "Upstream FFmpeg Vulkan extension list changed; update this ebuild"
	sed -i '/^static const VulkanOptExtension optional_device_exts\[\] = {$/i #ifndef VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME\n#define VK_KHR_PORTABILITY_SUBSET_EXTENSION_NAME "VK_KHR_portability_subset"\n#endif\n' \
		"${ffmpeg_vulkan}" || die

	# Piper phonemize is now built separately.
	local phonemize_cmake="piper-phonemize/CMakeLists.txt"
	[[ $(grep -Fxc '        CMAKE_ARGS -DCMAKE_POSITION_INDEPENDENT_CODE:BOOL=ON' "${phonemize_cmake}") == 1 ]] ||
		die "Upstream Piper phonemize espeak configuration changed"
	sed -i '/^        CMAKE_ARGS -DCMAKE_POSITION_INDEPENDENT_CODE:BOOL=ON$/a\        CMAKE_ARGS -DCMAKE_INSTALL_LIBDIR:STRING=lib' \
		"${phonemize_cmake}" || die

	# Native target triples differ from Proton's library directory names.
	[[ $(grep -Fc '$(x86_64-unix_TARGET)' Makefile.in) == 5 ]] ||
		die "Upstream Piper library layout changed; update this ebuild"
	sed -i \
		-e '/^$(OBJ)\/\.piper-phonemize-x86_64-post-build:/,/^$/s/$(x86_64-unix_TARGET)/$(x86_64-unix_LIBDIR)/g' \
		-e '/^$(OBJ)\/\.piper-x86_64-post-build:/,/^$/s/$(x86_64-unix_TARGET)/$(x86_64-unix_LIBDIR)/g' \
		Makefile.in || die

	local protonfixes_make="protonfixes/Makefile"
	[[ $(grep -Fc 'curl -L "https://github.com/QaidVoid/zenity-rs/releases/download/v$(ZENITY_RS_VER)/zenity-rs-$(TARGET_ARCH_unix)-linux" --output zenity-rs' "${protonfixes_make}") == 1 ]] ||
		die "Upstream Protonfixes zenity download changed; update this ebuild"
	sed -i '/curl -L "https:\/\/github.com\/QaidVoid\/zenity-rs\/releases\/download/s|curl -L |curl -fL |; /curl -fL "https:\/\/github.com\/QaidVoid\/zenity-rs\/releases\/download/s|$| \&\& \\\n\techo "$(ZENITY_RS_$(TARGET_ARCH_unix)_SHA256)  zenity-rs" \| sha256sum -c -|' \
		"${protonfixes_make}" || die

	# glslang's SPIR-V builder uses uint32_t without including its definition.
	local glslang_header="glslang/SPIRV/SpvBuilder.h"
	[[ -f ${glslang_header} ]] || die "Missing glslang SPIR-V builder header"
	if ! grep -Eq '^#include[[:space:]]*<(stdint\.h|cstdint)>' "${glslang_header}"; then
		[[ $(grep -Fxc '#include "Logger.h"' "${glslang_header}") == 1 ]] ||
			die "Upstream glslang header changed; update this ebuild"
		sed -i '/^#include "Logger.h"$/i #include <stdint.h>' "${glslang_header}" || die
	fi

	# strchr preserves the const qualification of make->module with C23 headers.
	[[ $(grep -Fxc '    char *p, *spec_file = NULL;' wine/tools/makedep.c) == 1 ]] ||
		die "Upstream Wine makedep declaration changed; update this ebuild"
	sed -i 's/^    char \*p, \*spec_file = NULL;$/    const char *p;\n    char *spec_file = NULL;/' \
		wine/tools/makedep.c || die
	[[ $(grep -Fxc "        char *sep = strchr( value, ':' );" wine/tools/winebuild/parser.c) == 1 ]] ||
		die "Upstream Wine parser declaration changed; update this ebuild"
	sed -i "s/^        char \\*sep = strchr( value, ':' );$/        const char *sep = strchr( value, ':' );/" \
		wine/tools/winebuild/parser.c || die
	[[ $(grep -Fxc '    char *version;' wine/tools/winegcc/winegcc.c) == 1 ]] ||
		die "Upstream Winegcc declaration changed; update this ebuild"
	sed -i 's/^    char \*version;$/    const char *version;/' \
		wine/tools/winegcc/winegcc.c || die

	# getenv and strtol return char pointers.
	[[ $(grep -Fxc '    const char *env_override = getenv("WINE_CPU_TOPOLOGY");' wine/dlls/ntdll/unix/system.c) == 1 ]] ||
		die "Upstream Wine CPU override changed; update this ebuild"
	sed -i 's/^    const char \*env_override = getenv("WINE_CPU_TOPOLOGY");$/    char *env_override = getenv("WINE_CPU_TOPOLOGY");/' \
		wine/dlls/ntdll/unix/system.c || die

	# Address-space limits are passed to allocation routines as void pointers.
	[[ $(grep -Fxc '    const void *effective_user_space_limit = !is_win64 && wine_allocs_2g_limit ?' wine/dlls/ntdll/unix/virtual.c) == 1 ]] ||
		die "Upstream Wine address-space limit changed; update this ebuild"
	sed -i 's/^    const void \*effective_user_space_limit = /    void *effective_user_space_limit = /' \
		wine/dlls/ntdll/unix/virtual.c || die

	local wine_env="wine/dlls/ntdll/unix/env.c"
	grep -A8 '^static NTSTATUS open_nls_data_file(' "${wine_env}" | grep -Fxq '    char *p;' ||
		die "Upstream Wine NLS parser changed; update this ebuild"
	grep -A2 '^static void set_process_name(' "${wine_env}" | grep -Fxq '    char *p;' ||
		die "Upstream Wine process name parser changed; update this ebuild"
	[[ $(grep -Fxc "    char *end = strchr( name, '=' );" "${wine_env}") == 1 ]] ||
		die "Upstream Wine environment parser changed; update this ebuild"
	sed -i \
		-e '/^static NTSTATUS open_nls_data_file(/,/^}/s/^    char \*p;$/    const char *p;/' \
		-e '/^static void set_process_name(/,/^}/s/^    char \*p;$/    const char *p;/' \
		-e "s/^    char \\*end = strchr( name, '=' );$/    const char *end = strchr( name, '=' );/" \
		"${wine_env}" || die

	# config_dir is allocated by Wine's loader, despite its const-qualified API.
	[[ $(grep -Fxc "        if ((p = strrchr( config_dir, '/' )) && p != config_dir)" wine/dlls/ntdll/unix/server.c) == 1 ]] ||
		die "Upstream Wine configuration directory handling changed; update this ebuild"
	sed -i "s|strrchr( config_dir, '/' )|strrchr( (char *)config_dir, '/' )|" \
		wine/dlls/ntdll/unix/server.c || die

	local wine_process="wine/dlls/kernelbase/process.c"
	[[ $(grep -Fxc '    WCHAR *p, *tidy_cmdline = cmd_line, *orig_app_name = NULL;' "${wine_process}") == 1 ]] ||
		die "Upstream Wine process creation declarations changed; update this ebuild"
	[[ $(grep -Fxc '        WCHAR exe_path[MAX_PATH], *p;' "${wine_process}") == 1 ]] ||
		die "Upstream Wine launcher declarations changed; update this ebuild"
	sed -i \
		-e 's/^    WCHAR \*p, \*tidy_cmdline = cmd_line, \*orig_app_name = NULL;$/    const WCHAR *p;\n    WCHAR *tidy_cmdline = cmd_line, *orig_app_name = NULL;/' \
		-e 's/^        WCHAR exe_path\[MAX_PATH\], \*p;$/        WCHAR exe_path[MAX_PATH];\n        const WCHAR *p;/' \
		"${wine_process}" || die

	# framebuffer_textures is an embedded array, so its address is never null.
	grep -Eq '^[[:space:]]*GLuint[[:space:]]+framebuffer_textures\[8\];' wine/include/wine/opengl_driver.h ||
		die "Upstream Wine framebuffer texture layout changed; update this ebuild"
	[[ $(grep -Fxc '    assert( ctx->base.share->framebuffer_textures );' wine/dlls/opengl32/unix_wgl.c) == 1 ]] ||
		die "Upstream Wine framebuffer assertion changed; update this ebuild"
	sed -i '/^    assert( ctx->base.share->framebuffer_textures );$/d' \
		wine/dlls/opengl32/unix_wgl.c || die

	[[ $(grep -Fxc '    char *ent_name, *model_path, *best_match, *delim, *appid = getenv("SteamAppId");' wine/dlls/windows.media.speech/unixlib.c) == 1 ]] ||
		die "Upstream Wine speech model declarations changed; update this ebuild"
	sed -i 's/^    char \*ent_name, \*model_path, \*best_match, \*delim, \*appid = getenv("SteamAppId");$/    const char *delim;\n    char *ent_name, *model_path, *best_match, *appid = getenv("SteamAppId");/' \
		wine/dlls/windows.media.speech/unixlib.c || die

	# glibc may already define these as C23 const-preserving macros.
	[[ $(grep -Fxc '#define wcschr(str,ch)     ntdll_wcschr(str,ch)' wine/include/wine/unixlib.h) == 1 ]] ||
		die "Upstream Wine wide-character macros changed; update this ebuild"
	sed -i '/^#define wcschr(str,ch)     ntdll_wcschr(str,ch)$/i #undef wcschr\n#undef wcsrchr\n#undef wcspbrk' \
		wine/include/wine/unixlib.h || die

	local wine_transform="wine/dlls/winegstreamer/wg_transform.c"
	[[ $(grep -Fxc 'static NTSTATUS copy_video_buffer(GstBuffer *buffer, GstVideoInfo *src_video_info,' "${wine_transform}") == 1 ]] ||
		die "Upstream Wine GStreamer copy helper changed; update this ebuild"
	[[ $(grep -Fxc '        GstVideoInfo *dst_video_info, guint padding_bottom, enum wg_transform_edge_replication edge_replication,' "${wine_transform}") == 1 ]] ||
		die "Upstream Wine GStreamer destination helper changed; update this ebuild"
	sed -i \
		-e 's/^static NTSTATUS copy_video_buffer(GstBuffer \*buffer, GstVideoInfo \*src_video_info,$/static NTSTATUS copy_video_buffer(GstBuffer *buffer, const GstVideoInfo *src_video_info,/' \
		-e 's/^        GstVideoInfo \*dst_video_info, guint padding_bottom, enum wg_transform_edge_replication edge_replication,$/        const GstVideoInfo *dst_video_info, guint padding_bottom, enum wg_transform_edge_replication edge_replication,/' \
		"${wine_transform}" || die

	[[ $(grep -Fxc '    struct cursor_font_fallback *fallback;' wine/dlls/winex11.drv/mouse.c) == 1 ]] ||
		die "Upstream Wine cursor fallback declaration changed; update this ebuild"
	sed -i 's/^    struct cursor_font_fallback \*fallback;$/    const struct cursor_font_fallback *fallback;/' \
		wine/dlls/winex11.drv/mouse.c || die

	[[ $(grep -Fxc 'UNIX_LIBS = $(OPENCL_LIBS)' wine/dlls/opencl/Makefile.in) == 1 ]] ||
		die "Upstream Wine OpenCL link rule changed; update this ebuild"
	sed -i 's|^UNIX_LIBS = $(OPENCL_LIBS)$|UNIX_LIBS = $(OPENCL_LIBS) -lOpenCL|' \
		wine/dlls/opencl/Makefile.in || die

	# Host Wine tools are shared by both builds and need their own NLS files.
	[[ $(grep -Fxc '	$$(MAKE) __tooldeps__' make/rules-wine-tools.mk) == 1 ]] ||
		die "Upstream Wine tools build changed; update this ebuild"
	sed -i 's|^	$$(MAKE) __tooldeps__$|	$$(MAKE) __tooldeps__ nls/all|' \
		make/rules-wine-tools.mk || die

	# Gentoo's 32-bit libraries are in /usr/lib, not /usr/lib32.
	grep -q '^i386-unix_LIBDIR_ARCH := lib32$' make/rules-common.mk ||
		die "Upstream 32-bit library layout changed; update this ebuild"
	grep -q 'i386_PKG_CONFIG_LIBDIR="/usr/lib32/pkgconfig' make/rules-common.mk ||
		die "Upstream 32-bit pkg-config layout changed; update this ebuild"
	sed -i \
		-e 's|i386-unix_LIBDIR_ARCH := lib32|i386-unix_LIBDIR_ARCH := lib|' \
		-e 's|i386_PKG_CONFIG_LIBDIR="/usr/lib32/pkgconfig|i386_PKG_CONFIG_LIBDIR="/usr/lib/pkgconfig|' \
		make/rules-common.mk || die

	# Proton needs libsoup's C library.
	grep -q '^LIBSOUP_MESON_ARGS = \\$' Makefile.in ||
		die "Upstream libsoup build options changed; update this ebuild"
	sed -i \
		's|^LIBSOUP_MESON_ARGS = \\$|LIBSOUP_MESON_ARGS = -Dintrospection=disabled -Dvapi=disabled \\|' \
		Makefile.in || die

	# Tests are not needed for Proton and may fail with newer compilers.
	grep -q '^GSTREAMER_MESON_ARGS := \\$' Makefile.in ||
		die "Upstream GStreamer build options changed; update this ebuild"
	sed -i \
		's|^GSTREAMER_MESON_ARGS := \\$|GSTREAMER_MESON_ARGS := -Dtests=disabled \\|' \
		Makefile.in || die

	# CMake can otherwise select a host-architecture JsonCpp package for i386.
	[[ $(grep -Fxc 'OPENXR_CMAKE_ARGS = -DHAVE_FILESYSTEM_WITHOUT_LIB=0' Makefile.in) == 1 ]] ||
		die "Upstream OpenXR CMake options changed; update this ebuild"
	sed -i '/^OPENXR_CMAKE_ARGS = -DHAVE_FILESYSTEM_WITHOUT_LIB=0$/a OPENXR_CMAKE_ARGS += -DCMAKE_DISABLE_FIND_PACKAGE_jsoncpp=TRUE -DBUILD_WITH_SYSTEM_JSONCPP=ON\nOPENXR_i386_CMAKE_ARGS = -DJsonCpp_LIBRARY=/usr/lib/libjsoncpp.so\nOPENXR_x86_64_CMAKE_ARGS = -DJsonCpp_LIBRARY=/usr/lib64/libjsoncpp.so' \
		Makefile.in || die

	# Gentoo linker flags target ELF, not MinGW's PE linker.
	grep -Fq '    LDFLAGS="$$($(2)_$(3)-$(4)_LIBFLAGS) $$($(2)_$(3)_LIBFLAGS) $$($(2)_LDFLAGS) $$($(3)_LDFLAGS) $$(LDFLAGS)"' make/rules-common.mk ||
		die "Upstream linker flag handling changed; update this ebuild"
	[[ $(grep -Fc '$$($(2)_$(3)_CFLAGS) $$(LDFLAGS))]' make/rules-meson.mk) == 2 ]] ||
		die "Upstream Meson linker flag handling changed; update this ebuild"
	sed -i '/^    LDFLAGS=/s|$$(LDFLAGS)|$$(if $$(filter unix,$(4)),$$(PROTON_UNIX_LDFLAGS))|' \
		make/rules-common.mk || die
	sed -i '/^\(c\|cpp\)_link_args = /s|$$(LDFLAGS)|$$(if $$(filter unix,$(4)),$$(PROTON_UNIX_LDFLAGS))|' \
		make/rules-meson.mk || die

	[[ $(grep -Fxc '	      --buildtype=plain \' make/rules-meson.mk) == 1 ]] ||
		die "Upstream Meson configuration changed; update this ebuild"
	sed -i '/^[[:space:]]*--buildtype=plain \\$/a\	      -Db_lto=false \\' \
		make/rules-meson.mk || die
	[[ $(grep -Fxc '	    -DCMAKE_BUILD_TYPE=plain \' make/rules-cmake.mk) == 1 ]] ||
		die "Upstream CMake configuration changed; update this ebuild"
	sed -i '/^[[:space:]]*-DCMAKE_BUILD_TYPE=plain \\$/a\	    -DCMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF \\' \
		make/rules-cmake.mk || die
}

proton_build_env() {
	local cpu_flags rust_cpu opt_level
	if use mnative; then
		cpu_flags="-march=native"
		rust_cpu="native"
	else
		cpu_flags="-mtune=generic"
		rust_cpu="generic"
	fi
	if use o2; then
		opt_level=2
	else
		opt_level=3
	fi

	# Proton may build successfully but still fail with LTO enabled for some objects.
	export CFLAGS="${cpu_flags} -O${opt_level} -pipe -fno-lto"
	export CXXFLAGS="${CFLAGS}" FCFLAGS="${CFLAGS}" FFLAGS="${CFLAGS}"
	export CPPFLAGS="" LDFLAGS=""
	export RUSTFLAGS="-C target-cpu=${rust_cpu} -C opt-level=${opt_level} -C lto=off"
	unset CARGO_ENCODED_RUSTFLAGS
	export CARGO_PROFILE_RELEASE_LTO=false CARGO_PROFILE_DEV_LTO=false
	export CARGO_PROFILE_TEST_LTO=false CARGO_PROFILE_BENCH_LTO=false
}

src_configure() {
	proton_build_env
	local wrapper_dir="${T}/proton-wrappers"
	local tool target mode as_mode ld_mode strip_mode
	mkdir -p "${wrapper_dir}" "${WORKDIR}/build" || die
	ln -s "${PYTHON}" "${wrapper_dir}/python3" || die
	ln -s "$(command -v gcc)" "${wrapper_dir}/cc" || die
	ln -s "$(command -v pkg-config)" "${wrapper_dir}/i686-pc-linux-gnu-pkg-config" || die
	ln -s "$(command -v pkg-config)" "${wrapper_dir}/x86_64-pc-linux-gnu-pkg-config" || die

	for target in i686 x86_64; do
		if [[ ${target} == i686 ]]; then
			mode=-m32
			as_mode=--32
			ld_mode="-m elf_i386"
			strip_mode="-F elf32-i386"
		else
			mode=-m64
			as_mode=--64
			ld_mode="-m elf_x86_64"
			strip_mode="-F elf64-x86-64"
		fi
		for tool in gcc g++; do
			printf '#!/bin/sh\nexec "%s" %s "$@"\n' \
				"$(command -v "${tool}")" "${mode}" \
				> "${wrapper_dir}/${target}-pc-linux-gnu-${tool}" || die
			chmod +x "${wrapper_dir}/${target}-pc-linux-gnu-${tool}" || die
		done
		for tool in ar ranlib nm; do
			ln -s "$(command -v "${tool}")" \
				"${wrapper_dir}/${target}-pc-linux-gnu-${tool}" || die
		done
		for tool in as ld strip; do
			case ${tool} in
				as) mode=${as_mode} ;;
				ld) mode=${ld_mode} ;;
				strip) mode=${strip_mode} ;;
			esac
			printf '#!/bin/sh\nexec "%s" %s "$@"\n' \
				"$(command -v "${tool}")" "${mode}" \
				> "${wrapper_dir}/${target}-pc-linux-gnu-${tool}" || die
			chmod +x "${wrapper_dir}/${target}-pc-linux-gnu-${tool}" || die
		done
	done
	export PATH="${wrapper_dir}:${PATH}"

	export CARGO_HOME="${T}/cargo"
	export CARGO_NET_GIT_FETCH_WITH_CLI=true
	export PKG_CONFIG_SYSTEM_LIBRARY_PATH="/usr/lib:/usr/lib64:/lib:/lib64${PKG_CONFIG_SYSTEM_LIBRARY_PATH:+:${PKG_CONFIG_SYSTEM_LIBRARY_PATH}}"
	unset PKG_CONFIG_ALLOW_SYSTEM_LIBS
	cd "${S}/gst-plugins-rs" || die
	cargo fetch --locked --target i686-unknown-linux-gnu || die
	cargo fetch --locked --target x86_64-unknown-linux-gnu || die

	cd "${WORKDIR}/build" || die
	ROOTLESS_CONTAINER=0 "${S}/configure.sh" \
		--container-engine=none \
		--build-name=Proton-CachyOS-Native-11.0-20261203 || die
}

src_compile() {
	proton_build_env
	local jobs
	jobs=$(get_nproc) || die "Unable to determine available processing units"
	export PATH="${T}/proton-wrappers:${PATH}"
	export CARGO_HOME="${T}/cargo"
	export CARGO_NET_GIT_FETCH_WITH_CLI=true
	export PKG_CONFIG_SYSTEM_LIBRARY_PATH="/usr/lib:/usr/lib64:/lib:/lib64${PKG_CONFIG_SYSTEM_LIBRARY_PATH:+:${PKG_CONFIG_SYSTEM_LIBRARY_PATH}}"
	unset PKG_CONFIG_ALLOW_SYSTEM_LIBS

	# Gentoo's BLAS virtuals do not supply a 32-bit ABI on amd64.
	emake -j"${jobs}" -C "${WORKDIR}/OpenBLAS-${_openblas_version}" \
		BINARY=32 TARGET=PRESCOTT NOFORTRAN=1 NO_SHARED=1 \
		USE_THREAD=0 USE_LOCKING=1 NEED_PIC=1 \
		CC=i686-pc-linux-gnu-gcc HOSTCC=gcc shared
	local blas="${WORKDIR}/OpenBLAS-${_openblas_version}/libopenblas.a"
	[[ -f ${blas} ]] || die "32-bit OpenBLAS archive was not built"

	cd "${WORKDIR}/build" || die
	local PROTON_UNIX_LDFLAGS="${LDFLAGS}"
	export PROTON_UNIX_LDFLAGS
	local LDFLAGS=""
	export LDFLAGS

	# Wine probes host devices while generating the default prefix.
	local -x SANDBOX_PREDICT="${SANDBOX_PREDICT}"
	local device
	addpredict /dev/dri/
	addpredict /dev/input/
	addpredict /dev/bus/usb/
	addpredict /dev/udmabuf
	for device in /dev/hidraw*; do
		[[ -c ${device} ]] && addpredict "${device}"
	done

	emake -j1 J=1 SUBJOBS="${jobs}" \
		"KALDI_i386_CMAKE_ARGS=-DBLAS_LIBRARIES=${blas} -DLAPACK_LIBRARIES=${blas}" \
		"PIPER_PHONEMIZE_x86_64_CMAKE_ARGS=-DONNXRUNTIME_DIR=${WORKDIR}/onnxruntime-linux-x64-${_onnxruntime_version}" \
		dist
}

src_install() {
	local compatdir="/usr/share/steam/compatibilitytools.d/Proton-CachyOS-Native-11.0-20261203"
	dodir "${compatdir}"
	cp -a "${WORKDIR}/build/dist/." "${ED}${compatdir}/" || die
}

pkg_postinst() {
	elog "Proton-CachyOS-Native-11.0-20261203 has been added to Steam."
	elog "If you encounter problems with online games, or games using anti-cheat,"
	elog "try switching to a SLR version of Proton."
}
