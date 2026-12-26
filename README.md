# telegram-github-deploy-notify

Avisa en Telegram cuando termina un despliegue de GitHub Actions. Funciona con chats privados, grupos y canales.

<p align="center">
  <img src="docs/images/telegram-chat.png" width="48%" alt="Chat de Telegram en un iPhone con dos avisos del bot: un despliegue fallido y otro correcto, cada uno con repositorio, rama, autor, commit y enlace a la ejecución">
  <img src="docs/images/telegram-notification.gif" width="48%" alt="Animación: el aviso llega a la pantalla de bloqueo del iPhone, se abre el chat de Telegram y entra un segundo mensaje">
</p>

<p align="center">
  <img src="docs/images/deploy-flow.gif" width="97%" alt="Animación del recorrido: git push, GitHub, GitHub Actions, tu bot y tu iPhone">
</p>

<p align="center"><sub>Simulación con datos de ejemplo.</sub></p>

El mensaje lleva ✅ si el despliegue termina bien y ❌ si falla o se cancela.

Necesitas tu propio bot de Telegram; este repositorio no incluye ninguno. Si prefieres que un agente de IA te guíe, pásale [prompt.md](prompt.md).

## Requisitos

- Una cuenta de Telegram
- Permiso para administrar los secretos del repositorio de destino
- `bash`, `curl`, [`jq`](https://jqlang.org) y [GitHub CLI](https://cli.github.com) con sesión iniciada (`gh auth login`)

## Instalación

### 1. Crea tu bot

1. Abre [@BotFather](https://t.me/BotFather) y envía `/newbot`.
2. Elige un nombre y un username que termine en `bot`.
3. BotFather responde con el token, una clave parecida a `123456789:ABCdef...`. Cópialo; lo pide `setup.sh`.

Si ya tienes un bot, envía `/mybots` a @BotFather, elígelo y pulsa **API Token**.

Quien tenga el token controla el bot. No lo publiques.

### 2. Vincula el chat

```bash
git clone https://github.com/Alfonzzoj/telegram-github-deploy-notify.git
cd telegram-github-deploy-notify
./setup.sh -r OWNER/REPO -t private
```

1. Pega el token del paso 1. No se ve al pegarlo.
2. Vincula el chat según el destino:

   | Destino | Opción | Qué hacer |
   | --- | --- | --- |
   | Chat privado | `-t private` | Abrir el enlace que muestra el script y pulsar **Iniciar** |
   | Grupo | `-t group` | Abrir el enlace y elegir el grupo |
   | Canal | `-t channel` | Añadir el bot como administrador y publicar el código que muestra el script |

3. Responde `s` para guardar los secretos `BOT_TOKEN` y `CHAT_ID` en GitHub.

El script obtiene el chat ID y envía un mensaje de prueba.

### 3. Añade el workflow

Desde la raíz del repositorio de destino:

```bash
mkdir -p .github/workflows
cp /ruta/a/telegram-github-deploy-notify/templates/telegram-notify.yml .github/workflows/
```

Sustituye el paso `Deploy` por tu despliegue y sube el cambio. Se ejecuta con cada push a `main` y también a mano desde **Actions → Telegram notify → Run workflow**.

Si ya tienes un workflow de despliegue, copia solo el paso `Notificar a Telegram` al final de ese job y dale el permiso `contents: read`.

## Más información

- [Configuración manual](docs/manual.md): sin el script
- [Personalización](docs/personalizacion.md): imagen del bot, mensaje, rama y destino
- [Solución de problemas](docs/problemas.md)

## Seguridad

- El token y el chat ID se guardan como secretos de GitHub. El script no los escribe en disco.
- Si el envío falla, el log muestra el motivo del error, sin el token ni el chat ID.
- Si el token se filtra, revócalo en @BotFather con `/revoke` y ejecuta `setup.sh` otra vez.

## Licencia

[MIT](LICENSE)
