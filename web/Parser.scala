import scala.scalajs.js
import scala.scalajs.js.annotation.JSExportTopLevel

/** Only syntax and presentation live here. CCG.scala is exported from Tree_Parser.thy. */
object Parser {
  import CCG.{Atom, Slash, Forward, Backward, Lex, Raise, Combine, conclusion}
  type Cat = CCG.category[String]
  type Tree = CCG.proof_tree[String]

  private class Reader(text: String) {
    private val src = text.trim.replace('∖', '\\')
    private var pos = 0
    private def spaces(): Unit =
      while (pos < src.length && src(pos).isWhitespace) pos += 1
    private def take(c: Char): Boolean = {
      spaces()
      if (pos < src.length && src(pos) == c) { pos += 1; true } else false
    }
    private def fail(msg: String): Nothing =
      throw new IllegalArgumentException(s"$msg at column ${pos+1} in “$src”.")
    private def term(): Cat = {
      if (take('(')) {
        val c = expression()
        if (!take(')')) fail("Expected )")
        c
      } else {
        val start = pos
        while (pos < src.length && !src(pos).isWhitespace &&
               !"()/\\|:".contains(src(pos))) pos += 1
        if (start == pos) fail("Expected an atom")
        Atom(src.substring(start, pos))
      }
    }
    private def expression(): Cat = {
      val x = term()
      if (take('/')) Slash(Forward(), x, term())
      else if (take('\\')) Slash(Backward(), x, term())
      else x
    }
    def read(): Cat = {
      val c = expression()
      spaces()
      if (pos != src.length) fail("Unexpected symbol. Parenthesize nested slashes")
      c
    }
  }

  private def notation(c: Cat): String = {
    def child(x: Cat): String = x match {
      case Atom(name) => name
      case _ => "(" + notation(x) + ")"
    }
    c match {
      case Atom(name) => name
      case Slash(d, x, y) => child(x) + (if (d == Forward()) "/" else "\\") + child(y)
    }
  }

  // Classify an already checked binary inference using the exact ordered premises.
  private def label(left: Cat, right: Cat, result: Cat): String = {
    def matchRule(d: CCG.direction, a: Cat, b: Cat, sign: String): Option[String] =
      a match {
        case Slash(f, x, y) if f == d =>
          if (y == b && result == x) Some(sign)
          else b match {
            case Slash(e, u, z) if y == u && result == Slash(e, x, z) =>
              Some(sign + (if (e == d) "B" else "B×"))
            case _ => None
          }
        case _ => None
      }
    matchRule(Forward(), left, right, ">")
      .orElse(matchRule(Backward(), right, left, "<")).get
  }

  private def render(t: Tree, words: Iterator[String]): js.Object = {
    val cat = notation(conclusion(t))
    t match {
      case Lex(_) => js.Dynamic.literal(cat = cat, word = words.next(), rule = "Lex", children = js.Array[js.Object]())
      case Raise(d, _, child) =>
        js.Dynamic.literal(cat = cat, rule = (if (d == Forward()) ">T" else "<T"),
          children = js.Array(render(child, words)))
      case Combine(c, l, r) =>
        js.Dynamic.literal(cat = cat, rule = label(conclusion(l), conclusion(r), c),
          children = js.Array(render(l, words), render(r, words)))
    }
  }

  @JSExportTopLevel("parseCCG")
  def parseCCG(mode: String, goal: String, lexicon: String): js.Object = {
    try {
      val m = mode match {
        case "T" => CCG.T()
        case "TB" => CCG.TB()
        case "TBX" => CCG.TBX()
        case _ => throw new IllegalArgumentException("Unknown calculus.")
      }
      val s = new Reader(goal).read()
      val rows = lexicon.linesIterator.map(_.trim).filter(_.nonEmpty).toList
      require(rows.nonEmpty, "Enter one word and its categories per line.")
      val entries = rows.map { row =>
        val i = row.indexOf(':')
        require(i > 0, "Expected word : category in “" + row + "”.")
        val alternatives = row.substring(i+1).split("\\|", -1).toList
        (row.substring(0, i).trim, alternatives.map(a => new Reader(a).read()))
      }
      val cats = entries.map(_._2)
      CCG.parse_entries(m, s, cats) match {
        case None => js.Dynamic.literal(status = "rejected")
        case Some(tree) =>
          require(CCG.check_entries(m, s, cats, tree), "Certificate check failed.")
          js.Dynamic.literal(status = "accepted", tree = render(tree, entries.iterator.map(_._1)))
      }
    } catch {
      case e: IllegalArgumentException => js.Dynamic.literal(status = "invalid", message = e.getMessage)
    }
  }
}
