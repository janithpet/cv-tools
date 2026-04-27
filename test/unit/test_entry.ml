(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools

let unwrap = Core.Or_error.ok_exn

let make_entry ?(location = "City, CC") ?(start_date = "Jan 2020") ?(end_date = "Dec 2020")
    ?(title = "Software Engineer") ?(subtitle = "Example Corp") ?(skills = []) ?(description = "")
    () =
  let json =
    `Assoc
      [
        ("location", `String location);
        ("start_date", `String start_date);
        ("end_date", `String end_date);
        ("title", `String title);
        ("subtitle", `String subtitle);
        ("skills", `List (List.map (fun s -> `String s) skills));
        ("description", `String description);
      ]
  in
  unwrap (Entry.from_json json)

(* ────────────────────────────────────────────────────────────
   LaTeX
   ──────────────────────────────────────────────────────────── *)

let contains substring s =
  let n = String.length substring in
  let h = String.length s in
  let rec find i =
    if i + n > h then false else if String.sub s i n = substring then true else find (i + 1)
  in
  find 0

let%test "entry latex contains \\cvtoolsentry command" =
  let e = make_entry () in
  let out = unwrap (Entry.to_latex e) in
  contains {|\cvtoolsentry|} out

let%test "entry latex contains location" =
  let e = make_entry ~location:"Paris, FR" () in
  contains "Paris, FR" (unwrap (Entry.to_latex e))

let%test "entry latex contains title" =
  let e = make_entry ~title:"Lead Engineer" () in
  contains "Lead Engineer" (unwrap (Entry.to_latex e))

let%test "entry latex contains start and end dates" =
  let e = make_entry ~start_date:"Mar 2021" ~end_date:"Aug 2023" () in
  let out = unwrap (Entry.to_latex e) in
  contains "Mar 2021" out && contains "Aug 2023" out

let%test "skills are comma-separated in latex" =
  let e = make_entry ~skills:[ "Rust"; "Go"; "C" ] () in
  contains "Rust, Go, C" (unwrap (Entry.to_latex e))

let%test "description DSL is rendered inside latex entry" =
  let e = make_entry ~description:"$hkey result%h" () in
  contains {|\cvtoolshighlight{key result}|} (unwrap (Entry.to_latex e))

(* ────────────────────────────────────────────────────────────
   Web
   ──────────────────────────────────────────────────────────── *)

let%test "entry web output is valid-ish JSON (contains braces)" =
  let e = make_entry () in
  let out = unwrap (Entry.to_web e) in
  String.contains out '{' && String.contains out '}'

let%test "entry web output contains title field" =
  let e = make_entry ~title:"Compiler Engineer" () in
  contains "Compiler Engineer" (unwrap (Entry.to_web e))

let%test "entry web output renders description DSL to html" =
  let e = make_entry ~description:"$hresult%h" () in
  contains "<span class='cv-tools-highlight'>result</span>" (unwrap (Entry.to_web e))

let%test "empty end_date is preserved in web output" =
  let e = make_entry ~end_date:"" () in
  (* end_date key should still appear, just with empty value *)
  contains "end_date" (unwrap (Entry.to_web e))

(* TODO: Add tests for errors *)
