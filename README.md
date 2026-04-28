# cv-tools

> A tool to generate multi-target CVs from annotated JSON files

A tool written in OCaml for generating LaTeX and web-ready output from JSON CV data. It uses a custom parser for a lightweight DSL to manage content and formatting across different output targets.

I use `cv-tools` in my [personal website](https://janith.io) along with some Github actions to build both the `pdf` and the [CV page](https://janith.io/cv).


> [!NOTE]
> This project is still in development and thus error messages and the like are geared towards development rather than user friendliness.


## Table of Contents

- [Quick Start](#quick-start)
- [Usage](#usage)
  - [CLI Reference](#cli-reference)
  - [The CV DSL](#the-cv-dsl)
  - [Input Format](#input-format)
  - [LaTeX example](#latex-example)
  - [Web example](#web-example)
  - [LaTeX Integration](#latex-integration)
- [Development](#development)
  - [Project Structure](#project-structure)
  - [Prerequisites](#prerequisites)
  - [Build](#build)
  - [Running the Tests](#running-the-tests)

---

## Quick Start

This walks you through generating a CV output using the example JSON files included in [`examples/`](https://github.com/janithpet/cv-tools/tree/main/examples).

**1. Install OCaml dependencies and build:**

You will need to have installed [`opam`](https://opam.ocaml.org/doc/Install.html) and [`Dune`](https://dune.build/install)
```bash
opam install core core_unix yojson
make build
```

This will build the `cv-tools` executable,, found in `./_build/default/bin/main.exe`. You can copy this to your binaries folder as `cv-tools` to make available to your system globally.

**2. Inspect the example inputs:**

The following three example section files can be used as a starting point:

- [`examples/education.json`](examples/education.json)
- [`examples/experience.json`](examples/experience.json)
- [`examples/projects.json`](examples/projects.json)

These demonstrate the full range of DSL. Copy and adapt them for your own sections.

**3. Generate LaTeX output:**

```bash
mkdir -p output/
./_build/default/bin/main.exe -t latex -o output/ examples/
```

This writes one `.tex` file per section into `output/`. To compile to a PDF, see [LaTeX example](#latex-example).

**4. Generate web JSON output:**

```bash
mkdir -p output/
./_build/default/bin/main.exe -t web -o output/ examples/
```

This writes expanded JSON files (with DSL resolved to HTML) into `output/`. To view them in a live Astro site, see [Web example](#web-example).

---

# Usage

## CLI Reference

`cv-tools` takes a **directory of JSON files** as input and writes translated files to an output directory.

```bash
# Export to LaTeX
./_build/default/bin/main.exe -t latex -o <output_dir> <input_dir>

# Export to Web JSON
./_build/default/bin/main.exe -t web -o <output_dir> <input_dir>
```

| Flag / Argument | Description |
| :--- | :--- |
| `-t latex \| web` | Output format |
| `-o <dir>` | Directory to write output files into |
| `<input_dir>` | Directory containing your `.json` CV section files |

> [!WARNING]
> The output directory must already exist — `cv-tools` will not create it automatically.


## The `cv-tools` DSL

String fields in your JSON files support a lightweight DSL.

- Commands open with `$<type>` and close with `%<type>`.

- Commands that contain two parts (`url`, `reference`) separate each part with a `-` command; end the first part with `%-` and the second part with `%`, followed by `%<type>` to end the base command.

- Commands that contain an arbitrary number of parts (`list`) similarly separate each part with `-` and always end each part (including the final part) with `%-`.

| Feature | Command | Syntax | LaTeX output | Web output |
| :--- | :--- | :--- | :--- | :--- |
| **Highlight** | `h` | `$hText%h` | `\cvtoolshighlight{text}` | `<span class='cv-tools-highlight'>text</span>` |
| **List** | `l` |  `$l-item 1%--item 2%-%l` | `\begin{cvtoolslist}\item{item 1}\item{item 2}\end{cvtoolslist}` | `<ul class='cv-tools-list'><li>Item 1</li><li>Item 2</li></ul>` |
| **URL** | `u` |  `$u-https://url%-label%-u` | `\cvtoolslink{url}{label}` | `<a class='cv-tools-link' href='url'>label</a>` |
| **Reference** | `r` |  `$r-section_id%-Label%%r` | `\hyperref[sec:section_id]{Label}` | `<a class='cv-tools-link' href='section_id'>Label</a>` |
| **Escaping** | NA |  `\$`, `\%`, `\\` | literal `$`, `\%`, `\`. `%` | literal `$`, `%`, `\` |

> [!TIP]
> - Use **Highlight** to draw attention to key terms.
> - Use **Reference** to cross-link sections within the same CV (e.g. linking an Experience entry to the Publications section).
> - Use **Url** to link to external websites.


## `JSON` Input Format

`cv-tools` expects one JSON file per CV section. The filename (without `.json`) becomes the output filename. E.g., `experience.json` becomes `experience.tex` for the LateX output.

### Section fields

Each JSON file should contain an object with the following fields: 

| Field | Type | DSL supported | Description |
| :--- | :--- | :---: | :--- |
| `symbol` | string | No | A FontAwesome command name (e.g. `faGraduationCap`) used as the section icon in LaTeX. Ignored in web output. |
| `title` | string | Yes | The section heading. |
| `id` | string | Yes | A unique identifier used as the LaTeX `\label` and the JSON `id` field. Should be a plain slug (e.g. `experience`). |
| `items` | array | — | List of entry objects (see below). |

### Entry fields

Each item in the `items` field should have the following fields. These detail what each CV enty in a section should contain. E.g., under the Experience section, each entry would cover your a particular work place.

| Field | Type | DSL supported | Description |
| :--- | :--- | :---: | :--- |
| `title` | string | Yes | Job title, degree name, or project title. |
| `subtitle` | string | Yes | Organisation or institution name. |
| `location` | string | Yes | City, country, or "Remote". |
| `start_date` | string | Yes | Start date (free-form, e.g. `Jan 2020`). |
| `end_date` | string | Yes | End date, or `Present` for ongoing roles. |
| `skills` | array of strings | Yes | Tags shown as a comma-separated list. Each element is DSL-parsed independently. |
| `description` | string | Yes | The main body text. Supports the full DSL including lists, highlights, links, and references. |

Every string field marked **DSL supported** is parsed by the DSL, so you can embed highlights, links, and lists.

> [!WARNING]
> `cv-tools` does not check for the sensibility of where the DSL is used. Some cases (e.g., using a `list` command in a `title`) might produce unexpected outcomes!

> [!NOTE]
> `cv-tools` processes every `.json` file found in the input directory.


### Example

```json
{
  "symbol": "faHashtag",
  "title": "Professional Experience",
  "id": "experience",
  "items": [
    {
      "location": "London, UK",
      "start_date": "Jan 2020",
      "end_date": "Present",
      "title": "Senior Engineer",
      "subtitle": "$hTech Corp%h",
      "skills": ["OCaml", "LaTeX", "JSON"],
      "description": "$l-Designed and implemented a $hdistributed pipeline%h.%--Reduced costs by $h40\\%%h through caching.%-%l"
    }
  ]
}
```

## LaTeX example

Make sure to have the following dependencies installed:

| Dependency | Notes |
| :--- | :--- |
| [LuaLaTeX](https://www.luatex.org/) | Used to compile `cv.tex` to PDF; included in most TeX distributions (TeX Live, MiKTeX) |
| [`fontawesome5`](https://ctan.org/pkg/fontawesome5) | LaTeX package for icons; available via your TeX distribution's package manager |
| [`fontspec`](https://ctan.org/pkg/fontspec) | LaTeX package for font loading (requires LuaLaTeX or XeLaTeX) |

**Before running**, open [`examples/latex/cv.tex`](examples/latex/cv.tex) and fill in the personal detail variables at the top of the file:

```latex
\newcommand{\cvName}{Your Name}
\newcommand{\cvWebsiteURL}{<your personal website>}
\newcommand{\cvWebsiteLabel}{<your website label>}
\newcommand{\cvEmail}{your email}
\newcommand{\cvGithub}{https://github.com}
\newcommand{\cvLocation}{City, Country}
...
```

The following runs the latex example: 

```bash
make eg-latex
```

This runs two commands in sequence:

```bash
# 1. Translate the JSON sections to .tex files in examples/latex/
./_build/default/bin/main.exe -t latex -o ./examples/latex/ ./examples

# 1.1 `cd` into `example/latex`
cd example/latex

# 2. Compile the main document to PDF
lualatex cv.tex
```

The generated `.tex` section files are `\input`-ed to `cv.tex` and compiled by LuaLaTeX into a PDF using the custom [`cv.cls`](examples/latex/cv.cls) document class.

You can find the generated PDF file in `examples/latex/cv.pdf`.

> [!NOTE]
> If you run `lualatex` manually rather than via `make eg-latex`, run it from the `examples/latex/` directory.


## Web example

Make sure to have the following dependencies installed:

| Dependency | Version | Notes |
| :--- | :--- | :--- |
| [Node.js](https://nodejs.org/) | `≥ 22.12.0` | JavaScript runtime |
| [npm](https://www.npmjs.com/) | bundled with Node.js | Package manager |


Install [Node dependencies](https://github.com/janithpet/cv-tools/blob/main/examples/web/package.json) once from the `examples/web/` directory:

```bash
cd examples/web && npm install

# Return to the project root
cd ../../ 
```

**Before running**, open [`examples/web/src/config.ts`](examples/web/src/config.ts) and fill in your details:

```ts
export const name     = "Your Name";
export const website  = "<your personal website>";
export const email    = "<your email>";
export const github   = "https://github.com";
export const linkedin = "https://linkedin.com";
```

To use your own photo, place it at `examples/web/public/me.png` and update the `src` in [`Hero.astro`](examples/web/src/components/Hero.astro) from `/me.svg` to `/me.png`.

The following runs the web example (from the project root): 

```bash
make eg-web
```

This runs two commands in sequence:

```bash
# 1. Translate the JSON sections to web JSON in examples/web/src/cv/
./_build/default/bin/main.exe -t web -o ./examples/web/src/cv ./examples/

# 1.1 `cd` into `example/web`
cd example/web

# 2. Start the Astro development server
npm run dev
```

The second command runs `npm run dev` from `examples/web/`, starting the Astro dev server at `http://localhost:4321`. The site has two pages:

| Route | Description |
| :--- | :--- |
| `/` | Landing page with your name, photo, and social links |
| `/cv` | Full CV built from the generated JSON files |

---

# Development

## Project Structure

```
cv-tools/
├── bin/                    # CLI entry point (main.ml)
├── lib/                    # Core parsing and translation library
├── examples/
│   ├── education.json      # Sample CV section files (input)
│   ├── experience.json
│   ├── projects.json
│   ├── latex/              # LaTeX example
│   │   ├── cv.cls          # Custom LaTeX document class
│   │   ├── cv.tex          # Main LaTeX document (edit personal details here)
│   │   └── *.tex           # ← generated output (git-ignored)
│   └── web/                # Astro web example
│       ├── src/
│       │   ├── config.ts   # Personal details (edit this)
│       │   ├── components/ # Astro components
│       │   ├── layouts/    # Page layout
│       │   ├── pages/      # index and cv routes
│       │   └── cv/         # ← generated JSON output (git-ignored)
│       └── package.json
└── test/
    ├── unit/               # Inline unit tests (ppx_inline_test)
    └── integration/        # Cram integration tests
```

## Prerequisites

### Core (required to build and run the CLI)

| Dependency | Version | Notes |
| :--- | :--- | :--- |
| [OCaml](https://ocaml.org/docs/installing-ocaml) | `= 4.14.1` | Managed via OPAM |
| [Dune](https://dune.build/) | `≥ 3.11` | Build system |
| `core` | latest | Jane Street standard library extensions |
| `core_unix` | latest | Unix bindings used by the CLI argument parser |
| `yojson` | latest | JSON parsing for reading section files |

```bash
opam install core core_unix yojson
```

### LaTeX example (required for `make eg-latex`)

| Dependency | Notes |
| :--- | :--- |
| [LuaLaTeX](https://www.luatex.org/) | Used to compile `cv.tex` to PDF; included in most TeX distributions (TeX Live, MiKTeX) |
| `fontawesome5` | LaTeX package for icons; available via your TeX distribution's package manager |
| `fontspec` | LaTeX package for font loading (requires LuaLaTeX or XeLaTeX) |

### Web example (required for `make eg-web`)

| Dependency | Version | Notes |
| :--- | :--- | :--- |
| [Node.js](https://nodejs.org/) | `≥ 22.12.0` | JavaScript runtime |
| [npm](https://www.npmjs.com/) | bundled with Node.js | Package manager |

Install [Node dependencies](https://github.com/janithpet/cv-tools/blob/main/examples/web/package.json) once from the `examples/web/` directory:

```bash
cd examples/web && npm install
```

---

## Build

```bash
# Build via Makefile
make build

# Or build directly with Dune
dune build
```

The compiled binary is available at `./_build/default/bin/main.exe` after either command.

---

## Running the Tests

The test suite is split into **unit tests** and **integration tests**.

### Run all tests

```bash
make test
# or equivalently:
dune test
```

### Run a specific suite

```bash
# Unit tests only
dune test test/unit

# Integration tests only
dune test test/integration
```

### Force a full re-run

```bash
dune clean && dune test
```

---

## License

This project is licensed under the terms specified in the [LICENSE](LICENSE) file.
