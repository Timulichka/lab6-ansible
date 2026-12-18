# Ansible control node: Ubuntu 24.04, Ansible from the distribution packages,
# Python Kubernetes client and Helm for the kubernetes.core collection (TaxiLive stage 5).
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ansible openssh-client python3 python3-kubernetes python3-yaml \
      sudo curl ca-certificates git less iproute2 \
 && apt-get clean && rm -rf /var/lib/apt/lists/*
ARG HELM_VERSION=v3.20.1
RUN curl -fsSLO "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz" \
 && curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-amd64.tar.gz.sha256sum" | sha256sum -c - \
 && tar -xzf "helm-${HELM_VERSION}-linux-amd64.tar.gz" --strip-components=1 -C /usr/local/bin linux-amd64/helm \
 && rm -f "helm-${HELM_VERSION}-linux-amd64.tar.gz"
COPY control/entrypoint.sh /usr/local/sbin/lab6-entrypoint.sh
RUN chmod 755 /usr/local/sbin/lab6-entrypoint.sh
WORKDIR /work
ENTRYPOINT ["/usr/local/sbin/lab6-entrypoint.sh"]
CMD ["sleep", "infinity"]
