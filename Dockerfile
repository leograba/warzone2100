# syntax=docker/dockerfile:1
ARG GAME_BASE=debian:forky-slim
FROM ${GAME_BASE} AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates libasound2t64 libcurl3t64-gnutls libegl-mesa0 libegl1 \
        libfribidi0 libgl1 libgl1-mesa-dri libgles2 libharfbuzz0b \
        libopenal1 libopusfile0 libphysfs1 libpng16-16t64 libprotobuf32t64 libsdl3-0 \
        libsodium26 libsqlite3-0 libtheoradec2 libturbojpeg0 libvorbisfile3 \
        libvpx12 libwayland-egl1 libzip5 \
    && rm -rf /var/lib/apt/lists/*

FROM runtime AS build
ARG TARGETARCH
ARG BUILD_JOBS=3
RUN case "${TARGETARCH}" in amd64|arm64) ;; *) exit 1 ;; esac \
    && apt-get update && apt-get install -y --no-install-recommends \
        7zip build-essential cmake gettext git ninja-build pkg-config unzip zip \
        libcurl4-gnutls-dev libfribidi-dev libgnutls28-dev libharfbuzz-dev \
        libopenal-dev libopusfile-dev libphysfs-dev libpng-dev libprotobuf-dev libsdl3-dev \
        libsodium-dev libsqlite3-dev libtheora-dev libturbojpeg0-dev \
        libvorbis-dev libvpx-dev libzip-dev protobuf-compiler zipcmp zipmerge ziptool \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
RUN --mount=type=bind,target=/src,rw \
    --mount=type=cache,target=/build \
    if [ ! -f 3rdparty/glm/CMakeLists.txt ]; then \
        echo 'Run git submodule update --init --recursive before building.' >&2; exit 1; \
    fi \
    && cmake -S . -B /build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/opt/warzone2100 \
        -DWZ_ENABLE_BACKEND_VULKAN=OFF -DWZ_ENABLE_BASIS_UNIVERSAL=OFF \
        -DWZ_BUILDMANIFEST=OFF -DWZ_ENABLE_WARNINGS_AS_ERRORS=OFF -DENABLE_DOCS=OFF \
    && cmake --build /build --parallel "${BUILD_JOBS}" \
    && cmake --install /build

FROM runtime
RUN groupadd --gid 1000 torizon \
    && useradd --uid 1000 --gid 1000 --create-home torizon \
    && install -d -o torizon -g torizon /home/torizon/.local/share /home/torizon/.config
COPY --from=build /opt/warzone2100 /opt/warzone2100
USER torizon
ENV HOME=/home/torizon
ENTRYPOINT ["/opt/warzone2100/bin/warzone2100"]
CMD ["--gfxbackend=opengles"]
