#!/usr/bin/env bash
# Links a Telegram bot to a chat and stores BOT_TOKEN and CHAT_ID as GitHub secrets.
set -euo pipefail

WAIT_SECONDS=180

usage() {
  cat <<'USAGE'
Uso: ./setup.sh [-r OWNER/REPO] [-t private|group|channel]

  -r  Repositorio de GitHub donde guardar los secretos
  -t  Tipo de chat que recibirá los avisos
  -h  Muestra esta ayuda

Si omites una opción, el script te la pregunta.
USAGE
}

die() { echo "Error: $*" >&2; exit 1; }

# The token goes through stdin so it never shows up in the process list
tg() {
  local method=$1; shift
  printf 'url = "https://api.telegram.org/bot%s/%s"\n' "$BOT_TOKEN" "$method" |
    curl -sS --max-time 40 -K - "$@"
}

require_ok() {
  jq -e '.ok' >/dev/null 2>&1 <<<"$1" ||
    die "Telegram: $(jq -r '.description // "respuesta no válida"' 2>/dev/null <<<"$1")"
}

REPO="" KIND=""
while getopts ":r:t:h" opt; do
  case $opt in
    r) REPO=$OPTARG ;;
    t) KIND=$OPTARG ;;
    h) usage; exit 0 ;;
    *) usage >&2; exit 1 ;;
  esac
done

for cmd in curl jq gh; do
  command -v "$cmd" >/dev/null || die "falta '$cmd'. Instálalo y vuelve a intentarlo."
done
gh auth status >/dev/null 2>&1 || die "gh no tiene sesión iniciada. Ejecuta: gh auth login"

[ -n "$REPO" ] || read -rp "Repositorio (OWNER/REPO): " REPO
[[ $REPO =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || die "el repositorio debe tener el formato OWNER/REPO."
gh repo view "$REPO" --json name >/dev/null 2>&1 || die "no puedo acceder a $REPO."

[ -n "$KIND" ] || read -rp "Tipo de chat (private, group, channel): " KIND
case $KIND in
  private) TYPES='["private"]' ;;
  group)   TYPES='["group","supergroup"]' ;;
  channel) TYPES='["channel"]' ;;
  *) die "tipo de chat no válido: usa private, group o channel." ;;
esac

cat <<'HELP'

Paso 1 de 3: token del bot
  Es la clave que te dio @BotFather al crear el bot. Para verla otra vez:
  1. Abre https://t.me/BotFather y envía /mybots
  2. Elige tu bot y pulsa "API Token"
  Se parece a 123456789:ABCdef...
  Si aún no tienes bot, envía /newbot a @BotFather.

HELP
read -rsp "Pega el token y pulsa Enter (no se verá): " BOT_TOKEN; echo
[[ $BOT_TOKEN =~ ^[0-9]+:[A-Za-z0-9_-]+$ ]] || die "eso no parece un token. Cópialo completo desde @BotFather: /mybots > tu bot > API Token."

ME=$(tg getMe); require_ok "$ME"
BOT=$(jq -r '.result.username' <<<"$ME")

# A one-time code makes sure we link the user's chat and not somebody else's
CODE="vincular_$(od -An -N4 -tx1 /dev/urandom | tr -d ' \n')"

echo; echo "Paso 2 de 3: vincular el chat con @$BOT"
case $KIND in
  private)
    echo "Abre este enlace y pulsa Iniciar:"
    echo "  https://t.me/$BOT?start=$CODE" ;;
  group)
    echo "Abre este enlace y elige el grupo:"
    echo "  https://t.me/$BOT?startgroup=$CODE"
    echo "Si el bot ya está en el grupo, escribe allí:"
    echo "  /start@$BOT $CODE" ;;
  channel)
    echo "1. Abre este enlace y añade el bot como administrador del canal:"
    echo "  https://t.me/$BOT?startchannel&admin=post_messages"
    echo "2. Publica este mensaje en el canal (luego puedes borrarlo):"
    echo "  $CODE" ;;
esac
echo; echo "Esperando (máximo $WAIT_SECONDS s)..."

CHAT="" OFFSET=0 DEADLINE=$((SECONDS + WAIT_SECONDS))
while [ -z "$CHAT" ] && [ "$SECONDS" -lt "$DEADLINE" ]; do
  UPDATES=$(tg getUpdates --data-urlencode "offset=$OFFSET" --data-urlencode "timeout=25" \
    --data-urlencode 'allowed_updates=["message","channel_post"]')
  require_ok "$UPDATES"
  CHAT=$(jq -c --arg code "$CODE" --argjson types "$TYPES" '
    [.result[] | (.message // .channel_post // empty)
      | select(((.text // "") | split(" ") | last) == $code)
      | .chat | select(.type as $t | $types | index($t) != null)] | first // empty' <<<"$UPDATES")
  OFFSET=$(jq --argjson current "$OFFSET" '[.result[].update_id + 1, $current] | max' <<<"$UPDATES")
done
[ -n "$CHAT" ] || die "no recibí el código a tiempo. Vuelve a ejecutar el script."

CHAT_ID=$(jq -r '.id' <<<"$CHAT")
CHAT_NAME=$(jq -r '.title // .first_name // "chat" | gsub("[[:cntrl:]]"; "")' <<<"$CHAT")

echo; echo "Paso 3 de 3: guardar los secretos"
echo "Chat encontrado: $CHAT_NAME. No tienes que copiar el chat ID."
read -rp "¿Guardar BOT_TOKEN y CHAT_ID en $REPO? Reemplaza los que existan. [s/N] " ANSWER
[[ $ANSWER =~ ^[sSyY]$ ]] || die "cancelado, no se guardó nada."

SENT=$(tg sendMessage --data-urlencode "chat_id=$CHAT_ID" \
  --data-urlencode "text=✅ Bot vinculado a $REPO")
require_ok "$SENT"

printf '%s' "$BOT_TOKEN" | gh secret set BOT_TOKEN -R "$REPO"
printf '%s' "$CHAT_ID" | gh secret set CHAT_ID -R "$REPO"

echo; echo "Listo. Te envié un mensaje de prueba."
echo "Siguiente paso: copia templates/telegram-notify.yml a .github/workflows/ en $REPO."
