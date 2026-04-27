(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools

let unwrap = Core.Or_error.ok_exn

(* ────────────────────────────────────────────────────────────
   Helper
   ──────────────────────────────────────────────────────────── *)
let parse_to_latex s =
  s |> Tokens.of_string |> Descriptions.parse |> unwrap |> Descriptions.to_latex

let parse_to_web s = s |> Tokens.of_string |> Descriptions.parse |> unwrap |> Descriptions.to_web

let parse_fails s =
  match s |> Tokens.of_string |> Descriptions.parse with Ok _ -> false | Error _ -> true

let parse_error_msg s =
  match s |> Tokens.of_string |> Descriptions.parse with
  | Ok _ -> ""
  | Error e -> Core.Error.to_string_hum e

let error_contains substring s =
  let msg = parse_error_msg s in
  let n = String.length substring and h = String.length msg in
  let rec find i =
    if i + n > h then false else if String.sub msg i n = substring then true else find (i + 1)
  in
  find 0

(* ────────────────────────────────────────────────────────────
   Plain
   ──────────────────────────────────────────────────────────── *)

let%test "plain text latex" = parse_to_latex "Hello, world!" = "Hello, world!"
let%test "plain text web" = parse_to_web "Hello, world!" = "Hello, world!"

let%test "plain text latex escapes" =
  let cases = [ ({|\$|}, "$"); ({|10\%|}, {|10\%|}) ] in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "plain text web escapes" =
  let cases = [ ({|\$|}, "$"); ({|10\%|}, "10%") ] in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

let%test "empty string produces empty output (latex)" = parse_to_latex "" = ""
let%test "empty string produces empty output (web)" = parse_to_web "" = ""

(* ────────────────────────────────────────────────────────────
   Escaped characters
   ──────────────────────────────────────────────────────────── *)

let%test "escaped characters to latex" =
  let cases =
    [
      ({|\$50|}, "$50");
      ({|10\%|}, {|10\%|});
      ({|$u-https://link\$%-testing\$%%u|}, "\\cvtoolslink{https://link$}{testing$}");
      ({|$u-https://link\%%-testing\%%%u|}, "\\cvtoolslink{https://link\\%}{testing\\%}");
      ("100\\% complete", {|100\% complete|});
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "escaped characters to web" =
  let cases =
    [
      ({|cost \$100 \%|}, "cost $100 %");
      ( {|$u-https://link\$%-testing\$%%u|},
        "<a class='cv-tools-link' href='https://link$'>testing$</a>" );
      ( {|$u-https://link\%%-testing\%%%u|},
        "<a class='cv-tools-link' href='https://link%'>testing%</a>" );
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

(* ────────────────────────────────────────────────────────────
   Highlight
   ──────────────────────────────────────────────────────────── *)

let%test "highlight renders as latex \\cvtoolshighlight{}" =
  parse_to_latex "$hOCaml%h" = {|\cvtoolshighlight{OCaml}|}

let%test "highlight renders as html span in web" =
  parse_to_web "$hOCaml%h" = "<span class='cv-tools-highlight'>OCaml</span>"

let%test "highlight with surrounding text" =
  parse_to_latex "I use $hOCaml%h daily." = {|I use \cvtoolshighlight{OCaml} daily.|}

let%test "nested highlight contains inner text" =
  (* $h can contain plain text only; verify the outer wrapper is correct *)
  parse_to_latex "$htype-safe%h DSL" = {|\cvtoolshighlight{type-safe} DSL|}

let%test "highlight parases escaped characters to latex" =
  let cases =
    [ ({|$h\$cost%h|}, {|\cvtoolshighlight{$cost}|}); ({|$h10\%%h|}, {|\cvtoolshighlight{10\%}|}) ]
  in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "highlight parses escaped characters to web" =
  let cases =
    [
      ({|$h\$cost%h|}, "<span class='cv-tools-highlight'>$cost</span>");
      ({|$h10\%%h|}, "<span class='cv-tools-highlight'>10%</span>");
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

(* ────────────────────────────────────────────────────────────
   URL
   ──────────────────────────────────────────────────────────── *)

let%test "url renders as latex \\cvtoolslink{}{}" =
  parse_to_latex "$u-https://example.com%-Example%%u"
  = {|\cvtoolslink{https://example.com}{Example}|}

let%test "url renders as html anchor in web" =
  parse_to_web "$u-https://example.com%-Example%%u"
  = "<a class='cv-tools-link' href='https://example.com'>Example</a>"

let%test "url with highlighted link text" =
  parse_to_latex "$u-https://example.com%-$hExample%h%%u"
  = {|\cvtoolslink{https://example.com}{\cvtoolshighlight{Example}}|}

let%test "url parses escaped characters to latex" =
  let cases =
    [
      ({|$u-https://ex.com/\$id%-label%%u|}, {|\cvtoolslink{https://ex.com/$id}{label}|});
      ({|$u-https://ex.com%-la\$bel%%u|}, {|\cvtoolslink{https://ex.com}{la$bel}|});
      ({|$u-https://ex.com%-la\%bel%%u|}, {|\cvtoolslink{https://ex.com}{la\%bel}|});
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "url parses escaped characters to web" =
  let cases =
    [
      ( {|$u-https://ex.com/\$id%-label%%u|},
        "<a class='cv-tools-link' href='https://ex.com/$id'>label</a>" );
      ( {|$u-https://ex.com%-la\$bel%%u|},
        "<a class='cv-tools-link' href='https://ex.com'>la$bel</a>" );
      ( {|$u-https://ex.com%-la\%bel%%u|},
        "<a class='cv-tools-link' href='https://ex.com'>la%bel</a>" );
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

(* ────────────────────────────────────────────────────────────
   Reference
   ──────────────────────────────────────────────────────────── *)

let%test "reference renders as latex \\hyperref" =
  parse_to_latex "$r-education%-Education section%%r"
  = {|\hyperref[sec:education]{Education section}|}

let%test "reference renders as anchor in web" =
  parse_to_web "$r-education%-Education section%%r"
  = "<a class='cv-tools-link' href='education'>Education section</a>"

let%test "reference parses escaped characters to latex" =
  let cases =
    [
      ({|$r-sec\$1%-See \$section%%r|}, {|\hyperref[sec:sec$1]{See $section}|});
      ({|$r-education%-cost \%-off%%r|}, {|\hyperref[sec:education]{cost \%-off}|});
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "reference parses escaped characters to web" =
  let cases =
    [
      ({|$r-sec\$1%-See \$section%%r|}, "<a class='cv-tools-link' href='sec$1'>See $section</a>");
      ({|$r-education%-cost \%-off%%r|}, "<a class='cv-tools-link' href='education'>cost %-off</a>");
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

(* ────────────────────────────────────────────────────────────
   List
   ──────────────────────────────────────────────────────────── *)

let%test "single-item list renders correctly in latex" =
  parse_to_latex "$l-First item%-%l" = {|\begin{cvtoolslist}\item{First item}\end{cvtoolslist}|}

let%test "multi-item list renders correctly in latex" =
  parse_to_latex "$l-Alpha%--Beta%-%l"
  = {|\begin{cvtoolslist}\item{Alpha}\item{Beta}\end{cvtoolslist}|}

let%test "single-item list renders correctly in web" =
  parse_to_web "$l-First item%-%l" = "<ul class='cv-tools-list'><li>First item</li></ul>"

let%test "multi-item list renders correctly in web" =
  parse_to_web "$l-Alpha%--Beta%-%l" = "<ul class='cv-tools-list'><li>Alpha</li><li>Beta</li></ul>"

let%test "list item containing a highlight" =
  parse_to_latex "$l-Built a $hsystem%h.%-%l"
  = {|\begin{cvtoolslist}\item{Built a \cvtoolshighlight{system}.}\end{cvtoolslist}|}

let%test "list item containing a url" =
  parse_to_latex "$l-See $u-https://ex.com%-docs%%u.%-%l"
  = {|\begin{cvtoolslist}\item{See \cvtoolslink{https://ex.com}{docs}.}\end{cvtoolslist}|}

let%test "list parses escaped characters to latex" =
  let cases =
    [
      ({|$l-cost \$100%-%l|}, {|\begin{cvtoolslist}\item{cost $100}\end{cvtoolslist}|});
      ({|$l-10\% off%-%l|}, {|\begin{cvtoolslist}\item{10\% off}\end{cvtoolslist}|});
      ( {|$l-\$first%--\$second%-%l|},
        {|\begin{cvtoolslist}\item{$first}\item{$second}\end{cvtoolslist}|} );
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_latex input = expected) cases

let%test "list parses escaped characters to  web" =
  let cases =
    [
      ({|$l-cost \$100%-%l|}, "<ul class='cv-tools-list'><li>cost $100</li></ul>");
      ({|$l-10\% off%-%l|}, "<ul class='cv-tools-list'><li>10% off</li></ul>");
      ( {|$l-\$first%--\$second%-%l|},
        "<ul class='cv-tools-list'><li>$first</li><li>$second</li></ul>" );
    ]
  in
  List.for_all (fun (input, expected) -> parse_to_web input = expected) cases

(* ────────────────────────────────────────────────────────────
   Compound expressions
   ──────────────────────────────────────────────────────────── *)

let%test "text before and after a list" =
  parse_to_latex "Intro.$l-Item%-%l Outro."
  = {|Intro.\begin{cvtoolslist}\item{Item}\end{cvtoolslist} Outro.|}

let%test "multiple highlights in sequence" =
  parse_to_latex "$hFoo%h and $hBar%h" = {|\cvtoolshighlight{Foo} and \cvtoolshighlight{Bar}|}

let%test "highlight followed by url latex" =
  parse_to_latex "$hNote%h: see $u-https://ex.com%-docs%%u."
  = {|\cvtoolshighlight{Note}: see \cvtoolslink{https://ex.com}{docs}.|}

let%test "highlight followed by url web" =
  parse_to_web "$hNote%h: see $u-https://ex.com%-docs%%u."
  = "<span class='cv-tools-highlight'>Note</span>: see <a class='cv-tools-link' \
     href='https://ex.com'>docs</a>."

let%test "url followed by reference latex" =
  parse_to_latex "$u-https://ex.com%-link%%u and $r-sec%-section%%r"
  = {|\cvtoolslink{https://ex.com}{link} and \hyperref[sec:sec]{section}|}

let%test "url followed by reference web" =
  parse_to_web "$u-https://ex.com%-link%%u and $r-sec%-section%%r"
  = "<a class='cv-tools-link' href='https://ex.com'>link</a> and <a class='cv-tools-link' \
     href='sec'>section</a>"

let%test "two lists in sequence latex" =
  parse_to_latex "$l-A%-%l and $l-B%-%l"
  = {|\begin{cvtoolslist}\item{A}\end{cvtoolslist} and \begin{cvtoolslist}\item{B}\end{cvtoolslist}|}

let%test "two lists in sequence web" =
  parse_to_web "$l-A%-%l and $l-B%-%l"
  = "<ul class='cv-tools-list'><li>A</li></ul> and <ul class='cv-tools-list'><li>B</li></ul>"

let%test "highlight inside reference text latex" =
  parse_to_latex "$r-sec%-see $hthis%h section%%r"
  = {|\hyperref[sec:sec]{see \cvtoolshighlight{this} section}|}

let%test "highlight inside reference text web" =
  parse_to_web "$r-sec%-see $hthis%h section%%r"
  = "<a class='cv-tools-link' href='sec'>see <span class='cv-tools-highlight'>this</span> \
     section</a>"

let%test "list with url and highlight items latex" =
  parse_to_latex "$l-$hFirst%h item%--see $u-https://ex.com%-link%%u.%-%l"
  = {|\begin{cvtoolslist}\item{\cvtoolshighlight{First} item}\item{see \cvtoolslink{https://ex.com}{link}.}\end{cvtoolslist}|}

let%test "list with url and highlight items web" =
  parse_to_web "$l-$hFirst%h item%--see $u-https://ex.com%-link%%u.%-%l"
  = "<ul class='cv-tools-list'><li><span class='cv-tools-highlight'>First</span> item</li><li>see \
     <a class='cv-tools-link' href='https://ex.com'>link</a>.</li></ul>"

(* ────────────────────────────────────────────────────────────
   Edge cases and complex nesting
   ──────────────────────────────────────────────────────────── *)

let%test "multiline string is preserved" = parse_to_latex "Line 1\nLine 2" = "Line 1\nLine 2"

let%test "nested highlight in list item" =
  parse_to_latex "$l-Item $hwith highlight%h%-%l"
  = {|\begin{cvtoolslist}\item{Item \cvtoolshighlight{with highlight}}\end{cvtoolslist}|}

let%test "highlight within a URL" =
  parse_to_web "$u-https://ex.com%-$hClick Here%h%%u"
  = "<a class='cv-tools-link' href='https://ex.com'><span class='cv-tools-highlight'>Click \
     Here</span></a>"

let%test "unescaped percent terminates parsing (current behavior check)" =
  (* *)
  parse_to_latex "100% of cases" = "100"

let%test "fully escaped special characters" = parse_to_latex {|\$ \$h \% \%h|} = {|$ $h \% \%h|}

(* ────────────────────────────────────────────────────────────
   Errors
   ──────────────────────────────────────────────────────────── *)

(* Escaped character *)
let%test "escape at end of input returns error" = parse_fails {|text\|}

let%test "escape at end: message mentions 'Escaped character'" =
  error_contains "Escaped character" {|text\|}

(* Unknown command *)
let%test "unknown command character returns error" = parse_fails "$z"
let%test "unknown command: message mentions valid follow characters" = error_contains "'h'" "$z"

(* $ with no following character *)
let%test "bare dollar at end of input returns error" = parse_fails "$"
let%test "bare dollar: message mentions Ran out of tokens" = error_contains "Ran out of tokens" "$"

(* Highlight — unclosed (EOF inside body) *)
let%test "highlight: unclosed body returns error" = parse_fails "$hno closing tag"

let%test "highlight: unclosed body message mentions Highlight" =
  error_contains "Highlight" "$hno closing tag"

(* Highlight — closed with wrong tag letter *)
let%test "highlight: wrong closing letter returns error" = parse_fails "$htext%l"
let%test "highlight: wrong closing letter message mentions 'h'" = error_contains "'h'" "$htext%l"

(* Highlight — % at end of input after body *)
let%test "highlight: percent at EOF after body returns error" = parse_fails "$htext%"

let%test "highlight: percent at EOF message mentions Highlight" =
  error_contains "Highlight" "$htext%"

(* List — item not started with - *)
let%test "list: item not starting with dash returns error" = parse_fails "$lx"
let%test "list: item not starting with dash message mentions '-'" = error_contains "'-'" "$lx"

(* List — list item closed with wrong tag letter *)
let%test "list: item closed with wrong tag returns error" = parse_fails "$l-item%x-%l"
let%test "list: item wrong closing tag message mentions '-'" = error_contains "'-'" "$l-item%x-%l"

(* List — list item body truncated (EOF after opening %-) *)
let%test "list: item truncated at EOF returns error" = parse_fails "$l-item%-"
let%test "list: item truncated message mentions List" = error_contains "List" "$l-item%-"

(* List — list item not terminated with %- *)
let%test "list: item missing %- terminator returns error" = parse_fails "$l-item"

let%test "list: item missing terminator message mentions ListItem" =
  error_contains "ListItem" "$l-item"

(* List — list not terminated with %l *)
let%test "list: missing %l terminator returns error" = parse_fails "$l-item%-%"
let%test "list: missing %l message mentions 'l'" = error_contains "'l'" "$l-item%-%"

(* List — list closed with wrong tag letter *)
let%test "list: closed with wrong tag letter returns error" = parse_fails "$l-item%-%x"
let%test "list: wrong closing tag message mentions 'l'" = error_contains "'l'" "$l-item%-%x"

(* URL — not started with dash *)
let%test "url: link not started with dash returns error" = parse_fails "$ux"
let%test "url: link not started with dash message mentions URL" = error_contains "URL" "$ux"

(* URL — link not terminated (EOF after link text) *)
let%test "url: link missing %- terminator returns error" = parse_fails "$u-https://ex.com"

let%test "url: link missing terminator message mentions URL link" =
  error_contains "URL link" "$u-https://ex.com"

(* URL — link separator is not % *)
let%test "url: link not concluded with % returns error" = parse_fails "$u-https://ex.comx"

let%test "url: link bad separator message mentions URL link" =
  error_contains "URL link" "$u-https://ex.comx"

(* URL — text body truncated at EOF *)
let%test "url: text missing % terminator returns error" = parse_fails "$u-https://ex.com%-label"

let%test "url: text missing terminator message mentions URL text" =
  error_contains "URL text" "$u-https://ex.com%-label"

(* URL — text not concluded with % *)
let%test "url: text not ending with % returns error" = parse_fails "$u-https://ex.com%-label%x%u"

let%test "url: text bad terminator message mentions URL" =
  error_contains "URL" "$u-https://ex.com%-label%x%u"

(* URL — outer closing letter missing (EOF after %) *)
let%test "url: outer closing letter missing returns error" =
  parse_fails "$u-https://ex.com%-label%%"

let%test "url: outer closing letter missing message mentions URL" =
  error_contains "URL" "$u-https://ex.com%-label%%"

(* URL — outer closing letter wrong *)
let%test "url: outer closing letter wrong returns error" = parse_fails "$u-https://ex.com%-label%%x"

let%test "url: outer closing letter wrong message mentions 'u'" =
  error_contains "'u'" "$u-https://ex.com%-label%%x"

(* REFERENCE — mirrors URL; spot-check label propagation *)
let%test "reference: link not started with dash returns error" = parse_fails "$rx"
let%test "reference: message mentions REFERENCE not URL" = error_contains "REFERENCE" "$rx"
