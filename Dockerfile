FROM dhi.io/debian-base:trixie-debian13-dev AS downloader

ENV ETCD_VERSION="v3.7.4"

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl tar \
    && rm -rf /var/lib/apt/lists/*

ARG TARGETARCH
RUN ETCD_URL="https://github.com/etcd-io/etcd/releases/download/${ETCD_VERSION}/etcd-${ETCD_VERSION}-linux-${TARGETARCH}.tar.gz" \
    && mkdir -p /out \
    && curl --fail --show-error --silent --location "${ETCD_URL}" \
        | tar -xz --strip-components=1 -C /out etcd-v${ETCD_VERSION#v}-linux-${TARGETARCH}/etcdctl \
    && mv /out/etcdctl /out/etcdctl-bin

FROM dhi.io/debian-base:trixie

COPY --chmod=755 --from=downloader /out/etcdctl-bin /usr/local/bin/etcdctl-bin
COPY --chmod=755 etcdctl-wrapper.sh /usr/local/bin/etcdctl

USER 0

ENTRYPOINT ["/usr/local/bin/etcdctl"]
CMD []