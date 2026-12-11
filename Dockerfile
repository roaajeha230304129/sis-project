FROM ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    g++ cmake make pkg-config pkg-config libpqxx-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY . .
RUN cmake -B build -DCMAKE_BUILD_TYPE=Release && cmake --build build

CMD ["./build/sis"]
