# Build tools for the SIS command-line application
FROM debian:bookworm-slim AS development

RUN apt-get update && apt-get install -y --no-install-recommends \
    cmake \
    g++ \
    libpqxx-dev \
    make \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY CMakeLists.txt ./
COPY include/ ./include/
COPY src/ ./src/
COPY tests/ ./tests/

# Keep the development target available for scripts/start.sh.
CMD ["/bin/bash"]

FROM development AS builder
RUN cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    && cmake --build build --target sis -j2

FROM debian:bookworm-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpqxx-6.4 ca-certificates \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /app/build/sis /usr/local/bin/sis
USER 65532:65532
ENTRYPOINT ["/usr/local/bin/sis"]
CMD ["--help"]
