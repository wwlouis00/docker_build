# syntax=docker/dockerfile:1
# Choose the OS version at build time, e.g.:
#   docker build --build-arg UBUNTU_VERSION=22.04 .
#   make up UBUNTU_VERSION=22.04
#   make os            (interactive picker)
ARG UBUNTU_VERSION=24.04
FROM ubuntu:${UBUNTU_VERSION}

ARG USERNAME=wwlouis
ARG USER_UID=1000
ARG USER_GID=1000
# Set to true only if you really need passwordless sudo inside the dev container.
ARG ENABLE_SUDO=false
# Firmware work: set true to add ARM cross-compilers + ccache.
ARG INSTALL_ARM_TOOLCHAIN=false

ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Taipei \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1

RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    apt-get update && \
    apt-get install --no-install-recommends -y \
        bash \
        build-essential \
        ca-certificates \
        curl \
        git \
        python3 \
        python3-pip \
        python3-venv \
        tzdata \
        vim \
        file \
        less \
        procps \
    && if [ "$INSTALL_ARM_TOOLCHAIN" = "true" ]; then \
         apt-get install --no-install-recommends -y \
           gcc-arm-none-eabi \
           gcc-aarch64-linux-gnu \
           gcc-arm-linux-gnueabihf \
           gdb-multiarch \
           ccache \
           device-tree-compiler \
           u-boot-tools; \
       fi \
    && if [ "$ENABLE_SUDO" = "true" ]; then \
         apt-get install --no-install-recommends -y sudo && \
         echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers; \
       fi \
    && if getent group "${USERNAME}" >/dev/null; then \
         groupmod --gid "${USER_GID}" "${USERNAME}"; \
       elif getent group "${USER_GID}" >/dev/null; then \
         groupmod --new-name "${USERNAME}" "$(getent group "${USER_GID}" | cut -d: -f1)"; \
       else \
         groupadd --gid "${USER_GID}" "${USERNAME}"; \
       fi \
    && if getent passwd "${USERNAME}" >/dev/null; then \
         usermod --uid "${USER_UID}" --gid "${USER_GID}" "${USERNAME}"; \
       elif getent passwd "${USER_UID}" >/dev/null; then \
         existing_user="$(getent passwd "${USER_UID}" | cut -d: -f1)" && \
         usermod --login "${USERNAME}" --home "/home/${USERNAME}" --move-home --gid "${USER_GID}" "${existing_user}"; \
       else \
         useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --shell /bin/bash "${USERNAME}"; \
       fi

USER ${USERNAME}
WORKDIR /home/${USERNAME}/project
# Install Copilot CLI into the image so it survives container recreation.
USER root
RUN curl -fsSL https://gh.io/copilot-install | bash
USER ${USERNAME}

# Install Python dependencies first so this layer is cached
# unless requirements change.
COPY --chown=${USERNAME}:${USERNAME} requirements.txt requirements-dev.txt ./
RUN python3 -m venv /home/${USERNAME}/.venv && \
    /home/${USERNAME}/.venv/bin/python -m pip install --upgrade pip && \
    /home/${USERNAME}/.venv/bin/python -m pip install -r requirements-dev.txt
ENV PATH="/home/${USERNAME}/.venv/bin:$PATH" \
    VIRTUAL_ENV="/home/${USERNAME}/.venv"

COPY --chown=${USERNAME}:${USERNAME} . /home/${USERNAME}/project

CMD ["/bin/bash"]
