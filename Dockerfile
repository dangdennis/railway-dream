FROM ocaml/opam:debian-13-ocaml-5.5@sha256:e14c728f9bae325f919f1000c5b9c75e700355e5cf2cb16e2bd52e2592fffb1b AS build

RUN sudo apt-get update && sudo apt-get install -y --no-install-recommends \
    libev-dev libgmp-dev libpq-dev libssl-dev pkg-config
WORKDIR /home/opam/app
COPY --chown=opam:opam app.opam ./
RUN opam repository set-url default https://opam.ocaml.org
RUN opam install -y --deps-only --with-test . -j 4

COPY --chown=opam:opam . .
RUN opam exec -- dune build --profile release @install @runtest

FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates libev4t64 libgmp10 libpq5 libssl3t64 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=build /home/opam/app/_build/default/bin/main.exe /usr/local/bin/server
USER nobody
ENTRYPOINT ["/usr/local/bin/server"]
