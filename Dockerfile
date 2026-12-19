FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    curl git ca-certificates openssh-server \
    && curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y nodejs \
    && npm install -g @opencode/cli \
    && mkdir -p /var/run/sshd /root/.ssh /root/.config/opencode \
    && chmod 700 /root/.ssh \
    && sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config \
    && sed -i 's/#PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config \
    && sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding yes/' /etc/ssh/sshd_config \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

COPY authorized_keys /root/.ssh/authorized_keys
RUN chmod 600 /root/.ssh/authorized_keys

COPY opencode_dev_box.json /root/.config/opencode/opencode.json

EXPOSE 22
WORKDIR /workspace

CMD ["/usr/sbin/sshd", "-D"]
