#!/usr/bin/env bash
# Check the session and assemble the paper and the executable parser sources.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${ISABELLE_TYPST_SRC:?Run nix develop or set ISABELLE_TYPST_SRC to an Isabelle/Typst checkout}"
export USER_HOME="$PWD/build/home"
export TYPST_IGNORE_SYSTEM_FONTS=true
unset TYPST_FONT_PATHS
mkdir -p "$USER_HOME" build/engine build/site build/scala
# Stage.scala writes next to its sources. Keep the Nix store and user settings untouched.
cp -R "$ISABELLE_TYPST_SRC"/{etc,examples,scripts,src,templates,theories,LICENSE,THIRD_PARTY_NOTICES.txt} build/engine/
chmod -R u+w build/engine
stage=$(cd build/engine && isabelle scala scripts/Stage.scala)
isabelle components -u "$stage"
isabelle build -o threads=1 -D .
isabelle export -n -d . -O build/generated -x '*:code/CCG.scala' Categorial
cp build/generated/Categorial.Tree_Parser/code/CCG.scala build/scala/
cp output/categorial/index.html build/site/article.html
cp output/categorial.pdf build/site/
if [[ ${1:-} != --paper ]]; then
  isabelle build -o threads=1 -P "$PWD/build/site/theories" -D .
  test -s build/site/theories/Unsorted/Categorial/Tree_Parser.html
fi
