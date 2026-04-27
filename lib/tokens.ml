(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

type t = { data : char Base.Array.t; pos : int }

let current { data; pos } = if pos < Base.Array.length data then Some data.(pos) else None

let current_and_proceed { data; pos } =
  if pos < Base.Array.length data then (Some data.(pos), { data; pos = pos + 1 })
  else (None, { data; pos })

let proceed t =
  let _, t' = current_and_proceed t in
  t'

let of_string s =
  let data = Base.Array.init (String.length s) ~f:(String.get s) in
  { data; pos = 0 }
