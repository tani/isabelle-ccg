#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/site
cp web/static/* build/site/
python3 scripts/article.py
cp output/categorial.pdf build/site/
cp build/scala/CCG.scala build/site/
scala-cli --power package web/Parser.scala build/scala/CCG.scala \
  --js --scala 3.7.3 --js-version 1.19.0 --server=false \
  --force -o build/site/parser.js
