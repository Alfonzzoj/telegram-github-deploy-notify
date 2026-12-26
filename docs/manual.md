# Configuración manual

Pasos para configurar los avisos sin `setup.sh`. Necesitas el [token de tu bot](../README.md#1-crea-tu-bot): en [@BotFather](https://t.me/BotFather), envía `/mybots`, elige el bot y pulsa **API Token**.

## 1. Prepara el chat

- **Privado:** abre tu bot, pulsa **Iniciar** y envíale un mensaje.
- **Grupo:** añade el bot y escribe `/start@username_de_tu_bot`.
- **Canal:** añade el bot como administrador con permiso para publicar y publica un mensaje.

## 2. Obtén el chat ID

Ejecuta esto en `bash` y pega el token del bot cuando lo pida:

```bash
read -rsp "Token: " T; echo
printf 'url = "https://api.telegram.org/bot%s/getUpdates"\n' "$T" | curl -sS -K - |
  jq '.result[] | (.message // .channel_post // empty) | .chat | {id, type, title, first_name}'
unset T
```

El ID de un chat privado es positivo. El de un grupo o canal es negativo, y el signo `-` forma parte del ID.

## 3. Guarda los secretos

El primer comando pide el token y el segundo, el chat ID:

```bash
gh secret set BOT_TOKEN -R OWNER/REPO
gh secret set CHAT_ID -R OWNER/REPO
```

También puedes hacerlo en la web: **Settings → Secrets and variables → Actions → New repository secret**.

Después, [añade el workflow](../README.md#3-añade-el-workflow).
