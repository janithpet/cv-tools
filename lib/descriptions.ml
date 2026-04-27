(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Core

type t =
  | Plain of string
  | List of t list list
  | Highlight of t list
  | URL of { link : string; text : t list }
  | Reference of { reference : string; text : t list }

let is_command_start = function '$' -> true | _ -> false
let is_command_end = function '%' -> true | _ -> false
let is_text c = not (is_command_start c || is_command_end c)

let parse_escaped_character tokens =
  let open Or_error.Let_syntax in
  let c, tokens = Tokens.current_and_proceed tokens in
  match c with
  | None ->
      Or_error.error_string "Escaped character: Ran out of tokens; expected a character after '\'"
  | Some c -> return (c, tokens)

let parse_plain tokens =
  let open Or_error.Let_syntax in
  let buf = Buffer.create Config.default_buf_size in
  let rec _parse_plain tokens =
    match Tokens.current tokens with
    | None -> return tokens
    | Some '\\' ->
        let tokens = Tokens.proceed tokens in
        let%bind c, tokens = parse_escaped_character tokens in
        Buffer.add_char buf c;
        _parse_plain tokens
    | Some c ->
        if is_text c then (
          Buffer.add_char buf c;
          _parse_plain (Tokens.proceed tokens))
        else return tokens
  in
  let%bind tokens = _parse_plain tokens in
  return (Plain (Buffer.contents buf), tokens)

let rec _parse_internal tokens =
  let open Or_error.Let_syntax in
  let _parse_two_part_with_link ~make_output ~closing_char tokens error_label =
    let rec _parse tokens link_option =
      let c, tokens = Tokens.current_and_proceed tokens in
      match c with
      | None -> Or_error.error_string (error_label ^ ": Ran out of tokens; start the key with -")
      | Some '-' -> (
          match link_option with
          | None -> (
              let%bind key_node, tokens = parse_plain tokens in
              let c, tokens = Tokens.current_and_proceed tokens in
              match c with
              | None -> Or_error.error_string (error_label ^ " link: Ran out of tokens")
              | Some c ->
                  if is_command_end c then _parse tokens (Some key_node)
                  else Or_error.error_string (error_label ^ " link: Should conclude with '%-'"))
          | Some link -> (
              let%bind text, tokens = _parse_internal tokens in
              let c, tokens = Tokens.current_and_proceed tokens in
              match c with
              | None -> Or_error.error_string (error_label ^ " text: Ran out of tokens")
              | Some c ->
                  if is_command_end c then
                    match link with
                    | Plain s -> return ((s, text), tokens)
                    | _ -> Or_error.error_string (error_label ^ " text: Something went wrong")
                  else Or_error.error_string (error_label ^ " text: Should end with '%'")))
      | Some _ -> Or_error.error_string (error_label ^ ": start key with '-'")
    in
    let%bind (key, text), tokens = _parse tokens None in
    let c, tokens = Tokens.current_and_proceed tokens in
    match c with
    | None -> Or_error.error_string (error_label ^ ": Ran out of tokens; should end with '%'")
    | Some c ->
        if is_command_end c then
          let c, tokens = Tokens.current_and_proceed tokens in
          match c with
          | Some ch when Char.equal ch closing_char -> return (make_output key text, tokens)
          | None -> Or_error.error_string (error_label ^ ": Ran out of tokens after '%'")
          | Some _ ->
              Or_error.error_string
                (error_label ^ ": '%' should be followed by '" ^ String.make 1 closing_char ^ "'")
        else Or_error.error_string (error_label ^ ": should end with '%'")
  in
  let parse_command tokens =
    let c, tokens = Tokens.current_and_proceed tokens in

    match c with
    | None ->
        Or_error.error_string
          "Command: Ran out of tokens; '$' should be followed by 'h', 'l', 'u', or 'r'."
    | Some 'h' ->
        let parse_highlight tokens =
          let%bind d, tokens = _parse_internal tokens in
          match Tokens.current tokens with
          | None -> Or_error.error_string "Highlight: Ran out of tokens"
          | Some c ->
              if is_command_end c then
                let c, tokens = Tokens.current_and_proceed (Tokens.proceed tokens) in
                match c with
                | None ->
                    Or_error.error_string
                      "Highlight: Ran out of tokens; '%' should be followed by 'h'"
                | Some 'h' -> return (Highlight d, tokens)
                | Some _ -> Or_error.error_string "Highlight: '%' should be followed by 'h'"
              else Or_error.error_string "Highlight: something went wrong"
        in
        parse_highlight tokens
    | Some 'l' -> (
        let parse_list tokens =
          let rec _parse_list tokens acc =
            match Tokens.current tokens with
            | None -> return (acc, tokens)
            | Some '-' ->
                let parse_list_item tokens =
                  let%bind d, tokens = _parse_internal tokens in
                  match Tokens.current tokens with
                  | None -> Or_error.error_string "ListItem: Ran out of tokens"
                  | Some c ->
                      if is_command_end c then
                        let c, tokens = Tokens.current_and_proceed (Tokens.proceed tokens) in
                        match c with
                        | None ->
                            Or_error.error_string
                              "ListItem: Ran out of tokens; '%' should be followed by '-'"
                        | Some '-' -> return (Base.List.append acc [ d ], tokens)
                        | Some _ -> Or_error.error_string "List: '%' should be followed by '-'"
                      else Or_error.error_string "ListItem: You need to end the list item with '%-'"
                in
                let%bind acc, tokens = parse_list_item (Tokens.proceed tokens) in
                _parse_list tokens acc
            | Some c ->
                if is_command_end c then return (acc, tokens)
                else Or_error.error_string "List: '$l' should be followed by '-'"
          in
          _parse_list tokens []
        in
        let%bind d, tokens = parse_list tokens in
        match Tokens.current tokens with
        | None -> Or_error.error_string "List: Ran out of tokens; there should be an ending token"
        | Some c ->
            if is_command_end c then
              let c, tokens = Tokens.current_and_proceed (Tokens.proceed tokens) in
              match c with
              | None ->
                  Or_error.error_string "List: Ran out of tokens; '%' should be followed by 'l'"
              | Some 'l' -> return (List d, tokens)
              | Some _ -> Or_error.error_string "List: '%' should be followed by 'l'"
            else Or_error.error_string "List: You need to end the list with '%l'")
    | Some 'u' ->
        _parse_two_part_with_link
          ~make_output:(fun link text -> URL { link; text })
          ~closing_char:'u' tokens "URL"
    | Some 'r' ->
        _parse_two_part_with_link
          ~make_output:(fun reference text -> Reference { reference; text })
          ~closing_char:'r' tokens "REFERENCE"
    | Some _ -> Or_error.error_string "Command: '$' should be followed by 'h', 'l', 'u', or 'r'"
  in

  let rec _parse tokens acc =
    match Tokens.current tokens with
    | None -> return (acc, tokens)
    | Some c ->
        if is_text c then
          let%bind node, tokens = parse_plain tokens in
          _parse tokens (Base.List.append acc [ node ])
        else if is_command_start c then
          let%bind node, tokens = parse_command (Tokens.proceed tokens) in
          _parse tokens (Base.List.append acc [ node ])
        else if is_command_end c then return (acc, tokens)
        else Or_error.error_string "Parse: Something went wrong"
  in
  _parse tokens []

let parse tokens =
  let open Or_error.Let_syntax in
  let%bind result, _ = _parse_internal tokens in
  return result

let to_web ds =
  let buf = Buffer.create Config.default_buf_size in
  let rec _to_web ds =
    Base.List.iter ds ~f:(fun d ->
        match d with
        | Plain s -> Buffer.add_string buf s
        | List dss ->
            Buffer.add_string buf "<ul class='cv-tools-list'>";
            Base.List.iter dss ~f:(fun ds ->
                Buffer.add_string buf "<li>";
                _to_web ds;
                Buffer.add_string buf "</li>");
            Buffer.add_string buf "</ul>"
        | Highlight ds ->
            Buffer.add_string buf "<span class='cv-tools-highlight'>";
            _to_web ds;
            Buffer.add_string buf "</span>"
        | URL { link; text } ->
            Buffer.add_string buf "<a class='cv-tools-link' href='";
            Buffer.add_string buf link;
            Buffer.add_string buf "'>";
            _to_web text;
            Buffer.add_string buf "</a>"
        | Reference { reference; text } ->
            Buffer.add_string buf "<a class='cv-tools-link' href='";
            Buffer.add_string buf reference;
            Buffer.add_string buf "'>";
            _to_web text;
            Buffer.add_string buf "</a>")
  in
  _to_web ds;
  Buffer.contents buf

let escape_latex s =
  String.concat_map s ~f:(fun c -> if Char.equal c '%' then "\\%" else String.make 1 c)

let to_latex ds =
  let buf = Buffer.create Config.default_buf_size in
  let rec _to_latex ds =
    Base.List.iter ds ~f:(fun d ->
        match d with
        | Plain s -> Buffer.add_string buf (escape_latex s)
        | List dss ->
            Buffer.add_string buf "\\begin{cvtoolslist}";
            Base.List.iter dss ~f:(fun ds ->
                Buffer.add_string buf "\\item{";
                _to_latex ds;
                Buffer.add_string buf "}");
            Buffer.add_string buf "\\end{cvtoolslist}"
        | Highlight ds ->
            Buffer.add_string buf "\\cvtoolshighlight{";
            _to_latex ds;
            Buffer.add_string buf "}"
        | URL { link; text } ->
            Buffer.add_string buf "\\cvtoolslink{";
            Buffer.add_string buf (escape_latex link);
            Buffer.add_string buf "}{";
            _to_latex text;
            Buffer.add_string buf "}"
        | Reference { reference; text } ->
            Buffer.add_string buf "\\hyperref[sec:";
            Buffer.add_string buf (escape_latex reference);
            Buffer.add_string buf "]{";
            _to_latex text;
            Buffer.add_string buf "}")
  in
  _to_latex ds;
  Buffer.contents buf
