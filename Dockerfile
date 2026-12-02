# syntax=docker/dockerfile:1
FROM --platform=linux/amd64 ubuntu:18.04@sha256:dca176c9663a7ba4c1f0e710986f5a25e672842963d95b960191e2d9f7185ebe AS build
ARG SOURCE_COMMIT=af7616171f814313f8bdea43a3186ffaec9770f8
ARG SOURCE_ARCHIVE_SHA256=3173ba18a52eeec007182efc84b64010c33f055213fca6227cda653e006c2410
ARG SUSUCOIN_VERSION=0.16.99.2
ARG MAKE_JOBS=1
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl build-essential autoconf automake libtool pkg-config python3 libssl-dev libevent-dev libboost-system-dev libboost-filesystem-dev libboost-chrono-dev libboost-program-options-dev libboost-test-dev libboost-thread-dev libdb-dev libdb++-dev bsdmainutils binutils \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN curl --fail --show-error --location --retry 3 https://codeload.github.com/arqop/susucoin/tar.gz/$SOURCE_COMMIT -o source.tar.gz \
 && echo "$SOURCE_ARCHIVE_SHA256  source.tar.gz" | sha256sum --check --strict \
 && mkdir source && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /tmp/source
RUN grep -q '^#include <deque>' src/httpserver.cpp || sed -i '/^#include <support\/events.h>/a #include <deque>' src/httpserver.cpp \
 && sed -i 's/ this, _1, _2))/ this, boost::placeholders::_1, boost::placeholders::_2))/g' src/validation.cpp \
 && ./autogen.sh \
 && CPPFLAGS="$CPPFLAGS -DBOOST_BIND_GLOBAL_PLACEHOLDERS" ./configure --with-incompatible-bdb --without-gui --without-miniupnpc --disable-tests --disable-bench \
 && make -j$MAKE_JOBS && strip --strip-unneeded src/susucoind src/susucoin-cli \
 && install -d /out/bin && install -m 0755 src/susucoind src/susucoin-cli /out/bin/
FROM --platform=linux/amd64 ubuntu:18.04@sha256:dca176c9663a7ba4c1f0e710986f5a25e672842963d95b960191e2d9f7185ebe
ARG SOURCE_COMMIT=af7616171f814313f8bdea43a3186ffaec9770f8
ARG SUSUCOIN_VERSION=0.16.99.2
LABEL org.opencontainers.image.title="Susucoin daemon" org.opencontainers.image.source="https://github.com/arqop/docker-susucoin" org.opencontainers.image.revision="$SOURCE_COMMIT" org.opencontainers.image.version="$SUSUCOIN_VERSION"
ENV DEBIAN_FRONTEND=noninteractive HOME=/home/susucoin
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates gosu libevent-2.1-6 libevent-pthreads-2.1-6 libssl1.1 libboost-system1.65.1 libboost-filesystem1.65.1 libboost-thread1.65.1 libboost-program-options1.65.1 libboost-chrono1.65.1 libdb5.3 libdb5.3++ \
 && rm -rf /var/lib/apt/lists/* \
 && groupadd --system --gid 10001 susucoin \
 && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/susucoin --shell /usr/sbin/nologin susucoin \
 && install -d -o 10001 -g 10001 /home/susucoin/.susucoin /usr/share/doc/susucoin
COPY --from=build /out/bin/ /usr/local/bin/
COPY --from=build /tmp/source/COPYING /usr/share/doc/susucoin/COPYING
RUN ldd /usr/local/bin/susucoind /usr/local/bin/susucoin-cli > /tmp/ldd && ! grep -F 'not found' /tmp/ldd \
 && /usr/local/bin/susucoind --version | grep -F "v$SUSUCOIN_VERSION" && rm /tmp/ldd
WORKDIR /home/susucoin
USER 10001:10001
VOLUME ["/home/susucoin/.susucoin"]
EXPOSE 8877/tcp
ENTRYPOINT ["susucoind"]
