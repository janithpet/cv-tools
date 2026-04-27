BUILDPOINT = _build/default/bin/main.exe
ENTRYPOINT = build/main

OCAML_SOURCES:= \
	bin \
	lib \

$(BUILDPOINT): $(shell find $(OCAML_SOURCES) -type f)
	@dune build

.PHONY := \
	build \
	test \
	clean \
	eg-latex \
	eg-web


test: $(BUILDPOINT)
	@dune test

clean:
	@dune clean
	@rm -rf $(MODIFIED_SOURCES_LOCATION)

eg-latex: $(BUILDPOINT)
	$(BUILDPOINT) -t latex -o ./examples/latex/ ./examples
	cd examples/latex && lualatex cv.tex

eg-web: $(BUILDPOINT)
	$(BUILDPOINT) -t web -o ./examples/web/src/cv ./examples/
	cd examples/web && npm run dev
