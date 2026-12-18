# Managed node of the RedHat family (task 2.4, branch when: ansible_os_family == "RedHat"):
# AlmaLinux 9 with systemd, sshd, sudo and Python 3, user ubuntu with passwordless sudo.
FROM almalinux:9
# Groups sudo and www-data are created with the Debian names of task 2.4,
# so that the same playbook runs unchanged on this node
ENV container=docker
RUN dnf -y install systemd openssh-server sudo python3 procps-ng iproute \
 && dnf clean all \
 && systemctl enable sshd \
 && systemctl mask systemd-logind.service getty.target console-getty.service \
 && useradd -m -s /bin/bash ubuntu && usermod -p '*' ubuntu \
 && echo 'ubuntu ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/ubuntu && chmod 440 /etc/sudoers.d/ubuntu \
 && printf 'PasswordAuthentication no\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/50-lab6.conf \
 && groupadd sudo && groupadd -r www-data
COPY target-entrypoint.sh /usr/local/sbin/lab6-entrypoint.sh
RUN chmod 755 /usr/local/sbin/lab6-entrypoint.sh
STOPSIGNAL SIGRTMIN+3
ENTRYPOINT ["/usr/local/sbin/lab6-entrypoint.sh"]
CMD ["/sbin/init"]
