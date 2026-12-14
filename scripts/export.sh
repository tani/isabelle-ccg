#!/usr/bin/env bash
# Check all theories and build the Isabelle browser presentation without a TeX dependency.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/session build/site build/scala
cp ./*.thy build/session/
cp -r document build/session/
sed 's/document = pdf/document = false/' ROOT > build/session/ROOT
# Stop on proof errors before generating the full HOL presentation.
isabelle build -o threads=1 -D build/session
isabelle build -o threads=1 -P "$PWD/build/site/theories" -D build/session
isabelle export -n -d build/session -O build/generated -x '*:code/CCG.scala' Categorial
cp build/generated/Categorial.Tree_Parser/code/CCG.scala build/scala/
test -s build/site/theories/Unsorted/Categorial/Tree_Parser.html
