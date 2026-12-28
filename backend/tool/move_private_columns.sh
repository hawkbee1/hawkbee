#!/bin/sh
# Moves the columns no client may read out of the tables every signed-in
# account reads, into tables of their own, before `backend:deploy` drops the
# columns with their data:
#
#   bt_battles.seed    of each planned or running battle  ->  bt_battle_seeds
#   bt_sections.kept   of each section                    ->  bt_section_kept
#   bt_battles.result  of each battle that has one        ->  bt_battle_results
#
# Each row keeps its ID: the battle's or the section's. A new table missing on
# the server is created first, with its columns, as
# backend/appwrite.config.json declares it, and the copy waits until its
# columns are available.
#
#   backend/tool/move_private_columns.sh [--dry-run]
#
#   --dry-run   says which tables it would create, counts what it would
#               copy, and writes nothing
#
# A row already copied with the same value is left alone, one added since (a
# player joined, a battle was planned or ended) is copied, and one whose value
# changed since is written again: until the deploy, the old columns hold the
# truth, so it can run twice. Once the deploy has dropped a column, it has
# nothing to copy from it. It ends with what to do next.
#
# The deploy, from the hawkbee root, in this order:
#   1. once battle_backend, battle_host, battle_team, then hawkbee are merged,
#      merge and pull:
#      git switch main && git pull && git submodule update --init --recursive
#   2. backend/tool/move_private_columns.sh (with --dry-run first to read what
#      it would do): it creates the new tables, then copies
#   3. dart run melos run backend:deploy, right after: it drops the three
#      columns and deploys the functions
#   4. rebuild the hosts and the app together: those built before read or
#      write the dropped columns
#
# Needs jq and the Appwrite CLI, signed in (`appwrite login`). It goes to the
# project of backend/appwrite.config.json, as `appwrite push` does.
set -eu

database=hawkbee
config=appwrite.config.json
new_tables='bt_battle_seeds bt_section_kept bt_battle_results'
dry_run='' left=''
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

# The CLI calls the TablesDB service tables-db; some versions say tablesdb.
tdb=''
for name in tables-db tablesdb; do
  if appwrite "$name" --help 2>&1 | grep -q create-table; then
    tdb=$name
    break
  fi
done
[ -n "$tdb" ] || die 'this Appwrite CLI has no tables-db command: update it'

# Everything goes through the project of the folder with appwrite.config.json.
cd "$(dirname "$0")/.."

table() { # table <id>: the table, with its columns; fails when there is none
  appwrite "$tdb" get-table --database-id "$database" --table-id "$1" --json < /dev/null
}

table bt_battles > /dev/null 2>&1 ||
  die "cannot read the table bt_battles: is the CLI signed in?"

# The columns of [the JSON array of columns on stdin], in words.
in_words() {
  jq -r '[.[] | "\(.key) (\(.type)\(if .required then ", required" else "" end))"]
    | join(", ")'
}

# Waits until every column of the table <id> is available.
await_columns() {
  tries=0
  until state=$(table "$1" | jq -r '[.columns[].status]
      | if all(. == "available") then "available"
        elif any(. == "failed" or . == "stuck") then "failed"
        else "processing" end') && [ "$state" = available ]; do
    [ "$state" != failed ] || die "$1: a column failed to be created: see the Console"
    tries=$((tries + 1))
    [ "$tries" -lt 120 ] || die "$1: its columns are still not available after 2 minutes"
    sleep 1
  done
}

# Creates the table <id>, then the columns it lacks, as appwrite.config.json
# declares them, and waits until they are available. A table that has them
# all is left alone. With --dry-run, says what it would create.
ensure() {
  wanted=$(jq -c --arg id "$1" '.tables[] | select(."$id" == $id)' "$config")
  [ -n "$wanted" ] || die "$1 is not in backend/$config"
  [ "$(printf '%s\n' "$wanted" | jq '."$permissions" | length')" -eq 0 ] ||
    die "$1 grants a client a permission in backend/$config: it must grant none"
  if server=$(table "$1" 2> /dev/null); then
    have=$(printf '%s\n' "$server" | jq -c '[.columns[].key]')
    created=''
  elif [ -n "$dry_run" ]; then
    echo "$1: not created yet; would create it, with no client permission," \
      "and its columns $(printf '%s\n' "$wanted" | jq -c .columns | in_words)"
    return 0
  else
    appwrite "$tdb" create-table --database-id "$database" --table-id "$1" \
      --name "$(printf '%s\n' "$wanted" | jq -r .name)" \
      --row-security "$(printf '%s\n' "$wanted" | jq .rowSecurity)" \
      --enabled "$(printf '%s\n' "$wanted" | jq .enabled)" \
      --json < /dev/null > /dev/null || die "$1 could not be created"
    have='[]'
    created=yes
  fi
  lacking=$(printf '%s\n' "$wanted" |
    jq -c --argjson have "$have" '[.columns[] | select(.key as $key | $have | index($key) == null)]')
  if [ "$lacking" = '[]' ]; then
    [ -n "$dry_run" ] || await_columns "$1"
    echo "$1: created already"
    return 0
  fi
  if [ -n "$dry_run" ]; then
    echo "$1: would add its columns $(printf '%s\n' "$lacking" | in_words)"
    return 0
  fi
  while IFS=$tab read -r key type required; do
    case $type in
      integer | mediumtext) ;;
      *) die "$1.$key: this script creates no $type column" ;;
    esac
    appwrite "$tdb" "create-$type-column" --database-id "$database" \
      --table-id "$1" --key "$key" --required "$required" \
      --json < /dev/null > /dev/null || die "the column $1.$key could not be created"
  done << EOF
$(printf '%s\n' "$lacking" | jq -r '.[] | [.key, .type, .required] | @tsv')
EOF
  await_columns "$1"
  echo "$1: ${created:+created, }columns $(printf '%s\n' "$lacking" | in_words) available"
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
  appwrite "$tdb" list-rows --database-id "$database" --table-id "$page_table" \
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
      appwrite "$tdb" "$1" --database-id "$database" --table-id "$2" \
        --row-id "$id" --data "$data" --json < /dev/null > /dev/null ||
        die "$1 of $id in $2 failed"
    done
}

move() { # move <from> <column> <to> <which rows> <query>...
  from=$1 column=$2 to=$3 which=$4
  shift 4
  source_table=$(table "$from") || die "cannot read the table $from"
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
    copied='[]'
  else
    die "$to is not created yet"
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

for new_table in $new_tables; do
  ensure "$new_table"
done
move bt_battles seed bt_battle_seeds 'planned or running battles' \
  '{"method":"equal","attribute":"status","values":["planned","running"]}'
move bt_sections kept bt_section_kept 'every section'
move bt_battles result bt_battle_results 'every battle with one'

echo
if [ -z "$left" ]; then
  echo 'The three columns are dropped: nothing is left to move. Rebuild the'
  echo 'hosts and the app together, if that is not done yet.'
  exit 0
fi
echo 'Next, from the hawkbee root, in this order:'
if [ -n "$dry_run" ]; then
  echo '  backend/tool/move_private_columns.sh            creates the tables,'
  echo '                                                  then copies'
fi
cat << 'EOF'
  dart run melos run backend:deploy               right after the copy: it drops
                                                  bt_battles.seed,
                                                  bt_sections.kept and
                                                  bt_battles.result, and
                                                  deploys the functions
  rebuild the hosts and the app together          those built before read or
                                                  write the dropped columns
A battle that ends, or a player who joins, between the copy and the deploy
changes the old columns: run the copy again just before the deploy.
EOF
