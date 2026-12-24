#!/usr/bin/env bash
# Runs setup.sh against fake curl and gh commands. No network, no real secrets.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
export TMP
mkdir "$TMP/bin"

cat > "$TMP/bin/curl" <<'MOCK'
#!/usr/bin/env bash
echo "$*" >> "$TMP/args"
url=$(cat)
case $url in
  *bot999:*) echo '{"ok":false,"description":"Unauthorized"}' ;;
  */getMe*) echo '{"ok":true,"result":{"username":"demo_bot"}}' ;;
  */sendMessage*) echo '{"ok":true}' ;;
  */getUpdates*)
    code=$(grep -oE 'vincular_[0-9a-f]{8}' "$TMP/out" | head -1)
    # First poll: only a stranger's message. Second poll: the right code.
    if [[ $* != *offset=8* ]]; then
      echo '{"ok":true,"result":[{"update_id":7,"message":{"text":"hola","chat":{"id":666,"type":"private"}}}]}'
    else
      jq -n --arg t "$PREFIX$code" --arg key "$KEY" --arg type "$TYPE" --argjson id "$ID" \
        '{ok:true,result:[{update_id:8,($key):{text:$t,chat:{id:$id,type:$type,title:"Demo"}}}]}'
    fi ;;
esac
MOCK
cat > "$TMP/bin/gh" <<'MOCK'
#!/usr/bin/env bash
if [ "$1 $2" = "secret set" ]; then cat > "$TMP/secret_$3"; fi
MOCK
chmod +x "$TMP/bin/curl" "$TMP/bin/gh"

run() { # token answer kind
  rm -f "$TMP"/secret_* "$TMP/args"
  printf '%s\n%s\n' "$1" "$2" |
    PATH="$TMP/bin:$PATH" "${BASH:-bash}" "$ROOT/setup.sh" -r demo/repo -t "$3" > "$TMP/out" 2>&1
}
fail() { echo "FAIL: $1"; cat "$TMP/out"; exit 1; }

check_link() { # kind update_key chat_type chat_id text_prefix
  export KEY=$2 TYPE=$3 ID=$4 PREFIX=$5
  run "123:abc" s "$1" || fail "$1"
  [ "$(cat "$TMP/secret_CHAT_ID")" = "$4" ] || fail "$1: wrong chat id"
  [ "$(cat "$TMP/secret_BOT_TOKEN")" = "123:abc" ] || fail "$1: wrong token"
  ! grep -q "123:abc" "$TMP/args" "$TMP/out" || fail "$1: token leaked"
  echo "ok: $1"
}

check_link private message private 42 "/start "
check_link group message supergroup -10042 "/start@demo_bot "
check_link channel channel_post channel -10043 ""

if run "123:abc" n channel; then fail "cancel should exit with an error"; fi
[ ! -e "$TMP/secret_CHAT_ID" ] || fail "cancel saved secrets"
echo "ok: cancel"

if run "999:bad" s private; then fail "bad token accepted"; fi
grep -q Unauthorized "$TMP/out" || fail "missing Telegram error"
[ ! -e "$TMP/secret_BOT_TOKEN" ] || fail "bad token saved"
echo "ok: rejected token"
