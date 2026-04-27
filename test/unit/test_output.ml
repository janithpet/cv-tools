(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools

let%test "of_string latex and extension" = Output.extension (Output.of_string "latex") = ".tex"
let%test "of_string web and extension" = Output.extension (Output.of_string "web") = ".json"

let%test "of_string invalid" =
  try
    let _ = Output.of_string "invalid" in
    false
  with Failure _ -> true

let contains substring s =
  let n = String.length substring in
  let h = String.length s in
  let rec find i =
    if i + n > h then false else if String.sub s i n = substring then true else find (i + 1)
  in
  find 0

let make_minimal_section () =
  let json = {|{"symbol":"work","title":"Experience","id":"experience","items":[]}|} in
  let path = Filename.temp_file "test_output" ".json" in
  Fun.protect
    ~finally:(fun () -> try Sys.remove path with _ -> ())
    (fun () ->
      let oc = open_out path in
      output_string oc json;
      close_out oc;
      Core.Or_error.ok_exn (Section.from_file path))

(* Most of these should be tested in test_section.ml *)
let%test "to_parser latex returns Section.to_latex" =
  let s = make_minimal_section () in
  let parser = Output.to_parser (Output.of_string "latex") in
  match parser s with Ok out -> contains {|\section|} out | Error _ -> false

let%test "to_parser web returns Section.to_web" =
  let s = make_minimal_section () in
  let parser = Output.to_parser (Output.of_string "web") in
  match parser s with Ok out -> String.contains out '{' | Error _ -> false

(* TODO: Add tests for errors *)
