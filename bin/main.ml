(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools
open Core

let save_to_file filename s = Out_channel.write_all filename ~data:s

let handle_input_location output_type output_location input_location =
  match Sys_unix.is_directory input_location with
  | `Yes ->
      Sys_unix.readdir input_location
      |> Array.iter ~f:(fun source ->
             let source_without_extension, extension = Filename.split_extension source in
             match extension with
             | None -> ()
             | Some extension -> (
                 if not (String.equal extension "json") then ()
                 else
                   let output_location =
                     match Sys_unix.is_directory output_location with
                     | `No | `Unknown -> failwith "output_location must be a directory"
                     | `Yes ->
                         output_location ^ "/" ^ source_without_extension
                         ^ Output.extension output_type
                   in
                   let source = input_location ^ "/" ^ source in
                   let parser = Output.to_parser output_type in
                   let result = Section.from_file source |> Or_error.bind ~f:parser in
                   match result with
                   | Ok content -> save_to_file output_location content
                   | Error e ->
                       Printf.eprintf "Error processing %s: %s\n" source (Error.to_string_hum e);
                       exit 1))
  | `No | `Unknown -> failwith "input_location must be a directory."

let command =
  Command.basic ~summary:"Convert an annotated json with CV entries to either LaTeX or web."
    (let%map_open.Command output_location =
       flag "-o" (required string) ~doc:"PATH the output directory"
     and output_type =
       flag "-t" (required Output.command_type) ~doc:"TYPE output format (latex or web)"
     and input_location = anon ("input_location" %: Filename_unix.arg_type) in
     fun () -> handle_input_location output_type output_location input_location)

let () = Command_unix.run command
