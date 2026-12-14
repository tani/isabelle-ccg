#import "isabelle.typ": article
#show: article.with(title: "Decidability of categorial grammars with unrestricted type raising")
#set text(size: 11pt)
#set par(leading: .55em)
#set table(
  stroke: (x: none, y: .45pt + rgb("#b3c8c5")),
  inset: (x: 6pt, y: 5pt),
  fill: (_, y) => if y == 0 {rgb("#edf5f3")},
)
#context if target() == "html" {
  html.elem("nav", [
    #html.elem("a", attrs: (href: "./"), [CCG Explorer])
    · #html.elem("a", attrs: (href: "theories/Unsorted/Categorial/index.html"), [Theories])
    · #html.elem("a", attrs: (href: "categorial.pdf"), [PDF])
  ])
}
#include "body.typ"

#context for (file, title) in (
  ("Isabelle-Typst-LICENSE.txt", "Isabelle/Typst · 0BSD"),
  ("THIRD_PARTY_NOTICES.txt", "Third-party notices for Isabelle/Typst"),
) {
  if target() == "html" {
    html.elem("details", {
      html.elem("summary", text(title))
      html.elem("pre", text(read(file)))
    })
  } else {
    pdf.attach(file, description: title, mime-type: "text/plain")
  }
}
