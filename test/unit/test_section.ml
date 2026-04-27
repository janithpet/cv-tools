(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools

let unwrap = Core.Or_error.ok_exn

(* ────────────────────────────────────────────────────────────
   Helpers
   ──────────────────────────────────────────────────────────── *)

(** Write to a fresh temp file and return its path since no constructor is exposed *)
let with_tmpfile content f =
  let path = Filename.temp_file "test_section" ".json" in
  Fun.protect
    ~finally:(fun () -> try Sys.remove path with _ -> ())
    (fun () ->
      let oc = open_out path in
      output_string oc content;
      close_out oc;
      f path)

(** Build a minimal valid section JSON string. *)
let make_section_json ?(symbol = "work") ?(title = "Experience") ?(id = "experience") ?(items = [])
    () =
  let items_str =
    String.concat ",\n"
      (List.map
         (fun (loc, sd, ed, t, sub, skills, desc) ->
           let skills_str =
             "[" ^ String.concat ", " (List.map (fun s -> {|"|} ^ s ^ {|"|}) skills) ^ "]"
           in
           Printf.sprintf
             {|{"location":"%s","start_date":"%s","end_date":"%s","title":"%s","subtitle":"%s","skills":%s,"description":"%s"}|}
             loc sd ed t sub skills_str desc)
         items)
  in
  Printf.sprintf {|{"symbol":"%s","title":"%s","id":"%s","items":[%s]}|} symbol title id items_str

(** Convenience: load a Section.t from an inline JSON string. *)
let make_section ?symbol ?title ?id ?items () =
  let json = make_section_json ?symbol ?title ?id ?items () in
  with_tmpfile json (fun path -> unwrap (Section.from_file path))

let contains substring s =
  let n = String.length substring in
  let h = String.length s in
  let rec find i =
    if i + n > h then false else if String.sub s i n = substring then true else find (i + 1)
  in
  find 0

(* ────────────────────────────────────────────────────────────
   LaTeX output
   ──────────────────────────────────────────────────────────── *)

let%test "section latex contains \\section command" =
  let s = make_section () in
  let out = unwrap (Section.to_latex s) in
  contains {|\section|} out

let%test "section latex \\section uses the symbol field" =
  (* to_latex emits \section{\<symbol>}{...} *)
  let s = make_section ~symbol:"proj" () in
  let out = unwrap (Section.to_latex s) in
  contains {|\proj|} out

let%test "section latex contains the title" =
  let s = make_section ~title:"My Projects" () in
  let out = unwrap (Section.to_latex s) in
  contains "My Projects" out

let%test "section latex contains \\label with section id" =
  let s = make_section ~id:"projects" () in
  let out = unwrap (Section.to_latex s) in
  contains {|\label{sec:projects}|} out

let%test "section latex contains \\begin{cvtoolsentrylist}" =
  let s = make_section () in
  let out = unwrap (Section.to_latex s) in
  contains {|\begin{cvtoolsentrylist}|} out

let%test "section latex contains \\end{cvtoolsentrylist}" =
  let s = make_section () in
  let out = unwrap (Section.to_latex s) in
  contains {|\end{cvtoolsentrylist}|} out

let%test "section latex with one entry emits \\cvtoolsentry" =
  let items = [ ("London, UK", "Jan 2020", "Dec 2020", "Engineer", "Corp", [], "") ] in
  let s = make_section ~items () in
  let out = unwrap (Section.to_latex s) in
  contains {|\cvtoolsentry|} out

let%test "section latex with two entries emits two \\cvtoolsentry occurrences" =
  let items =
    [
      ("London, UK", "Jan 2020", "Dec 2020", "Engineer", "Corp A", [], "");
      ("Paris, FR", "Jan 2021", "Dec 2021", "Senior Engineer", "Corp B", [], "");
    ]
  in
  let s = make_section ~items () in
  let out = unwrap (Section.to_latex s) in
  (* count occurrences of \cvtoolsentry *)
  let count sub str =
    let n = String.length sub in
    let h = String.length str in
    let c = ref 0 in
    for i = 0 to h - n do
      if String.sub str i n = sub then incr c
    done;
    !c
  in
  count {|\cvtoolsentry|} out = 2

let%test "section latex empty items still has entrylist delimiters" =
  let s = make_section ~items:[] () in
  let out = unwrap (Section.to_latex s) in
  contains {|\begin{cvtoolsentrylist}|} out && contains {|\end{cvtoolsentrylist}|} out

let%test "section latex title goes through DSL (highlight)" =
  let s = make_section ~title:"$hOCaml%h Tools" () in
  let out = unwrap (Section.to_latex s) in
  contains {|\cvtoolshighlight{OCaml}|} out

(* ────────────────────────────────────────────────────────────
   Web / JSON output
   ──────────────────────────────────────────────────────────── *)

let%test "section web output contains opening brace" =
  let s = make_section () in
  let out = unwrap (Section.to_web s) in
  String.contains out '{'

let%test "section web output contains \"title\" key" =
  let s = make_section ~title:"Education" () in
  let out = unwrap (Section.to_web s) in
  contains {|"title"|} out

let%test "section web output contains the title value" =
  let s = make_section ~title:"Education" () in
  let out = unwrap (Section.to_web s) in
  contains "Education" out

let%test "section web output contains \"id\" key" =
  let s = make_section ~id:"education" () in
  let out = unwrap (Section.to_web s) in
  contains {|"id"|} out

let%test "section web output contains the id value" =
  let s = make_section ~id:"education" () in
  let out = unwrap (Section.to_web s) in
  contains "education" out

let%test "section web output contains \"items\" key" =
  let s = make_section () in
  let out = unwrap (Section.to_web s) in
  contains {|"items"|} out

let%test "section web output with one entry is non-empty" =
  let items = [ ("London, UK", "Jan 2020", "Dec 2020", "Engineer", "Corp", [], "") ] in
  let s = make_section ~items () in
  let out = unwrap (Section.to_web s) in
  String.length out > 0

let%test "section web output symbol field is ignored (no symbol key expected)" =
  (* symbol is explicitly dropped in to_web with [let _ = symbol] *)
  let s = make_section ~symbol:"work" () in
  let out = unwrap (Section.to_web s) in
  (* The key "symbol" should NOT appear in the web output *)
  not (contains {|"symbol"|} out)

let%test "section web title goes through DSL (highlight)" =
  let s = make_section ~title:"$hOCaml%h Tools" () in
  let out = unwrap (Section.to_web s) in
  contains "<span class='cv-tools-highlight'>OCaml</span>" out

let%test "section web id goes through DSL (plain text)" =
  let s = make_section ~id:"my-section" () in
  let out = unwrap (Section.to_web s) in
  contains "my-section" out

(* TODO: Add tests for errors *)
