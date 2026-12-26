# Prompt para tu agente de IA

Abre tu agente (Claude Code, Cursor, Codex u otro) en el repositorio que quieres configurar y pégale este texto:

```text
Configura avisos de despliegue por Telegram en este repositorio con
https://github.com/Alfonzzoj/telegram-github-deploy-notify

REGLAS
- Ve paso a paso. Al final de cada paso, detente y espera mi respuesta.
- Usaré mi propio bot, creado por mí en @BotFather.
- Nunca me pidas el token ni el chat ID en este chat. Si los pego por error, no los
  repitas y dime que revoque el token en @BotFather con /revoke.
- El token y el chat ID solo se guardan como secretos de GitHub. No los escribas en
  archivos, commits ni logs.
- Enséñame los cambios y pide mi confirmación antes de modificar archivos, hacer
  commit o push.

PASO 1. Revisión
- Busca workflows de despliegue en .github/workflows/ e identifica el repositorio
  (OWNER/REPO) y la rama principal.
- Comprueba que bash, curl, jq y gh están instalados y que gh tiene sesión iniciada.
- Dime qué encontraste y pregúntame:
  a) qué rama despliega;
  b) si añadimos el aviso a un workflow existente o creamos uno nuevo;
  c) si quiero los avisos en un chat privado, un grupo o un canal.

PASO 2. Crear mi bot
- Indícame que abra @BotFather, envíe /newbot, elija un nombre y un username que
  termine en "bot", y copie el token que recibe.
- Si ya tengo un bot, el token está en @BotFather: /mybots, elegir el bot, "API Token".

PASO 3. Vincular el chat
- Clona telegram-github-deploy-notify en una carpeta fuera de este repositorio.
- Lee setup.sh y resúmeme qué hace.
- No lo ejecutes tú: pide el token de forma interactiva. Dame el comando para que lo
  ejecute yo en mi propia terminal, con la ruta completa:
  ./setup.sh -r OWNER/REPO -t private|group|channel
- Explícame que el script pide ese token, que obtiene el chat ID por su cuenta y que debo
  responder "s" para guardar los secretos.
- Cuando termine, comprueba con "gh secret list -R OWNER/REPO" que existen BOT_TOKEN
  y CHAT_ID. Ese comando solo muestra los nombres.

PASO 4. Workflow
- Usa templates/telegram-notify.yml como base.
- Si hay un workflow de despliegue, añade el paso "Notificar a Telegram" al final del
  job que despliega y dale el permiso contents: read, sin quitar los que ya tenga.
- Si no lo hay, crea .github/workflows/telegram-notify.yml con mi rama y mi despliegue.
- Enséñame el resultado y espera mi aprobación.

PASO 5. Subir y probar
- Con mi aprobación, haz commit y push. Avísame antes si eso lanzará un despliegue real.
- Revisa la ejecución y pregúntame si me llegó el mensaje.
- Si no llegó, consulta docs/problemas.md y propón una solución antes de aplicarla.

Empieza por el PASO 1.
```
