#!/bin/sh
# Copies the columns no client may read into the tables made for them, before
# `backend:deploy` drops the columns with their data:
#
#   bt_battles.seed   of each planned or running battle  ->  bt_battle_seeds
#   bt_sections.kept  of each section                    ->  bt_section_kept
#
# Each row keeps its ID: the battle's or the section's.
#
#   backend/tool/move_private_columns.sh [--dry-run]
#
#   --dry-run   counts what it would copy, and writes nothing
#
# A row already copied with the same value is left alone, one added since (a
# player joined, a battle was planned) is copied, and one whose value changed
# since (a battle ended) is written again: until the deploy, the old columns
# hold the truth, so it can run twice. Once the deploy has dropped a column,
# it has nothing to copy from it. It ends with what to do next.
#
# The deploy, from the hawkbee root, in this order:
#   1. once battle_backend, battle_host, battle_team, then hawkbee are merged:
#      git switch main && git pull && git submodule update --init --recursive
#   2. (cd backend && appwrite push tables), ticking bt_battle_seeds and
#      bt_section_kept only: with --all --force, the push would drop the old
#      columns before the copy
#   3. backend/tool/move_private_columns.sh --dry-run: read the counts
#   4. backend/tool/move_private_columns.sh: the copy
#   5. dart run melos run backend:deploy, right after: it drops the two
#      columns and deploys the functions
#   6. backend/tool/move_private_columns.sh --dry-run: both dropped already
#   7. rebuild the hosts and the app together: those built before read the
#      dropped columns
#
# Needs jq and the Appwrite CLI, signed in (`appwrite login`). It goes to the
# project of backend/appwrite.config.json, as `appwrite push` does.
set -eu

database=hawkbee
dry_run='' left='' missing=''
tab=$(printf '\t')

die() {
  echo "move_private_columns: $*" >&2
  exit 1
}

usage() {
  sed -n '2,/^set -eu/{/^#/{s/^# \{0,1\}//;p;}}' "$0"
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case $1 in
    --dry-run) dry_run=yes && shift ;;
    -h | --help) usage ;;
    *) usage 64 >&2 ;;
  esac
done
for tool in jq appwrite; do
  command -v "$tool" > /dev/null || die "$tool is missing"
done

# Everything goes through the project of the folder with appwrite.config.json.
cd "$(dirname "$0")/.."

table() { # table <id>: the table, with its columns; fails when there is none
  appwrite tables-db get-table --database-id "$database" --table-id "$1" --json < /dev/null
}

page() { # page <table> <after> <query>...: up to 100 rows after the row <after>
  page_table=$1 page_after=$2
  shift 2
  count=$#
  for query in "$@"; do
    set -- "$@" --queries "$query"
  done
  shift "$count"
  set -- "$@" --queries '{"method":"limit","values":[100]}'
  if [ -n "$page_after" ]; then
    set -- "$@" --queries "$(jq -nc --arg id "$page_after" '{method: "cursorAfter", values: [$id]}')"
  fi
  appwrite tables-db list-rows --database-id "$database" --table-id "$page_table" \
    --json "$@" < /dev/null
}

rows() { # rows <table> <query>...: every row the queries find, as one JSON array
  rows_table=$1
  shift
  found='[]' after=''
  while :; do
    got=$(page "$rows_table" "$after" "$@") || die "the rows of $rows_table could not be read"
    found=$(printf '%s\n%s\n' "$found" "$got" | jq -sc '.[0] + .[1].rows')
    [ "$(printf '%s\n' "$got" | jq '.rows | length')" -eq 100 ] || break
    after=$(printf '%s\n' "$got" | jq -r '.rows[-1]."$id"')
  done
  printf '%s\n' "$found"
}

write() { # write <create-row|update-row> <table> <column> <JSON array of {id, value}>
  printf '%s\n' "$4" |
    jq -r --arg column "$3" '.[] | "\(.id)\t\({($column): .value} | tojson)"' |
    while IFS=$tab read -r id data; do
      appwrite tables-db "$1" --database-id "$database" --table-id "$2" \
        --row-id "$id" --data "$data" --json < /dev/null > /dev/null ||
        die "$1 of $id in $2 failed"
    done
}

move() { # move <from> <column> <to> <which rows> <query>...
  from=$1 column=$2 to=$3 which=$4
  shift 4
  source_table=$(table "$from") || die "cannot read the table $from: is the CLI signed in?"
  if ! printf '%s\n' "$source_table" |
    jq -e --arg column "$column" 'any(.columns[]; .key == $column)' > /dev/null; then
    echo "$from.$column: dropped already, nothing to copy"
    return 0
  fi
  left=yes
  fields=$(jq -nc --arg column "$column" '{method: "select", values: ["$id", $column]}')
  if table "$to" > /dev/null 2>&1; then
    copied=$(rows "$to" "$fields")
  elif [ -n "$dry_run" ]; then
    echo "$to: not created yet"
    missing=yes
    copied='[]'
  else
    die "$to is not created yet: in backend/, run \`appwrite push tables\` and tick bt_battle_seeds and bt_section_kept only"
  fi
  found=$(rows "$from" "$fields" "$@")
  plan=$(printf '%s\n%s\n' "$found" "$copied" |
    jq -sc --arg column "$column" '
      (.[1] | map({key: ."$id", value: .[$column]}) | from_entries) as $copied
      | [.[0][] | select(.[$column] != null)
          | {id: ."$id", value: .[$column]} | .copied = $copied[.id]]
      | {create: map(select(.copied == null)),
         update: map(select(.copied != null and .copied != .value)),
         same: map(select(.copied == .value)) | length}')
  creates=$(printf '%s\n' "$plan" | jq '.create | length')
  updates=$(printf '%s\n' "$plan" | jq '.update | length')
  same=$(printf '%s\n' "$plan" | jq '.same')
  echo "$from.$column -> $to ($which): $creates to copy, $updates changed since copied, $same copied already"
  [ -z "$dry_run" ] || return 0
  write create-row "$to" "$column" "$(printf '%s\n' "$plan" | jq -c '.create')"
  write update-row "$to" "$column" "$(printf '%s\n' "$plan" | jq -c '.update')"
  echo "$from.$column -> $to: written"
}

move bt_battles seed bt_battle_seeds 'planned or running battles' \
  '{"method":"equal","attribute":"status","values":["planned","running"]}'
move bt_sections kept bt_section_kept 'every section'

echo
if [ -z "$left" ]; then
  echo 'Both columns are dropped: nothing is left to move. Rebuild the hosts and'
  echo 'the app together, if that is not done yet.'
  exit 0
fi
echo 'Next, from the hawkbee root, in this order:'
if [ -n "$missing" ]; then
  echo '  (cd backend && appwrite push tables)            tick bt_battle_seeds and'
  echo '                                                  bt_section_kept only'
fi
if [ -n "$dry_run" ]; then
  echo '  backend/tool/move_private_columns.sh            the copy'
fi
cat << 'EOF'
  dart run melos run backend:deploy               right after the copy: it drops
                                                  bt_battles.seed and
                                                  bt_sections.kept, and deploys
                                                  the functions
  backend/tool/move_private_columns.sh --dry-run  both columns: dropped already
  rebuild the hosts and the app together          those built before read the
                                                  dropped columns
A battle that ends, or a player who joins, between the copy and the deploy
changes the old columns: run the copy again just before the deploy.
EOF
