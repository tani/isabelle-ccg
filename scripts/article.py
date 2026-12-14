"""Typeset the paper's visible Isabelle document blocks as HTML with native MathML."""
from collections import Counter
from pathlib import Path
import re
import subprocess

root = Path("document/root.tex").read_text()
macros = "\n".join(x for x in root.splitlines() if x.startswith(r"\newcommand"))
theories = Path("ROOT").read_text().split("  theories\n")[1].split("  document_files")[0].split()
parts = []
for theory in theories:
    source = Path(theory + ".thy").read_text()
    visible = re.sub(r"\(\*<\*\).*?\(\*>\*\)", "", source, flags=re.S)
    for kind, body in re.findall(r"(?m)^(text|section|subsection) \\<open>(.*?)\\<close>", visible, re.S):
        parts.append(body if kind == "text" else "\\" + kind + "{" + body + "}")
paper = "\n\n".join(parts)
title = re.search(r"\\bfseries (Decidability.*?)\\par",paper,re.S)[1].replace("\\\\\n"," ")
paper = paper[paper.index(r"\textbf{Abstract.}"):]
paper = paper.replace(r"\renewcommand{\arraystretch}{2.2}", "").replace(r"\\[-4pt]",r"\\")
paper = paper.replace(r"\eqref{eq:rigidity}", "(1)").replace(r"\label{eq:rigidity}",r"\qquad (1)")
paper = paper.replace(r"\begin{proof}", "\n\\emph{Proof.} ").replace(r"\end{proof}",r" $\square$"+"\n")
paper = re.sub(r"\\topic\{([^}]+)\}",r"\\textbf{\1.} ",paper)
paper = paper.replace(r"\startpage","").replace(r"\appendix", "")
numbers = Counter()

def statement(m):
    kind, name = m.groups()
    numbers[kind] += 1
    return "\n\\textbf{%s %d (%s).} " % (kind.title(), numbers[kind], name)

paper = re.sub(r"\\begin{(lemma|theorem|corollary)}\[(.*?)\]",statement,paper)
paper = re.sub(r"\\end{(lemma|theorem|corollary)}","\n",paper)
paper = re.sub(r"@\{thm \[source\] ([^}]+)\}",
               lambda m: r"\texttt{" + m[1].replace("_",r"\_") + "}",paper)

# Use the four checked statements themselves in the correspondence table.
decisions = Path("Decidability.thy").read_text()
def theorem(m):
    prop = re.search(r'theorem '+re.escape(m[1])+r': "([^"]+)"', decisions)[1]
    for k,v in [(r"\<longleftrightarrow>","⟷"),(r"\<Gamma>","Γ"),(r"\<turnstile>","⊢"),
                (r"\<^bsub>m\<^esub>","ₘ")]:
        prop = prop.replace(k,v)
    return r"\texttt{"+prop+"}"
paper = re.sub(r"@\{thm (\w+)\}",theorem,paper)
assert "@{" not in paper and numbers["theorem"] == 3
html = subprocess.run(["pandoc","-f","latex","-t","html5","--mathml","--number-sections",
                       "--standalone","--toc","--toc-depth=1","--metadata","title="+title,
                       "--metadata","lang=en","--css=article.css","--fail-if-warnings"],
                      input=macros+"\n"+paper,text=True,stdout=subprocess.PIPE,check=True).stdout
nav = '<nav><a href="./">CCG Explorer</a> · <a href="theories/Unsorted/Categorial/index.html">Theories</a> · <a href="categorial.pdf">PDF</a></nav>'
html = html.replace(">9</span> Executable", ">A</span> Executable")
html = html.replace(">10</span> Guide", ">B</span> Guide")
for i in range(1,4):
    html = html.replace(f">9.{i}</span>", f">A.{i}</span>")
Path("build/site/article.html").write_text(html.replace("<body>","<body>"+nav))
