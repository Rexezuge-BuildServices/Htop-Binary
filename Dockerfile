FROM alpine:3.20 AS builder

RUN apk add --no-cache \
    build-base \
    autoconf \
    automake \
    libtool \
    git \
    linux-headers \
    ncurses-dev \
    ncurses-static \
    pkgconf

WORKDIR /src

RUN git clone --depth=1 https://github.com/htop-dev/htop.git

WORKDIR /src/htop

RUN ./autogen.sh

RUN PKG_CONFIG="pkg-config --static" \
    CFLAGS="-Os" \
    LDFLAGS="-static" \
    ./configure \
      --enable-static \
      --disable-shared

RUN make -j"$(nproc)"

RUN file htop && ldd htop || true

FROM scratch
COPY --from=builder /src/htop/htop /htop
ENTRYPOINT ["/htop"]
