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

text \<open>
\startpage
\<close>

section \<open>Guide to the formal development\<close>

text \<open>
The central lemmas below are referenced directly by Isabelle document
antiquotations. They provide entry points for checking the proofs against
the mathematical argument.
\begin{center}
\small
\begin{tabular}{ll}
\toprule
Claim & Isabelle theorem\\
\midrule
Ground raising test & @{thm [source] raises_code}\\
Erasure of unary chains & @{thm [source] erase_raising_blocks}\\
Bounded search & @{thm [source] enumeration.correct}\\
Contraction of applications & @{thm [source] admissible_application}\\
Harmonic spine invariant & @{thm [source] harmonic_spine_bound}\\
Theorem 1 & @{thm [source] subformula_property}\\
Theorem 2 & @{thm [source] harmonic_vocabulary}\\
Raising as a right-spine run & @{thm [source] raising_iff_scan}\\
Compression of intervals & @{thm [source] compression_preserves_scan}\\
Local sharpness & @{thm [source] two_frames_necessary}\\
Preservation of raising & @{thm [source] marking.compression_preserves_raising}\\
Depth from rank & @{thm [source] marking.compression_depth}\\
Counting marks & @{thm [source] marking_bound}\\
Theorem 3 & @{thm [source] small_model_property}\\
Finite-valued lexicons & @{thm [source] parse_iff}\\
Executable refinements & @{thm [source] optimized_decision}\\
\bottomrule
\end{tabular}
\end{center}

\topic{Reproduction}
Build the session with \texttt{isabelle build -D .} from the directory
containing \texttt{ROOT}. The method \texttt{code\_simp} verifies 22
examples by rewriting. The session also checks Standard ML compilation.
The generated structure \texttt{CCG} supplies \texttt{check\_string}
for category sequences and \texttt{parse\_string} for lexical ambiguity.
The extra entry point \texttt{full\_string} runs the depth search directly.

\topic{Relation to the Lean development}
This formalization follows the three rule systems of the Lean project
below. It uses a common bounded judgement and a simultaneous induction
for the harmonic case. In the crossed case, the Lean development compiles
skeletons into constraints, bounds the raising blocks and checks finite
certificates. Here the marks refer directly to ground categories in a
derivation and the bound concerns the depth of whole categories. The two
bounds measure different quantities.

\topic{Source}
\href{https://github.com/tani/lean-ccg/tree/afc691a8704eddae4fd4914a0b687d4dfd9059ab}{\textit{Decidability of Categorial Grammar}},
Lean 4 development, revision \texttt{afc691a}. The three accompanying
proof notes describe the calculi and original arguments.
\<close>

(*<*)
end
(*>*)
