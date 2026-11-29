#!/usr/bin/env bash
# Checks the naming rules described in README.md ("Folder naming").
# Looks only at files tracked by git. Dot-folders such as .github are skipped.
set -euo pipefail
export LC_ALL=C

cd "$(git rev-parse --show-toplevel)"

solution="SystemPrototype.sln"
name_pattern='^[0-9][0-9]_[A-Z][A-Za-z0-9]*$'
errors=0
expected=1

fail() {
  echo "ERROR: $1"
  errors=$((errors + 1))
}

tracked=$(git -c core.quotePath=false ls-files)
folders=$(printf '%s\n' "$tracked" | awk -F/ 'NF > 1 && $1 !~ /^\./ { print $1 }' | sort -u)

if [ -z "$folders" ]; then
  fail "no topic folders found"
fi
if [ ! -f "$solution" ]; then
  fail "$solution is missing"
  solution=/dev/null
fi

while IFS= read -r folder; do
  [ -n "$folder" ] || continue

  if [[ ! $folder =~ $name_pattern ]]; then
    fail "'$folder' must be named NN_PascalCase, for example 01_QueryDBShard"
    continue
  fi

  # 10# stops bash reading 08 and 09 as octal.
  number=$((10#${folder%%_*}))
  if [ "$number" -ne "$expected" ]; then
    fail "$(printf "'%s' should be number %02d (numbers start at 01, with no gaps or duplicates)" "$folder" "$expected")"
  fi
  expected=$((number + 1))

  project="${folder#*_}.csproj"
  if ! grep -Fxq -- "$folder/$project" <<< "$tracked"; then
    fail "'$folder' must contain $project"
  fi
done <<< "$folders"

while IFS= read -r path; do
  [ -n "$path" ] || continue
  # .sln files use backslashes in project paths.
  solution_path=$(printf '%s' "$path" | tr '/' '\\')
  if ! grep -Fq -- "\"$solution_path\"" "$solution"; then
    fail "'$path' is not listed in SystemPrototype.sln"
  fi
done <<< "$(grep '\.csproj$' <<< "$tracked" || true)"

if [ "$errors" -gt 0 ]; then
  echo "$errors problem(s) found. See 'Folder naming' in README.md."
  exit 1
fi
echo "All folder and project names follow the conventions."
