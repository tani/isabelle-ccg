(* Run in this directory with poly --script test.ML. *)
use "CCG.ML";

local
  open CCG
  fun f x y = Slash (Forward, x, y)
  fun b x y = Slash (Backward, x, y)
  val x = Atom "X"
  val y = Atom "Y"
  val z = Atom "Z"
  val np = Atom "NP"
  val s = Atom "S"
  val raised = f x (b x np)
  val twice = f y (b y raised)
  fun lex "Alice" = [s, np]
    | lex "sleeps" = [b s np]
    | lex _ = []
  fun test label result =
    if result then print ("ok  " ^ label ^ "\n") else raise Fail label
in
  val _ = test "lexical ambiguity" (parse_string T lex s ["Alice", "sleeps"])
  val _ = test "unknown word" (not (parse_string T lex s ["unknown"]))
  val _ = test "iterated raising" (check_string T [f s twice, np] s)
  val _ = test "harmonic composition" (check_string TB [f x y, f y z] (f x z))
  val _ = test "no crossed composition in TB" (not (check_string TB [f x y, b y z] (b x z)))
  val _ = test "forward crossed" (check_string TBX [f x y, b y z] (b x z))
  val _ = test "backward crossed" (check_string TBX [f y z, b x y] (f x z))
  val _ = test "wrong slash" (not (check_string TBX [f x y, b y z] (f x z)))
  val _ = test "three leaves" (check_string TBX [f y z, b x y, z] x)
  val _ = test "full search" (full_string TBX [f x y, y] x)
  val _ = test "empty input" (not (full_string TBX [] x))
end;
