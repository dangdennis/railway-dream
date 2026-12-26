(lang dune 3.22)
(name app)
(generate_opam_files true)
(source (github dangdennis/railway-dream))
(authors "Dennis Dang")
(license MIT)
(maintainers "dangdennis")
(implicit_transitive_deps false)

(package
 (name app)
 (synopsis "Railway starter with Dream and a PostgreSQL todo API")
 (depends
  (ocaml (= 5.5.2))
  dune
  (dream (= 2.0.0))
  (caqti (>= 3.0.0))
  caqti-lwt
  caqti-driver-postgresql
  lwt
  uri
  yojson))
