#!/bin/sh
# Starts a Battle Team battle on the local Appwrite: the next battle of a war,
# or a new war with its first battle.
#
#   backend/tool/new_battle.sh --map mesnil_au_grain --war <war> [--fast]
#   backend/tool/new_battle.sh --map voiteur --new-war blue,red [--fast]
#
#   --map <id>          the map; a running host must serve it
#   --war <id>          the war the battle goes on with
#   --new-war <a,b,…>   creates a war that these accounts (user IDs) join
#   --fast              testing settings: 1 AP a second, test units, a section
#                       that left the field is back after a minute (24 h by
#                       the rules)
#   --settings <json>   other settings, in the shape of battle.yaml; with
#                       --fast they are added to it, and win over it
#   --plan-only         plans the battle, does not start it
#
# It prints the war, the battle, its teams and the host that claimed it. A
# battle that has ended and was not carried over is carried over first. When
# the war's battle still runs, the new one is planned behind it: a war ends
# with its battle when nothing else is planned (SOC-17). When battles were
# already planned, the first of them starts, and the new one waits its turn.
#
# Needs jq, curl and the Appwrite CLI, signed in (`appwrite login`). The
# battle is started as the account labeled `btadmin`, by a token that lives
# in this process only. APPWRITE_ENDPOINT and APPWRITE_PROJECT_ID change
# where it goes (default: the local stack, project hawkbee).
set -eu

endpoint=${APPWRITE_ENDPOINT:-http://appwrite-traefik/v1}
project=${APPWRITE_PROJECT_ID:-hawkbee}
database=hawkbee
map='' war='' accounts='' settings='{}' fast='' plan_only=''

die() {
  echo "new_battle: $*" >&2
  exit 1
}

usage() {
  sed -n '2,/^set -eu/{/^#/{s/^# \{0,1\}//;p;}}' "$0"
  exit "${1:-0}"
}

while [ $# -gt 0 ]; do
  case $1 in
    --map | --war | --new-war | --settings)
      [ $# -ge 2 ] || die "$1 needs a value"
      case $1 in
        --map) map=$2 ;;
        --war) war=$2 ;;
        --new-war) accounts=$2 ;;
        --settings) settings=$2 ;;
      esac
      shift 2
      ;;
    --fast) fast=yes && shift ;;
    --plan-only) plan_only=yes && shift ;;
    -h | --help) usage ;;
    *) usage 64 >&2 ;;
  esac
done
[ -n "$map" ] || usage 64 >&2
[ -n "$war" ] || [ -n "$accounts" ] || die 'say --war <id> or --new-war <accounts>'
[ -z "$war" ] || [ -z "$accounts" ] || die '--war and --new-war exclude each other'
for tool in jq curl appwrite; do
  command -v "$tool" > /dev/null || die "$tool is missing"
done
printf '%s\n' "$settings" | jq -e 'type == "object"' > /dev/null 2>&1 || die '--settings is not a JSON object'
if [ -n "$fast" ]; then
  settings=$(printf '%s\n' "$settings" | jq -c '{ap: {recovery_delay_s: 1}, test_units: true, section_redeploy_lock_s: 60} * .')
fi

# Everything goes through the project of the folder with appwrite.config.json.
cd "$(dirname "$0")/.."

token() { # token <user id>: a JWT of that account
  appwrite users create-jwt --user-id "$1" --show-secrets --json | jq -er .jwt ||
    die "no token for the account $1: does it exist?"
}

run() { # run <function> <token> <JSON body>: prints its answer, fails on a refusal
  answer=$(jq -n --arg body "$3" '{body: $body, async: false}' |
    curl -sS "$endpoint/functions/$1/executions" \
      -H "X-Appwrite-Project: $project" -H "X-Appwrite-JWT: $2" \
      -H 'Content-Type: application/json' --data-binary @-)
  if [ "$(printf '%s\n' "$answer" | jq -r '.responseStatusCode // 0')" != 200 ]; then
    die "$1 refused: $(printf '%s\n' "$answer" | jq -r '.responseBody // .message // "no answer"')"
  fi
  printf '%s\n' "$answer" | jq -r .responseBody
}

row() { # row <table> <id>
  appwrite tables-db get-row --database-id "$database" --table-id "$1" --row-id "$2" --json 2> /dev/null ||
    die "no row $2 in $1"
}

admin=$(appwrite users list --json \
  --queries '{"method":"contains","attribute":"labels","values":["btadmin"]}' |
  jq -er '.users[0]."$id"') || die 'no account has the label btadmin'
admin_token=$(token "$admin")

if [ -n "$accounts" ]; then
  # Every token first: an unknown account must not leave an empty war behind.
  tokens=''
  for account in $(echo "$accounts" | tr ',' ' '); do
    account_token=$(token "$account")
    tokens="$tokens $account=$account_token"
  done
  war="w-$(date +%y%m%d-%H%M%S)"
  run bt_create_war "$admin_token" "$(jq -nc --arg war "$war" '{action: "create", warId: $war}')" > /dev/null
  for pair in $tokens; do
    run bt_create_war "${pair#*=}" \
      "$(jq -nc --arg war "$war" '{action: "join", warId: $war}')" > /dev/null
    echo "${pair%%=*} joined"
  done
  number=1
else
  state=$(row bt_wars "$war")
  [ "$(printf '%s\n' "$state" | jq -r .over)" = false ] || die "the war $war is over: nothing can be planned in it"
  number=$(appwrite tables-db list-rows --database-id "$database" --table-id bt_battles --json \
    --queries "$(jq -nc --arg war "$war" '{method: "equal", attribute: "war_id", values: [$war]}')" \
    --queries '{"method":"limit","values":[100]}' |
    jq '[.rows[]."$id" | capture("-(?<n>[0-9]+)$").n | tonumber] | (max // 0) + 1')
  [ -n "$number" ] || die "the battles of $war could not be read"
  current=$(printf '%s\n' "$state" | jq -r '.current // empty')
  if [ -n "$current" ]; then
    case $(row bt_battles "$current" | jq -r .status) in
      ended)
        # Nobody may run bt_end_battle, admins included: Appwrite does, when a
        # battle's row is updated. The signed-in CLI can.
        code=$(appwrite functions create-execution --function-id bt_end_battle --json \
          --body "$(jq -nc --arg id "$current" '{"$id": $id}')" | jq -r '.responseStatusCode // 0')
        [ "$code" = 200 ] || die "bt_end_battle could not carry $current over (answer $code)"
        echo "$current had ended: carried over"
        ;;
      running)
        [ -n "$plan_only" ] || echo "$current still runs: the new battle is planned behind it"
        plan_only=yes
        ;;
    esac
  fi
fi

battle="$war-$number"
[ ${#battle} -le 23 ] || die "the battle ID $battle is too long: 23 characters at most"
seed=$(od -An -N4 -tu4 /dev/urandom | tr -d ' ')
run bt_create_battle "$admin_token" "$(jq -nc --arg war "$war" --arg battle "$battle" \
  --arg map "$map" --argjson seed "$((seed % 2147483648))" --argjson settings "$settings" \
  '{action: "plan", warId: $war, battleId: $battle, mapId: $map, seed: $seed, settings: $settings}')" > /dev/null
echo "war     $war"
echo "battle  $battle on $map, planned"
[ -z "$plan_only" ] || exit 0

# The war's battles start in the order they were planned.
state=$(row bt_wars "$war")
next=$(printf '%s\n' "$state" | jq -r '.planned | fromjson | .[0]')
[ "$next" = "$battle" ] || echo "$next was planned before it: starting that one"
started=$(run bt_create_battle "$admin_token" \
  "$(jq -nc --arg battle "$next" '{action: "start", battleId: $battle}')")
printf '%s\n' "$started" | jq -r '"started \(.map_id)", (.teams | fromjson | to_entries[] | "\(.key)  \(.value | join(", "))")'

# A host looks for new battles every 10 s.
tries=0
while [ $tries -lt 20 ]; do
  host=$(row bt_battles "$next" | jq -r '.host // empty')
  if [ -n "$host" ]; then
    echo "host    $host"
    exit 0
  fi
  tries=$((tries + 1))
  sleep 3
done
die "no host claimed $next in a minute: does a running host serve its map?"
