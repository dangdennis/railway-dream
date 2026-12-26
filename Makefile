.PHONY: start dev build test install

start:
	opam exec -- dune exec app

dev:
	opam exec -- dune exec --watch app

build:
	opam exec -- dune build

test:
	opam exec -- dune runtest

install:
	opam install . --deps-only --with-test
