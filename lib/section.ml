(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Core
open Or_error.Let_syntax

type t = { symbol : string; title : string; id : string; items : Entry.t list }

let from_file name =
  Or_error.try_with (fun () ->
      let json = Yojson.Basic.from_file name in
      let open Yojson.Basic.Util in
      let symbol = json |> member "symbol" |> to_string in
      let title = json |> member "title" |> to_string in
      let id = json |> member "id" |> to_string in
      let items_raw = json |> member "items" |> to_list in
      (symbol, title, id, items_raw))
  |> Or_error.bind ~f:(fun (symbol, title, id, items_raw) ->
         let%bind items = Or_error.all (Base.List.map items_raw ~f:Entry.from_json) in
         return { symbol; title; id; items })

let parse_field s = s |> Tokens.of_string |> Descriptions.parse

let to_latex { symbol; title; id; items } =
  let%bind parsed_title = parse_field title >>| Descriptions.to_latex in
  let%bind parsed_id = parse_field id >>| Descriptions.to_latex in
  let%bind parsed_items = Or_error.all (Base.List.map items ~f:Entry.to_latex) in
  let s = String.concat ~sep:"\n" parsed_items ^ (if List.is_empty parsed_items then "" else "\n") in
  return
    ("\\section{\\" ^ symbol ^ "}{" ^ parsed_title ^ "}\n\\label{sec:" ^ parsed_id
   ^ "}\n\\begin{cvtoolsentrylist}\n" ^ s ^ "\\end{cvtoolsentrylist}")

let to_web { title; id; items; _ } =
  let%bind parsed_title = parse_field title >>| Descriptions.to_web in
  let%bind parsed_id = parse_field id >>| Descriptions.to_web in
  let%bind parsed_items =
    Or_error.all
      (Base.List.map items ~f:(fun entry -> entry |> Entry.to_web >>| Yojson.Basic.from_string))
  in
  return
    (`Assoc
       [ ("title", `String parsed_title); ("id", `String parsed_id); ("items", `List parsed_items) ]
    |> Yojson.Basic.pretty_to_string)
