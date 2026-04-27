(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Core
open Or_error.Let_syntax

type t = {
  location : string;
  start_date : string;
  end_date : string;
  title : string;
  subtitle : string;
  skills : string list;
  description : string;
}

let from_json (json : Yojson.Basic.t) =
  Or_error.try_with (fun () ->
      let open Yojson.Basic.Util in
      let title = json |> member "title" |> to_string in
      let subtitle = json |> member "subtitle" |> to_string in
      let location = json |> member "location" |> to_string in
      let start_date = json |> member "start_date" |> to_string in
      let end_date = json |> member "end_date" |> to_string in
      let skills_raw = json |> member "skills" |> to_list in
      let skills = Base.List.map skills_raw ~f:(fun json -> to_string json) in
      let description = json |> member "description" |> to_string in
      { title; subtitle; location; start_date; end_date; skills; description })

let parse_field s = s |> Tokens.of_string |> Descriptions.parse

let to_latex { location; start_date; end_date; title; subtitle; skills; description } =
  let%bind parsed_location = parse_field location >>| Descriptions.to_latex in
  let%bind parsed_start_date = parse_field start_date >>| Descriptions.to_latex in
  let%bind parsed_end_date = parse_field end_date >>| Descriptions.to_latex in
  let%bind parsed_title = parse_field title >>| Descriptions.to_latex in
  let%bind parsed_subtitle = parse_field subtitle >>| Descriptions.to_latex in
  let%bind parsed_skills =
    Or_error.all (Base.List.map skills ~f:(fun s -> parse_field s >>| Descriptions.to_latex))
  in
  let%bind parsed_description = parse_field description >>| Descriptions.to_latex in
  let parsed_skills_string = String.concat ~sep:", " parsed_skills in
  let buf = Buffer.create Config.default_buf_size in
  Buffer.add_string buf "\\cvtoolsentry\n";
  List.iter
    ~f:(fun s ->
      Buffer.add_char buf '{';
      Buffer.add_string buf s;
      Buffer.add_string buf "}\n")
    [
      parsed_location;
      parsed_start_date;
      parsed_end_date;
      parsed_title;
      parsed_subtitle;
      parsed_skills_string;
      parsed_description;
    ];
  return (Buffer.contents buf)

let to_web { location; start_date; end_date; title; subtitle; skills; description } =
  let%bind parsed_location = parse_field location >>| Descriptions.to_web in
  let%bind parsed_start_date = parse_field start_date >>| Descriptions.to_web in
  let%bind parsed_end_date = parse_field end_date >>| Descriptions.to_web in
  let%bind parsed_title = parse_field title >>| Descriptions.to_web in
  let%bind parsed_subtitle = parse_field subtitle >>| Descriptions.to_web in
  let%bind parsed_skills =
    Or_error.all (Base.List.map skills ~f:(fun s -> parse_field s >>| Descriptions.to_web))
  in
  let%bind parsed_description = parse_field description >>| Descriptions.to_web in
  return
    (`Assoc
       [
         ("location", `String parsed_location);
         ("start_date", `String parsed_start_date);
         ("end_date", `String parsed_end_date);
         ("title", `String parsed_title);
         ("subtitle", `String parsed_subtitle);
         ("skills", `List (Base.List.map parsed_skills ~f:(fun s -> `String s)));
         ("description", `String parsed_description);
       ]
    |> Yojson.Basic.pretty_to_string)
