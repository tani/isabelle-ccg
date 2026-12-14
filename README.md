# 無制限の型上げを持つ範疇文法の決定可能性

[導出木デモ](https://tani.github.io/isabelle-ccg/) ·
[論文 HTML](https://tani.github.io/isabelle-ccg/article.html) ·
[Isabelle HTML](https://tani.github.io/isabelle-ccg/theories/Unsorted/Categorial/index.html) ·
[解析器の証明](Tree_Parser.thy) · [論文 PDF](output/categorial.pdf)

[tani/lean-ccg の afc691a](https://github.com/tani/lean-ccg/tree/afc691a8704eddae4fd4914a0b687d4dfd9059ab)
をもとにした Isabelle2026 / HOL の独立セッション。英語論文は `output/categorial.pdf`。
本文の原稿、数学的定義、Isar 証明は同じ理論ファイルに収めた。
`document/root.tex` は組版を担当する。論文の第8節の判定定理と付録Bの対応表は Isabelle の
antiquotation を使っている。本文の数式と証明の解説は手で記述した。

## 導出木の構成

デモでは各行に語と範疇を入力する。たとえば TB で目標を `S/NP` とし、次の2行を入力すると、
Alice の型上げと likes との前向き調和合成で目的語を待つ構成素が得られる。

```text
Alice : NP
likes : (S\NP)/NP
```

語彙の候補は `|` で区切る。スラッシュを重ねる場合は括弧で結合を明示する。
導出線を選ぶと規則と前提が表示され、SVG として保存できる。

新しい理論 `Tree_Parser.thy` は既存の判定関数を変更せずに、語順に並んだ葉、
型上げ1回につき1個の単項節点、二項規則の直後の範疇を記録した導出木を返す。
最初に見つかった木を1本返す。一般の交差合成では、局所探索を使い切った後に深さ制限探索へ進む。

| 定理 | 内容 |
|---|---|
| `tree_existence` | 指定した葉と結論を持つ正しい木が存在することと無制限の導出可能性が同値 |
| `derive_tree_iff` | 固定された範疇列で木の構成が成功することと `decide` が同値 |
| `parse_tree_sound` | 返された木は全規則、辞書、語順、目標を満たす |
| `licensed_tree_existence` | 辞書に適合する木の存在と `grammatical` が同値 |
| `parse_tree_iff`, `tree_parser_correct` | 木を返す解析器の成功と `parse` および `grammatical` が同値。T、TB、TBX でそれぞれ Cgt、Cgtb、Cgtbbx に対応 |

## GitHub Actions とローカル再現

`main` の更新時に、全理論を検査し、Isabelle の HTML 文書と Scala コードを生成して
Scala.js にリンクする。テスト後に GitHub Pages に配布する。プルリクエストでは検査のみを実行する。
論文の可視ブロックは Pandoc で数式を含む HTML（MathML）にも変換する。論文 PDF はリポジトリ内の版を配布する。
Pages の公開元には GitHub Actions を指定する。

CI とローカルで同じ `flake.lock` を使う。Nix の `nix-command` と `flakes` を有効にしておく。
`flake.nix` は HOL ヒープを含む Nixpkgs の Isabelle2025-2 を提供する。
初版 PDF の組版には Isabelle2026 を使った。

```sh
nix build --no-link .#isabelle
nix shell .#isabelle -c isabelle version
nix develop
```

`nix develop` で開いたシェルから `scripts/export.sh` を実行できる。
次の手順では同じ環境を一つのコマンドに限定して使う。デモには別途
JDK 21、Scala CLI 1.9.1、Node.js、Python 3、Pandoc 3、Chrome を使う。
ローカルで Chrome の場所が異なる場合は CHROME_PATH を設定する。

```sh
nix shell .#isabelle -c scripts/export.sh
scripts/link.sh
node web/tests/parser.mjs
npm install --no-save --no-package-lock --ignore-scripts playwright-core@1.55.0
node web/tests/browser.mjs
python3 -m http.server --directory build/site 8080
```

`build/site/CCG.scala` は Isabelle の出力そのもの。入力構文の読み取りと描画は証明の対象外である。
Web Worker は `parse_entries` の結果を `check_entries` で再検査する。計算を停止した場合や
15秒の制限に達した場合は未判定と表示する。Isabelle の解析器自体には時間制限を設けていない。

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

まず Isabelle/jEdit で `Calculi.thy` の8規則と `Decidability.thy` の末尾を読む。
証明の分岐点は `Derivations.thy` の有界導出である。

| 論文 | 理論 | 内容 |
|---|---|---|
| 第1–2節 | Categories, Calculi, Vocabulary | 方向、規則、部分範疇、集合と列挙リストの対応 |
| 第3節 | Derivations, Finite_Search | 型上げ列の縮約、列挙器に共通な健全性と完全性 |
| 第4節 | Normalization, Subformula | 適用の許容性と右枝の不変条件による同時帰納法 |
| 第5–7節 | Right_Spines, Compression, Small_Model | フレームの走査、圧縮写像 H、印の個数と深さの上界 |
| 第8節 | Decidability | 3体系の有限探索と辞書の曖昧性 |
| 付録A | Optimizations, Examples | 符号付き出現回数、2語以下の特例、22件の計算例と1件の導出例 |
| 付録B | Code_Export | 定理名の対応表と Standard ML の出力 |

### 記法と改名

- `At` と `Sl` を `Atom` と `Slash` に変更し、方向を `Forward` と `Backward` で表す。
  `opposite_involution` は反転が対合であることを述べる。`concatenate` が旧 `seq` に当たる。
- `Γ ⊢ₘ X` が通常の導出、`Γ ⊢ₘ,ᵥ X` が有界導出、`A ≼ₜ B` が0回以上の型上げ。
  `X / Y` と `X ∖ Y` では共に X が結果、Y が引数である。スラッシュは非結合。
  `context includes category_syntax begin … end` の中で有効にする。標準の除算と集合差を外すのはこの範囲に限る。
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

## 再現手順

Isabelle2026 と通常の TeX Live 環境を用意し、ROOT のあるディレクトリで実行する。
HOL 以外のセッションや AFP は不要。文書には pdfLaTeX、mathpazo、helvet、Latin Modern、
booktabs、microtype、titlesec、fancyhdr、ulem 等を使う。

```sh
isabelle build -o threads=1 -D .
isabelle build_log -v -T Categorial.Decidability Categorial
isabelle build_log -v -T Categorial.Code_Export Categorial
```

ビルドで `output/categorial.pdf` が生成される。
`(*<*)` と `(*>*)` は文書上で隠す範囲を指定する。範囲内の証明も検査される。
`thm_oracles` は主定理のオラクル依存を表示する。

### Standard ML

生成済みの `sml/CCG.ML` と独立したテストを同梱した。Poly/ML の `poly` にパスを通す。

```sh
(cd sml && poly --script test.ML)
isabelle export -n -d . -O out -x '*:code/CCG.ML' Categorial
cmp out/Categorial.Code_Export/code/CCG.ML sml/CCG.ML
```

`check_string` は範疇列、`parse_string` は辞書と単語列を受け取る。`full_string` は深さ制限探索を直接実行する。
具体的な引数の順序と用例は `sml/test.ML` にある。

## 検証記録

- 初版は Isabelle2026 で14理論と Isabelle Document のビルドに成功。並列度は1。特に nested の検査はメモリを使う。
- Cgt、Cgtb、Cgtbbx、decide_iff、3つの有限領域定理、two_frames_necessary、optimized_decision のオラクル依存は空。
- Examples の22件を code_simp で証明。さらに nonadjacent では後向き交差合成と前向き適用を明示して3語の例を証明した。
- 生成された Standard ML で、同じ3語の例と深さ制限探索を含む11件が Poly/ML 5.9.2 で成功。
- 生成環境には ulem がなかったため、使っていない取り消し線命令に対してのみ、呼び出し時にエラーになる代替定義を用いた。
  通常の再ビルドには TeX Live の ulem を使用する。配布ソースには代替定義を含めていない。
