# 無制限の型上げを持つ範疇文法の決定可能性

[論文を読む（HTML）](https://tani.github.io/isabelle-ccg/article.html) ·
[PDF](https://tani.github.io/isabelle-ccg/categorial.pdf) ·
[Isabelle 理論ブラウザ](https://tani.github.io/isabelle-ccg/theories/Unsorted/Categorial/index.html) ·
[導出木デモ](https://tani.github.io/isabelle-ccg/)

[tani/lean-ccg の afc691a](https://github.com/tani/lean-ccg/tree/afc691a8704eddae4fd4914a0b687d4dfd9059ab)
をもとに、3体系の決定可能性を Isabelle/HOL で証明した。
英語論文 *Decidability of categorial grammars with unrestricted type raising* は
[Isabelle/Typst](https://github.com/tani/isabelle-typst) で組版する。
論文の本文と Isar 証明は同じ `.thy` ファイルにあり、定理の枠内には Isabelle が検査した命題が入る。

## 論文のビルド

Nix の `nix-command` と `flakes` を有効にし、リポジトリのルートで実行する。

```sh
nix develop -c scripts/export.sh --paper
```

| 出力 | 内容 |
|---|---|
| `output/categorial.pdf` | 印刷用の論文 |
| `output/categorial/index.html` | 同じ原稿から作った HTML。数式は SVG として埋め込む |
| `output/categorial/` | 再組版用の Typst ソース、Isabelle の出力データ、ライセンスと第三者の通知 |

`flake.lock` で Isabelle/HOL、Typst、Isabelle/Typst のリビジョンを固定している。
コンポーネントの登録先はプロジェクト内の `build/home`。普段の Isabelle の設定は変更しない。
Nix を使わない場合は Isabelle2025-2 または Isabelle2026 と Typst 0.14.2 を PATH に置き、
`ISABELLE_TYPST_SRC` に [固定版のソース](https://github.com/tani/isabelle-typst/tree/ad39f8aa4017a6652cd3fb6bcfabacd89c62468d)
の絶対パスを指定して `scripts/export.sh --paper` を実行する。

### 原稿の編集

節の見出しには Isabelle の `section`、本文には `typst` を使う。
たとえば [Decidability.thy](Decidability.thy) では、次のように証明済みの定理を参照できる。

```isabelle
typst \<open>
For the harmonic case, see @{ref harmonic_vocabulary}.

@{theorem Cgtb}
\<close>
```

`@{theorem ...}` は番号付きの命題、`@{ref ...}` はその番号へのリンク、
`@{thm ...}` は文中に置く命題を生成する。手書きの解説と数式には Typst 記法を使う。
`(*<*)` と `(*>*)` の間の証明も検査されるが、論文には表示されない。
組版の設定は [root.typ](document/root.typ)、HTML のスタイルは [style.css](document/style.css) にある。
生成先の `output/` は再ビルド時に上書きされる。

## 3つの主張

規則はいずれも前後両方向を含む。入力の語彙範疇列を Γ、目標を S、n = |Γ| とする。

| 体系 | 使用する規則 | 十分な探索領域 | 有限領域への還元 | 辞書を含む判定定理 |
|---|---|---|---|---|
| T | 適用と型上げ | V₀ | `subformula_property` | `Cgt` |
| TB | T と調和合成 | V₁ | `harmonic_vocabulary` | `Cgtb` |
| TBX | TB と交差合成 | 深さ 2M 以下 | `small_model_property` | `Cgtbbx` |

V₀ は Γ と S の全部分範疇の集合。V₁ は V₀ にその2元から作れる左右のスラッシュを一段だけ加えた集合。
M = 9n + |V₀| とする。深さ制限には V₀ に現れる原子だけを使う。原子の深さは0。
制限を課すのは型上げ列を縮約した木で、各節点が親に渡す範疇と根の範疇である。

`decide_iff` は範疇列を固定した導出可能性と有限探索の同値を示す。
`parse_iff` は各位置に辞書の候補を1つずつ割り当てる仕様と判定関数の同値を示す。
実行に必要なのは原子の等値判定と各語に有限リストを返す計算可能な辞書である。
空列を導出する公理はない。辞書の値が空の語を含む入力も拒否する。

## 読み方と構成

証明を追うには、理論ブラウザで `Calculi.thy` の8規則と `Decidability.thy` の末尾を読む。
証明の分岐点は `Derivations.thy` の有界導出である。

| 論文 | 理論 | 内容 |
|---|---|---|
| 第1–2節 | Categories, Calculi, Vocabulary | 方向、規則、部分範疇、集合と列挙リストの対応 |
| 第3節 | Derivations, Finite_Search | 型上げ列の縮約、列挙器に共通な健全性と完全性 |
| 第4節 | Normalization, Subformula | 適用の許容性と右枝の不変条件による同時帰納法 |
| 第5–7節 | Right_Spines, Compression, Small_Model | フレームの走査、圧縮写像 H、印の個数と深さの上界 |
| 第8節 | Decidability | 3体系の有限探索と辞書の曖昧性 |
| 付録A | Optimizations, Examples | 符号付き出現回数、2語以下の特例、22件の計算例と1件の導出例 |
| 付録B | Tree_Parser | 導出木の存在と判定定理の対応、解析器の健全性と完全性 |
| 付録C | Code_Export | 定理名の対応表と Standard ML の出力 |

### 記法と改名

- `At` と `Sl` を `Atom` と `Slash` に変更し、方向を `Forward` と `Backward` で表す。
  `opposite_involution` は反転が対合であることを述べる。`concatenate` が旧 `seq` に当たる。
- `Γ ⊢ₘ X` が通常の導出、`Γ ⊢ₘ,ᵥ X` が有界導出、`A ≼ₜ B` が0回以上の型上げ。
  `X / Y` と `X ∖ Y` では共に X が結果、Y が引数である。スラッシュは非結合。
  `context includes category_syntax begin … end` の中で有効にする。標準の除算を外すのはこの範囲に限る。
- `slash_closure` を共通化した。`closed_vocabulary`、`enumeration`、`marking` の各 locale が
  閉性、列挙仕様、圧縮写像の仮定をそれぞれまとめる。圧縮の証明は調和合成の正規化から独立している。
- 右枝上のフレームの反転をコードでは星、論文では上線で表す。
  `compress` は先頭3フレームのうち2個を除く。成功する走査の始状態と終状態をすべて保つには
  長さ2で十分で、長さ1では不十分である（`two_frames_necessary`）。
  この最適性は局所圧縮に限る。文法全体の必要深さの下限は未確定である。

### 実行上の注意

`optimized_decision` をコード生成用の等式として証明した。原子の符号付き出現回数が合わなければ即座に拒否する。
TBX では最初に V₁ を試し、3語以上で失敗した場合にだけ深さ制限探索に進む。
後者は領域を逐次列挙する。重複を含む候補数は D₀ = |A|、Dₖ₊₁ = Dₖ + 2Dₖ² なので、
深さに対して二重指数規模となりうる。大きな否定例では実行時間に注意されたい。

## 導出木の構成

デモでは各行に語と範疇を入力する。たとえば TB で目標を `S/NP` とし、次の2行を入力すると、
Alice の型上げと likes との前向き調和合成で目的語を待つ構成素が得られる。

```text
Alice : NP
likes : (S\NP)/NP
```

語彙の候補は `|` で区切る。スラッシュを重ねる場合は括弧で結合を明示する。
導出線を選ぶと規則と前提が表示され、SVG として保存できる。

[Tree_Parser.thy](Tree_Parser.thy) は既存の判定関数を変更せずに、語順に並んだ葉、
型上げ1回につき1個の単項節点、二項規則の直後の範疇を記録した導出木を返す。
最初に見つかった木を1本返す。一般の交差合成では、局所探索を使い切った後に深さ制限探索へ進む。

| 定理 | 内容 |
|---|---|
| `tree_existence` | 指定した葉と結論を持つ正しい木が存在することと無制限の導出可能性が同値 |
| `derive_tree_iff` | 固定された範疇列で木の構成が成功することと `decide` が同値 |
| `parse_tree_sound` | 返された木は全規則、辞書、語順、目標を満たす |
| `licensed_tree_existence` | 辞書に適合する木の存在と `grammatical` が同値 |
| `parse_tree_iff`, `tree_parser_correct` | 木を返す解析器の成功と `parse` および `grammatical` が同値。T、TB、TBX でそれぞれ Cgt、Cgtb、Cgtbbx に対応 |

## デモと理論ブラウザのビルド

`--paper` を外すと Isabelle の理論ブラウザも生成する。以下の手順で論文からデモと理論へのリンクも使える。
ローカルの確認先は <http://127.0.0.1:8080/article.html>。

```sh
nix develop
scripts/export.sh
scripts/link.sh
node web/tests/parser.mjs
node web/serve.mjs
```

ブラウザテストはサーバーを自動で起動する。Chrome の場所が異なる場合は `CHROME_PATH` を設定する。

```sh
npm install --no-save --no-package-lock --ignore-scripts playwright-core@1.55.0
node web/tests/browser.mjs
```

[GitHub Actions](.github/workflows/pages.yml) は証明、論文、Scala.js デモをビルドし、
ブラウザで定理へのリンクと導出木を検査する。論文と再組版用ファイルは `categorial-paper` に保存する。
`main` への push 後、検査に成功した `build/site/` を GitHub Pages に公開する。

`build/site/CCG.scala` は Isabelle の出力そのもの。入力構文の読み取りと描画は証明の対象外である。
Web Worker は `parse_entries` の結果を `check_entries` で再検査する。計算を停止した場合や
15秒の制限に達した場合は未判定と表示する。Isabelle の解析器自体には時間制限を設けていない。

### Standard ML

生成済みの `sml/CCG.ML` と独立したテストを同梱した。Poly/ML の `poly` にパスを通す。

```sh
(cd sml && poly --script test.ML)
USER_HOME="$PWD/build/home" isabelle export -n -d . -O out -x '*:code/CCG.ML' Categorial
cmp out/Categorial.Code_Export/code/CCG.ML sml/CCG.ML
```

`check_string` は範疇列、`parse_string` は辞書と単語列を受け取る。`full_string` は深さ制限探索を直接実行する。
具体的な引数の順序と用例は `sml/test.ML` にある。
