PORTNAME=	ai-edge-litert
DISTVERSION=	2.5.0
CATEGORIES=	devel python
PKGNAMEPREFIX=	${PYTHON_PKGNAMEPREFIX}

MAINTAINER=	ports@FreeBSD.org
COMMENT=	Apache LiteRT (TensorFlow Lite) Python interpreter, statically linked
WWW=		https://github.com/google-ai-edge/LiteRT

LICENSE=	APACHE20
LICENSE_FILE=	${WRKSRC}/LICENSE

LIB_DEPENDS=	libflatbuffers.so:devel/flatbuffers

BUILD_DEPENDS=	cmake:devel/cmake-core \
		ninja:devel/ninja \
		flatc:devel/flatbuffers \
		${PYTHON_PKGNAMEPREFIX}numpy>=0:math/py-numpy@${PY_FLAVOR}
RUN_DEPENDS=	${PYTHON_PKGNAMEPREFIX}numpy>=0:math/py-numpy@${PY_FLAVOR}

USES=		compiler:c++20-lang python

# Upstream pins (google-ai-edge/LiteRT):
#   commit 7193da2f447f996624356dc7624f468d04bab621
#
# litert-tflite distfile: the tflite/ subtree of that commit plus the
# repository LICENSE, re-packed as-is (git archive).
#
# litert-deps distfile: the 14 vendored C/C++ projects that tflite's CMake
# normally FetchContent-downloads, so the build runs fully offline:
# abseil-cpp, cpuinfo, eigen, farmhash, fft2d, fp16, fxdiv, gemmlowp,
# ml_dtypes, neon2sse, pthreadpool, ruy, tensorflow_headers, xnnpack.
# Derivation notes: xnnpack carries two one-line FreeBSD patches
# (CMAKE_SYSTEM_PROCESSOR whitelist + amd64/x86_64 match); fxdiv was added
# (pthreadpool dependency, upstream repo tarball without .git); the
# bundled flatbuffers was REMOVED in favour of the system devel/flatbuffers
# (see the FindFlatBuffers.cmake patch).  Checksums and full derivation are
# documented in the project README:
# https://github.com/dendem1980/litert-freebsd
#
# The four interpreter .py files come from the SAME commit as the extension
# module (tflite/python/ in the tflite distfile) and are renamed
# tflite_runtime -> ai_edge_litert in post-extract, exactly as the official
# wheels do.  The PyPI wheel is NOT fetched: upstream ships no sdist and the
# cp312-tagged wheel pinned the port to Python 3.12.  Verified: the repo's
# tflite/python/interpreter.py + metrics/*.py are byte-identical to the
# 2.5.0 wheel's ai_edge_litert/*.py apart from the package name.
# The wheel's Linux .so files are irrelevant - the extension module is
# rebuilt from source below and linked statically, in the same fashion as
# devel/libedgetpu:
# Python loads C extensions via dlopen/RTLD_LOCAL, so every runtime symbol
# (tflite, XNNPACK, absl, eigen, ruy, ...) must resolve inside the
# extension itself.  The system flatbuffers runtime is linked shared.
#
# The checked-in flatbuffers-generated schema headers were generated with
# flatbuffers 23.5.26/25.9.23 and fail the version static_assert against
# the system runtime; post-extract regenerates them with the system flatc.

LITERT_COMMIT=	7193da2f447f996624356dc7624f468d04bab621

MASTER_SITES=	https://github.com/dendem1980/litert-freebsd/releases/download/v7193da2/:lt
DISTFILES=	litert-tflite-7193da2.tar.gz:lt \
		litert-deps-7193da2.tar.gz:lt

# The two source tarballs are extracted side by side into WRKDIR
# (tflite/ and deps/); the Python package dir is assembled in post-extract.
EXTRACT_ONLY=	litert-tflite-7193da2.tar.gz litert-deps-7193da2.tar.gz

# Both distfiles live side by side under WRKDIR.
WRKSRC=		${WRKDIR}

post-extract:
	@cd ${WRKSRC}/tflite/acceleration/configuration && \
		${LOCALBASE}/bin/flatc --proto configuration.proto && \
		sed 's/tflite\.proto/tflite/g' configuration.fbs > configuration.fbs.tmp && \
		mv configuration.fbs.tmp configuration.fbs && \
		${LOCALBASE}/bin/flatc --cpp --gen-object-api --gen-compare configuration.fbs
	@cd ${WRKSRC}/tflite/converter/schema && \
		${LOCALBASE}/bin/flatc --cpp --gen-object-api -o . schema.fbs && \
		${LOCALBASE}/bin/flatc --cpp --gen-object-api -o . conversion_metadata.fbs
	@${MKDIR} ${WRKDIR}/ai_edge_litert
	@${CP} ${WRKSRC}/tflite/python/interpreter.py \
		${WRKSRC}/tflite/python/metrics/metrics_interface.py \
		${WRKSRC}/tflite/python/metrics/metrics_portable.py \
		${WRKDIR}/ai_edge_litert/
	@${REINPLACE_CMD} -e 's/tflite_runtime/ai_edge_litert/g' \
		${WRKDIR}/ai_edge_litert/interpreter.py \
		${WRKDIR}/ai_edge_litert/metrics_portable.py
	@${ECHO_CMD} '__version__ = "${DISTVERSION}+freebsd.source"' \
		> ${WRKDIR}/ai_edge_litert/__init__.py
	@${MKDIR} ${WRKDIR}/shim
	@${CP} ${FILESDIR}/alloca.h ${WRKDIR}/shim/alloca.h
	@${CP} ${FILESDIR}/simple_model.tflite ${WRKDIR}/simple_model.tflite

do-build:
	@${MKDIR} ${WRKDIR}/build
	@cd ${WRKDIR}/build && ${SETENV} ${CONFIGURE_ENV} ${LOCALBASE}/bin/cmake \
		-S ${WRKSRC}/tflite -B ${WRKDIR}/build -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DBUILD_SHARED_LIBS=OFF \
		-DCMAKE_POSITION_INDEPENDENT_CODE=ON \
		-DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
		-DCMAKE_INSTALL_PREFIX=${PREFIX} \
		-DTFLITE_ENABLE_INSTALL=OFF \
		-DXNNPACK_ENABLE_ASSEMBLY=OFF \
		-DCMAKE_SYSTEM_PROCESSOR=x86_64 \
		-DCMAKE_C_FLAGS="-I${WRKDIR}/shim" \
		-DCMAKE_CXX_FLAGS="-I${WRKDIR}/shim" \
		-DFETCHCONTENT_SOURCE_DIR_ABSEIL-CPP=${WRKSRC}/deps/abseil-cpp \
		-DFETCHCONTENT_SOURCE_DIR_CPUINFO=${WRKSRC}/deps/cpuinfo \
		-DFETCHCONTENT_SOURCE_DIR_EIGEN=${WRKSRC}/deps/eigen \
		-DFETCHCONTENT_SOURCE_DIR_FARMHASH=${WRKSRC}/deps/farmhash \
		-DFETCHCONTENT_SOURCE_DIR_FFT2D=${WRKSRC}/deps/fft2d \
		-DFETCHCONTENT_SOURCE_DIR_GEMMLOWP=${WRKSRC}/deps/gemmlowp \
		-DFETCHCONTENT_SOURCE_DIR_ML_DTYPES=${WRKSRC}/deps/ml_dtypes \
		-DFETCHCONTENT_SOURCE_DIR_NEON2SSE=${WRKSRC}/deps/neon2sse \
		-DFETCHCONTENT_SOURCE_DIR_RUY=${WRKSRC}/deps/ruy \
		-DFETCHCONTENT_SOURCE_DIR_XNNPACK=${WRKSRC}/deps/xnnpack \
		-DFETCHCONTENT_SOURCE_DIR_FP16_HEADERS=${WRKSRC}/deps/fp16 \
		-DFP16_SOURCE_DIR=${WRKSRC}/deps/fp16 \
		-DPTHREADPOOL_SOURCE_DIR=${WRKSRC}/deps/pthreadpool \
		-DFXDIV_SOURCE_DIR=${WRKSRC}/deps/fxdiv \
		-DTENSORFLOW_HEADERS_INCLUDE_DIR=${WRKSRC}/deps/tensorflow_headers \
		-DFETCHCONTENT_FULLY_DISCONNECTED=ON
	@cd ${WRKDIR}/build && ${SETENV} ${BUILD_ENV} ${LOCALBASE}/bin/cmake --build . -j ${MAKE_JOBS_NUMBER}
	@cd ${WRKDIR}/build && for f in interpreter_wrapper interpreter_wrapper_pybind11 \
			numpy python_error_reporter python_utils; do \
		${CXX} ${CXXFLAGS} -std=c++20 -O2 -DNDEBUG -fPIC \
			-ffunction-sections -fdata-sections -Wno-deprecated-declarations \
			-I${WRKSRC} -I${WRKSRC}/deps/tensorflow_headers \
			-I${WRKSRC}/deps/abseil-cpp -I${LOCALBASE}/include \
			-I${PYTHON_INCLUDEDIR} -I${PYTHON_SITELIBDIR}/numpy/_core/include \
			-c ${WRKSRC}/tflite/python/interpreter_wrapper/$$f.cc -o $$f.o || exit 1; \
	done
	@cd ${WRKDIR}/build && ${CXX} -shared -o _pywrap_litert_interpreter_wrapper.so *.o \
		-Wl,--start-group `find ${WRKDIR}/build -name '*.a' | sort` -Wl,--end-group \
		-L${LOCALBASE}/lib -lflatbuffers \
		${LOCALBASE}/lib/libpython${PYTHON_VER}.so -lm -lpthread \
		-Wl,--gc-sections

do-install:
	${MKDIR} ${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/ai_edge_litert
.for m in __init__ interpreter metrics_interface metrics_portable
	${INSTALL_DATA} ${WRKDIR}/ai_edge_litert/${m}.py \
		${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/ai_edge_litert/
.endfor
	${INSTALL_LIB} ${WRKDIR}/build/_pywrap_litert_interpreter_wrapper.so \
		${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/ai_edge_litert/
	${STRIP_CMD} ${STAGEDIR}${PYTHONPREFIX_SITELIBDIR}/ai_edge_litert/_pywrap_litert_interpreter_wrapper.so

do-test:
	@cd ${WRKDIR} && env PYTHONPATH=${STAGEDIR}${PYTHONPREFIX_SITELIBDIR} \
		${PYTHON_CMD} ${FILESDIR}/ptest.py ${WRKDIR}/simple_model.tflite

.include <bsd.port.mk>
