# telegram-github-deploy-notify

Avisos de despliegue de GitHub Actions en Telegram: en un chat privado, un grupo o un canal.

<p align="center">
  <img src="docs/images/telegram-chat.png" width="48%" alt="Chat de Telegram en un iPhone con dos avisos del bot: un despliegue fallido y otro correcto, cada uno con repositorio, rama, autor, commit y enlace a la ejecución">
  <img src="docs/images/telegram-notification.gif" width="48%" alt="Animación: el aviso llega a la pantalla de bloqueo del iPhone, se abre el chat de Telegram y entra un segundo mensaje">
</p>

<p align="center">
  <img src="docs/images/deploy-flow.gif" width="97%" alt="Animación del recorrido: git push, GitHub, GitHub Actions, tu bot y tu iPhone">
</p>

<p align="center"><sub>Simulación con datos de ejemplo.</sub></p>

El icono es ✅ si el despliegue termina bien y ❌ si falla o se cancela.

> [!IMPORTANT]
> Este repositorio no incluye ningún bot compartido. Cada persona crea el suyo con [@BotFather](https://t.me/BotFather) y guarda su token en sus propios repositorios.

**¿Usas un agente de IA?** Dale el texto de [prompt.md](prompt.md) y te guiará paso a paso.

## Requisitos

- Una cuenta de Telegram
- Permiso para administrar los secretos del repositorio de destino
- `bash`, `curl`, [`jq`](https://jqlang.org) y [GitHub CLI](https://cli.github.com) con sesión iniciada (`gh auth login`)

## Inicio rápido

### 1. Crea tu bot

1. Abre [@BotFather](https://t.me/BotFather) y envía `/newbot`.
2. Elige un nombre y un username que termine en `bot`.
3. Copia el token. **No lo compartas ni lo subas a un repositorio.**

### 2. Vincula el chat

```bash
git clone https://github.com/Alfonzzoj/telegram-github-deploy-notify.git
cd telegram-github-deploy-notify
./setup.sh -r OWNER/REPO -t private
```

El script te da un enlace, detecta el chat ID, envía un mensaje de prueba y guarda los secretos `BOT_TOKEN` y `CHAT_ID`. No tienes que copiar ningún ID.

| Destino | Opción | Qué haces tú |
| --- | --- | --- |
| Chat privado | `-t private` | Abrir el enlace y pulsar **Iniciar** |
| Grupo | `-t group` | Abrir el enlace y elegir el grupo |
| Canal | `-t channel` | Añadir el bot como administrador y publicar el código que muestra el script |

### 3. Añade el workflow

Desde la raíz del repositorio de destino:

```bash
mkdir -p .github/workflows
cp /ruta/a/telegram-github-deploy-notify/templates/telegram-notify.yml .github/workflows/
```

Sustituye el paso `Deploy` por tu despliegue y sube el cambio. Se ejecuta con cada push a `main` y también a mano desde **Actions → Telegram notify → Run workflow**.

**¿Ya tienes un workflow de despliegue?** Copia solo el paso `Notificar a Telegram` al final de ese job y dale el permiso `contents: read`.

## Más información

- [Prompt para agentes de IA](prompt.md)
- [Configuración manual](docs/manual.md): sin el script
- [Personalización](docs/personalizacion.md): imagen del bot, mensaje, rama y destino
- [Solución de problemas](docs/problemas.md)

## Seguridad

- El token y el chat ID solo se guardan como secretos de GitHub.
- El script lee el token sin mostrarlo y no lo escribe en disco.
- Si el envío falla, el log muestra solo el motivo, nunca la respuesta completa.
- Si el token se filtra, revócalo en @BotFather con `/revoke` y ejecuta `setup.sh` otra vez.

## Licencia

[MIT](LICENSE)
