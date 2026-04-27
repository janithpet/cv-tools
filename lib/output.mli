(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t

val of_string : string -> t
val command_type : t Command.Arg_type.t
val to_parser : t -> Section.t -> string Core.Or_error.t
val extension : t -> string
