#!/bin/sh
# Compile every case and compare the rendered text with tests/expected/.
# `sh tests/run.sh --update` rewrites the expected files; read the diff.
set -u
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d) || exit 1
trap 'rm -rf "$out"' EXIT
# citeforge depends on smooth-pandoc; by default it is the neighbouring checkout.
core=${SMOOTH_PANDOC:-$PWD/../smooth-pandoc}
mkdir -p "$out/packages/preview/smooth-pandoc" "$out/packages/preview/citeforge"
ln -s "$core" "$out/packages/preview/smooth-pandoc/0.1.0"
ln -s "$PWD" "$out/packages/preview/citeforge/0.1.0"
export TYPST_PACKAGE_PATH="$out/packages"
fail=0

compile() { # name, source, extra args
  name=$1 source=$2
  shift 2
  if ! typst compile --root . "$@" "$source" "$out/$name.pdf" 2>"$out/$name.err" || [ -s "$out/$name.err" ]; then
    echo "FAIL $name"; cat "$out/$name.err"; fail=1; return 1
  fi
}

golden() { # name, source, extra args
  compile "$@" || return
  pdftotext -layout "$out/$1.pdf" "$out/$1.txt"
  if [ "${UPDATE:-}" = 1 ]; then cp "$out/$1.txt" "tests/expected/$1.txt"
  elif diff -u "tests/expected/$1.txt" "$out/$1.txt"; then echo "ok   $1"
  else echo "FAIL $1"; fail=1
  fi
}

[ "${1:-}" = --update ] && UPDATE=1

for style in apsa ieee chicago-notes apa nature; do
  golden "features-$style" tests/cases/features.typ --input "style=$style"
  golden "native-$style" tests/cases/native.typ --input "style=$style"
done
compile rules tests/cases/rules.typ && echo "ok   rules"

# Dependencies point inward: the rules import only each other and touch no
# markup, styles or rendering.
if grep -nE '#import "[^"]*(@|\.\./)|csl|smartquote|list\.item|(^|[^a-z-])cite\(|show |context' src/rules/*.typ; then
  echo "FAIL architecture: src/rules reaches outward"; fail=1
else
  echo "ok   architecture"
fi

for case in tests/cases/forge-*.typ; do
  [ -e "$case" ] || continue
  stem=$(basename "$case" .typ)
  for style in apsa ieee chicago-notes apa nature; do
    golden "$stem-$style" "$case" --input "style=$style"
  done
done

for source in tests/cases/error-*.typ; do
  name=$(basename "$source" .typ)
  expected=$(sed -n 's|^// expect: ||p' "$source")
  if typst compile --root . "$source" "$out/$name.pdf" 2>"$out/$name.err"; then
    echo "FAIL $name: compiled"; fail=1
  elif grep -qF "$expected" "$out/$name.err"; then echo "ok   $name"
  else echo "FAIL $name"; cat "$out/$name.err"; fail=1
  fi
done
exit $fail
