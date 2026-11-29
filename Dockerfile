ARG ALPINE_TAG=latest
FROM alpine:${ALPINE_TAG}

LABEL maintainer="Aleksandr Dudkin <https://hww.ru>" \
    description="A Docker image with various network tools pre-installed."

ARG KUBERNETES_RELEASE=v1.26.12
ARG ARCH=amd64
ARG ARGO_VERSION=v3.5.2

RUN apk -U upgrade \
    && apk add --no-cache \
        apache2-utils \
        bash \
        bash-completion \
        bind-tools \
        ca-certificates \
        coreutils \
        curl \
        git \
        fping \
        helm \
        iperf \
        iproute2 \
        iptables \
        iputils \
        jq \
        kustomize \
        ltrace \        
        net-tools \
        netcat-openbsd \
        ngrep \
        nginx \
        openssh-client \
        openssl \
        procps \
        socat \
        speedtest-cli \
        strace \        
        tcpdump \
        tcptraceroute \
        vim \        
        wget \
        py3-pip \        
    && rm -rf /var/cache/apk/* \
    && echo 'export PS1="[network-tools]\$ "' >> /root/.bash_profile

RUN curl -LO https://storage.googleapis.com/kubernetes-release/release/${KUBERNETES_RELEASE}/bin/linux/${ARCH}/kubectl \
    && chmod +x ./kubectl \
    && mv ./kubectl /usr/bin/kubectl

RUN curl -LO https://github.com/argoproj/argo-workflows/releases/download/${ARGO_VERSION}/argo-linux-amd64.gz \
    && gunzip argo-linux-amd64.gz \
    && chmod +x argo-linux-amd64 \
    && mv ./argo-linux-amd64 /usr/local/bin/argo

RUN mkdir /certs /docker \
    &&  chmod 700 /certs \
    &&  openssl req \
        -x509 -newkey rsa:2048 -nodes -days 3650 \
        -keyout /certs/server.key -out /certs/server.crt -subj '/CN=localhost'

COPY index.html /usr/share/nginx/html/
COPY nginx.conf /etc/nginx/nginx.conf

COPY entrypoint.sh /docker/entrypoint.sh

# CMD ["/bin/bash", "--login"]

# Start nginx in foreground:
CMD ["/usr/sbin/nginx", "-g", "daemon off;"]

ENTRYPOINT ["/bin/sh", "/docker/entrypoint.sh"]

# Build and Push (to dockerhub) instructions:
# -------------------------------------------
# docker build -t local/net-shooter . --no-cache
# docker tag local/net-shooter alexishw/net-shooter
# docker login
# docker push alexishw/net-shooter