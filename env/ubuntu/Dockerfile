# Managed node of the Debian family: Ubuntu 24.04 with systemd, sshd, sudo and Python 3
# (python3-apt as on a regular Ubuntu server: the apt module needs it for --check).
# User ubuntu (exists in the base image) logs in by key only and has passwordless sudo.
FROM ubuntu:24.04
ENV container=docker DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      systemd systemd-sysv openssh-server sudo python3 python3-apt curl ca-certificates iproute2 \
 && apt-get clean && rm -rf /var/lib/apt/lists/* \
 && (systemctl disable ssh.socket || true) && systemctl enable ssh.service \
 && systemctl mask systemd-logind.service getty.target console-getty.service \
 && usermod -p '*' ubuntu \
 && echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu && chmod 440 /etc/sudoers.d/ubuntu \
 && printf 'PasswordAuthentication no\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/lab6.conf
COPY target-entrypoint.sh /usr/local/sbin/lab6-entrypoint.sh
RUN chmod 755 /usr/local/sbin/lab6-entrypoint.sh
STOPSIGNAL SIGRTMIN+3
ENTRYPOINT ["/usr/local/sbin/lab6-entrypoint.sh"]
CMD ["/sbin/init"]
