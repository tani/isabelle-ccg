(*<*)
theory Right_Spines
  imports Derivations
begin
(*>*)

section \<open>Crossing and right spines\<close>

typst \<open>
The sequence $Y slash Z, X backslash Y, Z$ derives $X$ by backward crossed
composition followed by forward application. The analogous harmonic
contraction would have to apply $Y slash Z$ to $Z$. Those two constituents
are separated by $X backslash Y$. The contraction therefore fails to preserve
adjacency. This observation invalidates the proof by contraction. It
does not settle whether a smaller vocabulary could suffice.
\<close>

subsection \<open>A scanner for raising\<close>

typst \<open>
A frame $f=(d,U)$ acts on $C$ by $f[C]=U slash_d C$. Let
$overline(f)=(overline(d),U)$ and extend the action to words by
$(u v)[C]=u[v[C]]$. The empty word acts as the identity.
A raising prefixes exactly $f overline(f)$ to the right spine.

Use a state $bot$ for a fresh pair and a state $chevron.l f chevron.r$ when
the next frame must be $f$. The transitions are
$
  bot arrow.r^f chevron.l overline(f) chevron.r, quad chevron.l f chevron.r arrow.r^f bot .
$
All other transitions are undefined. Write $op("Scan")(s,w,t)$ for a successful
run. There are two kinds of state, but the pending frame carries data.
Induction on a word gives the concatenation law
$
  op("Scan")(s,u v,t) <==> exists r. op("Scan")(s,u,r) and op("Scan")(r,v,t).
$
Consequently $A scripts(≼)_"T" C$ iff $C=w[A]$ for some word $w$ taking $bot$
to $bot$. The reverse implication removes the first matched pair and
uses induction on the length of the remaining word.
\<close>

(*<*)
type_synonym 'a frame = "direction \<times> 'a category"
definition flip :: "'a frame \<Rightarrow> 'a frame" where "flip f = (opposite (fst f), snd f)"
abbreviation dual_frame ("_\<^sup>\<star>" [1000] 999) where "f\<^sup>\<star> \<equiv> flip f"

lemma flip_twice [simp]: "flip (flip f) = f" by (simp add: flip_def)

fun prepend :: "'a frame list \<Rightarrow> 'a category \<Rightarrow> 'a category" where
  "prepend [] a = a"
| "prepend (f#fs) a = Slash (fst f) (snd f) (prepend fs a)"
lemma prepend_append [simp]: "prepend (u@v) a = prepend u (prepend v a)"
  by (induction u) auto

fun scan :: "'a frame option \<Rightarrow> 'a frame list \<Rightarrow> 'a frame option \<Rightarrow> bool" where
  "scan s [] t = (s = t)"
| "scan None (f#fs) t = scan (Some (f\<^sup>\<star>)) fs t"
| "scan (Some g) (f#fs) t = (g = f \<and> scan None fs t)"

lemma scan_append: "scan s (u@v) t \<longleftrightarrow> (\<exists>r. scan s u r \<and> scan r v t)"
proof (induction u arbitrary: s)
  case (Cons a u)
  then show ?case by (cases s) auto
qed auto

definition on_frame where "on_frame h f = (fst f, h (snd f))"
lemma scan_map:
  "scan s w t \<Longrightarrow> scan (map_option (on_frame h) s) (map (on_frame h) w) (map_option (on_frame h) t)"
proof (induction w arbitrary: s)
  case (Cons a w)
  show ?case using Cons.prems Cons.IH[of "Some (flip a)"] Cons.IH[of None]
    by (cases s) (auto simp: on_frame_def flip_def)
qed auto

lemma raising_iff_scan: "a \<preceq>\<^bsub>T\<^esub> c \<longleftrightarrow> (\<exists>w. c = prepend w a \<and> scan None w None)"
proof
  assume "a \<preceq>\<^bsub>T\<^esub> c"
  then show "\<exists>w. c = prepend w a \<and> scan None w None"
  proof (induction rule: raises.induct)
    case refl
    show ?case by (rule exI[of _ "[]"]) simp
  next
    case (more y d x)
    then obtain w where "y = prepend w a" "scan None w None" by auto
    then show ?case by (intro exI[of _ "(d,x)#(opposite d,x)#w"]) (simp add: flip_def)
  qed
next
  assume "\<exists>w. c = prepend w a \<and> scan None w None"
  then obtain w where "scan None w None" "c = prepend w a" by blast
  then show "a \<preceq>\<^bsub>T\<^esub> c"
  proof (induction w arbitrary: c rule: length_induct)
    case (1 w)
    then show ?case
    proof (cases w)
      case Nil
      then show ?thesis using 1 by (simp add: raises.refl)
    next
      case (Cons f fs)
      then obtain v where v: "w = f # f\<^sup>\<star> # v" "scan None v None"
        using "1.prems" by (cases fs) auto
      have "a \<preceq>\<^bsub>T\<^esub> (prepend v a)" using "1.IH"[rule_format, of v "prepend v a"] v by simp
      then show ?thesis using "1.prems" v by (simp add: flip_def raises.more)
    qed
  qed
qed
(*>*)

subsection \<open>Two frames suffice\<close>

typst \<open>
Leave words of length at most two unchanged. For a longer word set
$
  kappa(a b c w) = cases(kappa(c w) & b = overline(a) , kappa(a w) & b != overline(a) .)
$

*Lemma (Interval compression).* The word $kappa(w)$ uses only frames of $w$, has length at most two,
and preserves every successful run from $s$ to $t$.

_Proof._ Each recursive call deletes two frames. When $b=overline(a)$, a fresh run
consumes $a b$ as a pair. A pending run must first consume $a$, then
match $b$ with $c$, forcing $c=overline(b)=a$. Retaining $c$ thus has the
same effect as reading $a b c$. When $b != overline(a)$, a successful run
must enter pending and then consume $b c$ as a pair. Retain $a$ alone.
Induction finishes the argument.
 $square.stroked$
\<close>

(*<*)
fun compress :: "'a frame list \<Rightarrow> 'a frame list" where
  "compress (a # b # c # w) =
    (if a\<^sup>\<star> = b then compress (c # w) else compress (a # w))"
| "compress w = w"

lemma compression_bound: "length (compress w) \<le> 2"
  by (induction w rule: compress.induct) auto

lemma compression_subset: "set (compress w) \<subseteq> set w"
  by (induction w rule: compress.induct) auto

lemma compression_preserves_scan:
  assumes "scan s w t"
  shows "scan s (compress w) t"
  using assms
proof (induction w rule: compress.induct)
  case (1 a b c w)
  then show ?case by (cases s) (auto split: if_splits)
qed auto

lemma two_frames_necessary:
  assumes preserve: "\<And>s t. scan s [a,a] t \<Longrightarrow> scan s v t"
  shows "2 \<le> length v"
proof -
  have "scan (Some a) [a,a] (Some (a\<^sup>\<star>))" by simp
  then have trace: "scan (Some a) v (Some (a\<^sup>\<star>))" by (rule preserve)
  show ?thesis
  proof (cases v)
    case Nil
    then show ?thesis using trace by (cases a) (auto simp: flip_def dest: sym)
  next
    case (Cons f w)
    then show ?thesis using trace by (cases w) auto
  qed
qed
(*>*)

typst \<open>
*Sharpness.* The word $a a$ takes $chevron.l a chevron.r$ to $chevron.l overline(a) chevron.r$.
The empty word cannot change state. One frame would end fresh.
This proves a lower bound of two for this local preservation requirement.
\<close>

(*<*)
end
(*>*)
