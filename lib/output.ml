(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t = Latex | Web

let of_string (s : string) =
  let open Base.String in
  if s = "latex" then Latex
  else if s = "web" then Web
  else failwith "The output_type you specified is incorrect. Must be 'latex' or 'web' exactly."

let command_type = Command.Arg_type.create (fun s -> of_string s)
let to_parser = function Latex -> Section.to_latex | Web -> Section.to_web
let extension = function Latex -> ".tex" | Web -> ".json"
