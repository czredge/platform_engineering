# Lab rebuild of the Argo CD image (public registries are blocked in this lab).
# Same binary as the upstream image; it picks its role from the name it is called by.
FROM ubuntu:26.04
RUN apt-get update && apt-get install -y --no-install-recommends git gnupg openssh-client tini ca-certificates \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd -g 999 argocd && useradd -u 999 -g 999 -m -d /home/argocd -s /bin/bash argocd \
 && mkdir -p /home/argocd/.ssh /app/config/ssh /app/config/tls /app/config/gpg/source /app/config/gpg/keys \
 && chown -R argocd:argocd /home/argocd /app/config/gpg
COPY argocd helm kustomize gpg-wrapper.sh git-verify-wrapper.sh /usr/local/bin/
RUN cd /usr/local/bin && for n in argocd-server argocd-repo-server argocd-cmp-server argocd-application-controller \
      argocd-dex argocd-notifications argocd-applicationset-controller argocd-k8s-auth argocd-commit-server; do ln -s argocd $n; done
ENV USER=argocd GRPC_ENABLE_TXT_SERVICE_CONFIG=false
ENTRYPOINT ["/usr/bin/tini", "--"]
USER 999
WORKDIR /home/argocd
