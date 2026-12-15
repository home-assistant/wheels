ARG BUILD_FROM=scratch
FROM ${BUILD_FROM}

ARG \
    BUILD_ARCH \
    CPYTHON_ABI \
    PIP_EXTRA_INDEX_URL=https://wheels.home-assistant.io/musllinux-index/

SHELL ["/bin/bash", "-exo", "pipefail", "-c"]

COPY rootfs /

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
        rustup \
        libffi \
    && apk add --no-cache --virtual .build-dependencies \
        libffi-dev \
    && RUSTUP_HOME=/usr/local/rustup \
        CARGO_HOME=/usr/local/cargo \
        rustup-init -y --profile minimal \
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
