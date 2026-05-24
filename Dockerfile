# syntax=docker/dockerfile:1.7
FROM ubuntu:22.04

ARG DEBIAN_FRONTEND=noninteractive
ARG PROJECT_DIR=/home/devbox/project
ARG HOST_HOME=/home/devbox
ARG USERNAME=devbox
ARG USER_HOME=/home/devbox
ARG USER_UID=1000
ARG USER_GID=1000
ARG NODE_VERSION=22.19.0
ARG UV_VERSION=0.7.13
ARG INSTALL_OPENAI_CODEX=1
ARG INSTALL_PI_CODING_AGENT=1
ARG PI_CODING_AGENT_VERSION=0.74.2

ENV TZ=Asia/Shanghai \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    SHELL=/bin/bash \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    UV_LINK_MODE=copy \
    UV_PROJECT_ENVIRONMENT=.venv \
    HOME=${USER_HOME} \
    NPM_CONFIG_UPDATE_NOTIFIER=false \
    NPM_CONFIG_FUND=false \
    NPM_CONFIG_PREFIX=${USER_HOME}/.local \
    PNPM_HOME=${USER_HOME}/.local/share/pnpm \
    PATH=${USER_HOME}/.local/bin:${USER_HOME}/.cargo/bin:${USER_HOME}/.local/share/pnpm:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    bat \
    btop \
    build-essential \
    ca-certificates \
    cmake \
    curl \
    dnsutils \
    duf \
    fd-find \
    fzf \
    gh \
    git \
    git-lfs \
    gosu \
    htop \
    iproute2 \
    iputils-ping \
    jq \
    less \
    locales \
    lsof \
    mtr-tiny \
    nano \
    ncdu \
    net-tools \
    netcat-openbsd \
    openssh-client \
    psmisc \
    pkg-config \
    procps \
    python-is-python3 \
    python3 \
    python3-dev \
    python3-pip \
    python3-venv \
    ripgrep \
    rsync \
    sqlite3 \
    sudo \
    sysstat \
    tar \
    tcpdump \
    time \
    tmux \
    tree \
    tzdata \
    unzip \
    vim \
    wget \
    xz-utils \
    zip \
    zlib1g-dev \
    zsh \
    && locale-gen C.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

RUN ln -sf /usr/bin/fdfind /usr/local/bin/fd \
    && ln -sf /usr/bin/batcat /usr/local/bin/bat

RUN arch="$(dpkg --print-architecture)" \
    && case "${arch}" in \
        amd64) node_arch="x64" ;; \
        arm64) node_arch="arm64" ;; \
        *) echo "unsupported architecture: ${arch}" >&2; exit 1 ;; \
    esac \
    && curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.xz" -o /tmp/node.tar.xz \
    && mkdir -p /usr/local/lib/nodejs \
    && tar -xJf /tmp/node.tar.xz -C /usr/local/lib/nodejs \
    && ln -sf "/usr/local/lib/nodejs/node-v${NODE_VERSION}-linux-${node_arch}/bin/node" /usr/local/bin/node \
    && ln -sf "/usr/local/lib/nodejs/node-v${NODE_VERSION}-linux-${node_arch}/bin/npm" /usr/local/bin/npm \
    && ln -sf "/usr/local/lib/nodejs/node-v${NODE_VERSION}-linux-${node_arch}/bin/npx" /usr/local/bin/npx \
    && ln -sf "/usr/local/lib/nodejs/node-v${NODE_VERSION}-linux-${node_arch}/bin/corepack" /usr/local/bin/corepack \
    && corepack enable \
    && rm -f /tmp/node.tar.xz

RUN groupadd --gid "${USER_GID}" "${USERNAME}" \
    && useradd --uid "${USER_UID}" --gid "${USER_GID}" --create-home --home-dir "${USER_HOME}" --shell /bin/bash "${USERNAME}" \
    && usermod -aG sudo "${USERNAME}" \
    && printf '%s ALL=(ALL) NOPASSWD:ALL\n' "${USERNAME}" > "/etc/sudoers.d/${USERNAME}" \
    && chmod 0440 "/etc/sudoers.d/${USERNAME}"

RUN mkdir -p "${HOST_HOME}" /data /commandhistory /opt/devbox \
        "${USER_HOME}/.cache/uv" \
        "${USER_HOME}/.local/bin" \
        "${USER_HOME}/.local/share/uv" \
        "${USER_HOME}/.local/share/pnpm" \
        "${USER_HOME}/.npm" \
        "${PROJECT_DIR}" \
    && chown -R "${USER_UID}:${USER_GID}" "${HOST_HOME}" /data /commandhistory /opt/devbox "${USER_HOME}"

RUN curl -LsSf https://astral.sh/uv/install.sh | env \
    UV_UNMANAGED_INSTALL=/usr/local/bin \
    UV_DOWNLOAD_URL="https://releases.astral.sh/github/uv/releases/download/${UV_VERSION}" \
    sh

RUN gosu "${USERNAME}:${USERNAME}" env HOME="${USER_HOME}" npm install -g npm@latest pyright \
    && if [ "${INSTALL_OPENAI_CODEX}" = "1" ]; then gosu "${USERNAME}:${USERNAME}" env HOME="${USER_HOME}" npm install -g @openai/codex; fi \
    && if [ "${INSTALL_PI_CODING_AGENT}" = "1" ]; then gosu "${USERNAME}:${USERNAME}" env HOME="${USER_HOME}" npm install -g "@earendil-works/pi-coding-agent@${PI_CODING_AGENT_VERSION}"; fi \
    && gosu "${USERNAME}:${USERNAME}" env HOME="${USER_HOME}" npm cache clean --force

COPY docker/entrypoint.sh /usr/local/bin/devbox-entrypoint
COPY docker/devbox-shell.sh /etc/profile.d/devbox-shell.sh

RUN chmod +x /usr/local/bin/devbox-entrypoint /etc/profile.d/devbox-shell.sh
RUN printf '\nsource /etc/profile.d/devbox-shell.sh\n' >> "${USER_HOME}/.bashrc" \
    && chown "${USER_UID}:${USER_GID}" "${USER_HOME}/.bashrc"

WORKDIR /home/devbox/project

ENTRYPOINT ["/usr/local/bin/devbox-entrypoint"]
CMD ["/bin/bash", "-lc", "trap : TERM INT; sleep infinity & wait"]
