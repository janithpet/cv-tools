(lang dune 3.11)

(name cv-tools)

(generate_opam_files true)

(source
 (github janithpet/cv-tools))

(authors "Janith Petangoda")

(maintainers "Janith Petangoda")

(license MIT)

(documentation https://github.com/janithpet/cv-tools)

(package
 (name cv-tools)
 (synopsis "A tool to generate multi-target CVs from annotated JSON files.")
 (description
  "A tool to generate multi-target CVs from annotated JSON files.")
 (depends
  (ocaml
   (= 4.14.1))
  dune
  core
  core_unix
  yojson
  (ocamlformat
   (= 0.27.0)))
 (tags
  (latex cv web parser "recursive descent")))
