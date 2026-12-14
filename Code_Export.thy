(*<*)
theory Code_Export
  imports Optimizations
begin

definition check_string :: "calculus \<Rightarrow> String.literal category list \<Rightarrow> String.literal category \<Rightarrow> bool"
  where "check_string = decide"
definition parse_string ::
  "calculus \<Rightarrow> ('w \<Rightarrow> String.literal category list) \<Rightarrow> String.literal category \<Rightarrow> 'w list \<Rightarrow> bool"
  where "parse_string = parse"
definition full_string :: "calculus \<Rightarrow> String.literal category list \<Rightarrow> String.literal category \<Rightarrow> bool"
  where "full_string = depth_bounded_search"

thm_oracles subformula_property harmonic_vocabulary small_model_property
  two_frames_necessary optimized_decision

export_code decide parse check_string parse_string full_string checking SML
export_code open check_string parse_string full_string in SML module_name CCG file_prefix CCG
(*>*)

section \<open>Guide to the formal development\<close>

typst \<open>
The central lemmas below are referenced directly by Isabelle document
antiquotations. They provide entry points for checking the proofs against
the mathematical argument.

#let checked = (
  ([Lifting a chain of raisings], [@{thm lift_raises}]),
  ([Erasure of unary chains], [@{thm erase_raising_blocks}]),
  ([Bounded search], [@{thm enumeration.correct}]),
  ([Contraction of applications], [@{thm admissible_application}]),
  ([Harmonic spine invariant], [@{thm harmonic_spine_bound}]),
  ([Theorem 1], [@{thm subformula_property}]),
  ([Theorem 2], [@{thm harmonic_vocabulary}]),
  ([Raising as a right-spine run], [@{thm raising_iff_scan}]),
  ([Compression of intervals], [@{thm compression_preserves_scan}]),
  ([Local sharpness], [@{thm two_frames_necessary}]),
  ([Preservation of raising], [@{thm marking.compression_preserves_raising}]),
  ([Depth from rank], [@{thm marking.compression_depth}]),
  ([Counting marks], [@{thm marking_bound}]),
  ([Theorem 3], [@{thm small_model_property}]),
  ([Finite-valued lexicons], [@{thm parse_iff}]),
  ([Executable refinements], [@{thm optimized_decision}]),
)
#let names = data.filter(x => x.kind == "thm" and x.theory.ends-with(".Code_Export"))
#assert.eq(names.len(), checked.len())
#table(columns: (1fr, auto),
  table.header([*Claim*], [*Isabelle theorem*]),
  ..checked.zip(names).map(((row, fact)) => (row.first(), raw(fact.ref))).flatten(),
)

*Reproduction.* Build the session with `nix develop -c scripts/export.sh --paper` from the directory
containing `ROOT`. The method `code_simp` verifies 22
examples by rewriting. The session also checks Standard ML compilation.
The generated structure `CCG` supplies `check_string`
for category sequences and `parse_string` for lexical ambiguity.
The extra entry point `full_string` runs the depth search directly.

*Relation to the Lean development.* This formalization follows the three rule systems of the Lean project
below. It uses a common bounded judgement and a simultaneous induction
for the harmonic case. In the crossed case, the Lean development compiles
skeletons into constraints, bounds the raising blocks and checks finite
certificates. Here the marks refer directly to ground categories in a
derivation and the bound concerns the depth of whole categories. The two
bounds measure different quantities.

*Source.* #link("https://github.com/tani/lean-ccg/tree/afc691a8704eddae4fd4914a0b687d4dfd9059ab")[_Decidability of Categorial Grammar_],
Lean 4 development, revision `afc691a`. The three accompanying
proof notes describe the calculi and original arguments.
\<close>

(*<*)
end
(*>*)
