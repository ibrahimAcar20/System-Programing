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

# Open a shell for development until the CLI target is ready.
CMD ["/bin/bash"]
