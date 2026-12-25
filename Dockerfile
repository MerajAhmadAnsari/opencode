FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    curl git ca-certificates openssh-server tar \
    && curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g @opencode/cli \
    && mkdir -p /var/run/sshd /root/.ssh /root/.config/opencode \
    && chmod 700 /root/.ssh \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config \
    && sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding yes/' /etc/ssh/sshd_config \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# VSCode-server configuration
ARG VSCODE_COMMIT=2a59476c9bfcb90b3ddc372c36762471b7dfad1c
ARG TARGETARCH=arm64

# Pre-install VS Code Server and CLI into /root/.vscode-server (matching root SSH user)
RUN ARCH=$([ "$TARGETARCH" = "amd64" ] && echo "x64" || echo "arm64") && \
    USER_HOME=/root && \
    mkdir -p ${USER_HOME}/.vscode-server/cli/servers/Stable-${VSCODE_COMMIT}/server \
             ${USER_HOME}/.vscode-server/bin && \
    curl -fsSL "https://update.code.visualstudio.com/commit:${VSCODE_COMMIT}/server-linux-${ARCH}/stable" \
      | tar -xz -C ${USER_HOME}/.vscode-server/cli/servers/Stable-${VSCODE_COMMIT}/server --strip-components=1 && \
    curl -fsSL "https://update.code.visualstudio.com/commit:${VSCODE_COMMIT}/cli-alpine-${ARCH}/stable" \
      | tar -xz -C ${USER_HOME}/.vscode-server && \
    ln -sf ${USER_HOME}/.vscode-server/code ${USER_HOME}/.vscode-server/code-${VSCODE_COMMIT} && \
    ln -sf ${USER_HOME}/.vscode-server/cli/servers/Stable-${VSCODE_COMMIT}/server ${USER_HOME}/.vscode-server/bin/${VSCODE_COMMIT}

COPY authorized_keys /root/.ssh/authorized_keys
RUN chmod 600 /root/.ssh/authorized_keys

COPY opencode_dev_box.json /root/.config/opencode/opencode.json

EXPOSE 22
WORKDIR /workspace

CMD ["/usr/sbin/sshd", "-D"]
