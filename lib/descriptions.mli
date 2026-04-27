(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t

val parse : Tokens.t -> t list Core.Or_error.t
val to_latex : t list -> string
val to_web : t list -> string
