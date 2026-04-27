(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t

val current : t -> char option
val current_and_proceed : t -> char option * t
val proceed : t -> t
val of_string : string -> t
