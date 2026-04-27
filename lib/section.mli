(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t

val from_file : string -> t Core.Or_error.t
val to_latex : t -> string Core.Or_error.t
val to_web : t -> string Core.Or_error.t
