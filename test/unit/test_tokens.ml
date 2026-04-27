(*
   Copyright (c) 2026 Janith Petangoda
   Distributed under the MIT License (See LICENSE file at the root)
*)

open Cv_tools

let%test "tokens of_string current" =
  let t = Tokens.of_string "abc" in
  Tokens.current t = Some 'a'

let%test "tokens of_string current_and_proceed returns char and advances" =
  let t = Tokens.of_string "abc" in
  let c, t' = Tokens.current_and_proceed t in
  c = Some 'a' && Tokens.current t' = Some 'b'

let%test "tokens of_string current_and_proceed does not mutate original" =
  let t = Tokens.of_string "abc" in
  let _ = Tokens.current_and_proceed t in
  Tokens.current t = Some 'a'

let%test "tokens of_string proceed" =
  let t = Tokens.of_string "abc" in
  let t' = Tokens.proceed t in
  Tokens.current t' = Some 'b'

let%test "tokens proceed does not mutate original" =
  let t = Tokens.of_string "abc" in
  let _ = Tokens.proceed t in
  Tokens.current t = Some 'a'

let%test "tokens string exhaustion" =
  let t = Tokens.of_string "a" in
  let t' = Tokens.proceed t in
  let c, _ = Tokens.current_and_proceed t' in
  Tokens.current t' = None && c = None
