(*<*)
theory Examples
  imports Optimizations
begin

unbundle category_syntax

datatype atom = S | NP | A | B | C
datatype token = Alice | Sleeps | NeedsOne | NeedsTwo | Bad | Amb | Unknown

abbreviation x where "x \<equiv> Atom A"
abbreviation y where "y \<equiv> Atom B"
abbreviation z where "z \<equiv> Atom C"
abbreviation np where "np \<equiv> Atom NP"
abbreviation goal where "goal \<equiv> Atom S"
abbreviation once where "once \<equiv> raise_to Forward x np"
abbreviation twice where "twice \<equiv> raise_to Forward y once"

fun lexicon where
  "lexicon Alice = [np]"
| "lexicon Sleeps = [goal \<setminus> np]"
| "lexicon NeedsOne = [goal / once]"
| "lexicon NeedsTwo = [goal / twice]"
| "lexicon Bad = [np / goal]"
| "lexicon Amb = [goal, np]"
| "lexicon Unknown = []"

lemma application: "parse T lexicon goal [Alice, Sleeps]" by code_simp
lemma single_raising: "parse T lexicon goal [NeedsOne, Alice]" by code_simp
lemma iterated: "parse T lexicon goal [NeedsTwo, Alice]" by code_simp
lemma bad: "\<not> parse T lexicon goal [Bad, Alice]" by code_simp
lemma empty: "\<not> parse T lexicon goal []" by code_simp
lemma ambiguous: "parse TBX lexicon goal [Amb, Sleeps]" by code_simp
lemma unknown: "\<not> parse TBX lexicon goal [Unknown]" by code_simp

lemma harmonic_f: "decide TB [x / y, y / z] (x / z)" by code_simp
lemma harmonic_b: "decide TB [y \<setminus> z, x \<setminus> y] (x \<setminus> z)" by code_simp
lemma raised_harmonic: "decide TB [y, (x \<setminus> y) / z] (x / z)" by code_simp
lemma no_composition_in_T: "\<not> decide T [x / y, y / z] (x / z)" by code_simp
lemma empty_b: "\<not> decide TB [] x" by code_simp

lemma crossed_f: "decide TBX [x / y, y \<setminus> z] (x \<setminus> z)" by code_simp
lemma crossed_b: "decide TBX [y / z, x \<setminus> y] (x / z)" by code_simp
lemma no_cross: "\<not> decide TB [x / y, y \<setminus> z] (x \<setminus> z)" by code_simp
lemma wrong_slash: "\<not> decide TBX [x / y, y \<setminus> z] (x / z)" by code_simp
lemma nonadjacent: "decide TBX [y / z, x \<setminus> y, z] x"
proof -
  have step: "[y / z] @ [x \<setminus> y] \<turnstile>\<^bsub>TBX\<^esub> x / z"
    by (rule backward_crossed_composition; rule derives.ax)
  from forward_application[OF step derives.ax] show ?thesis by (simp add: decide_iff)
qed

lemma identity: "decide T [np] np" by code_simp
lemma empty_x: "\<not> decide TBX [] x" by code_simp
lemma singleton: "decide TBX [x] x" by code_simp
lemma nested: "decide TBX [np] (raise_to Backward z twice)" by code_simp
lemma unbalanced: "\<not> decide TBX [x,x,x] x" by code_simp

lemma full_path: "depth_bounded_search TBX [x / y, y] x" by code_simp
(*>*)

subsection \<open>A separating example\<close>

typst \<open>
With distinct atoms $X,Y,Z$, the input $X slash Y, Y backslash Z$ has the same
signed counts as either $X slash Z$ or $X backslash Z$. The checked examples give

#table(columns: (1fr, 1fr, 1fr),
  table.header([*Mode*], [*Target*], [*Decision*]),
  [TB], $X backslash Z$, [Reject],
  [TBX], $X backslash Z$, [Accept],
  [TBX], $X slash Z$, [Reject],
)

These three outcomes are proved by evaluating the code equations in HOL.
The examples also cover iterated raising, ambiguity and empty input.
\<close>

(*<*)
unbundle no category_syntax

end
(*>*)
