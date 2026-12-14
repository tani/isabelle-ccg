# 無制限の型上げを持つ範疇文法の決定可能性

[tani/lean-ccg の afc691a](https://github.com/tani/lean-ccg/tree/afc691a8704eddae4fd4914a0b687d4dfd9059ab)
をもとにした Isabelle2026 / HOL の独立セッション。英語論文は `output/categorial.pdf`。
本文の原稿、数学的定義、Isar 証明は同じ理論ファイルに収めた。
`document/root.tex` は組版を担当する。論文の第8節の判定定理と付録Bの対応表は Isabelle の
antiquotation を使っている。本文の数式と証明の解説は手で記述した。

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

- Isabelle2026 で14理論と Isabelle Document のビルドに成功。並列度は1。特に nested の検査はメモリを使う。
- Cgt、Cgtb、Cgtbbx、decide_iff、3つの有限領域定理、two_frames_necessary、optimized_decision のオラクル依存は空。
- Examples の22件を code_simp で証明。さらに nonadjacent では後向き交差合成と前向き適用を明示して3語の例を証明した。
- 生成された Standard ML で、同じ3語の例と深さ制限探索を含む11件が Poly/ML 5.9.2 で成功。
- 生成環境には ulem がなかったため、使っていない取り消し線命令に対してのみ、呼び出し時にエラーになる代替定義を用いた。
  通常の再ビルドには TeX Live の ulem を使用する。配布ソースには代替定義を含めていない。
