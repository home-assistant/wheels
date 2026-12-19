ARG BUILD_FROM=scratch
FROM rust:alpine AS rust
FROM ${BUILD_FROM}

ARG \
    BUILD_ARCH \
    CPYTHON_ABI \
    PIP_EXTRA_INDEX_URL=https://wheels.home-assistant.io/musllinux-index/

SHELL ["/bin/bash", "-exo", "pipefail", "-c"]

COPY rootfs /
COPY --from=rust /usr/local/rustup /usr/local/rustup
COPY --from=rust /usr/local/cargo /usr/local/cargo

# Install requirements
RUN \
    --mount=type=bind,source=.,target=/usr/src/builder/,rw \
    apk upgrade --no-cache \
    && apk add --no-cache \
        rsync \
        openssh-client \
        patchelf \
        build-base \
        cmake \
        git \
        linux-headers \
        autoconf \
        automake \
        libffi \
    && apk add --no-cache --virtual .build-dependencies \
        libffi-dev \
    && pip3 install \
        -r /usr/src/builder/requirements.txt \
        -r /usr/src/builder/requirements_${CPYTHON_ABI}.txt \
        /usr/src/builder/

# Set build environment information
ENV \
    RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH \
    ARCH=${BUILD_ARCH} \
    ABI=${CPYTHON_ABI}

# Runtime
WORKDIR /data

ENTRYPOINT [ "run-builder.sh" ]
