# Solución de problemas

El motivo del error aparece en el log del paso `Notificar a Telegram`, como `Telegram error: ...`.

| Error | Causa probable | Solución |
| --- | --- | --- |
| `Unauthorized` o `Not Found` | El token es incorrecto o falta `BOT_TOKEN` | En @BotFather, envía `/mybots`, elige el bot, pulsa **API Token** y ejecuta `setup.sh` con ese token |
| `chat not found` | `CHAT_ID` es incorrecto, le falta el signo `-` o no has iniciado el bot | Ejecuta `setup.sh` |
| `chat_id is empty` | Falta `CHAT_ID` | Comprueba los nombres con `gh secret list` |
| `bot was blocked by the user` | Bloqueaste el bot | Desbloquéalo y pulsa **Iniciar** |
| `group chat was upgraded to a supergroup chat` | El grupo cambió de ID | Ejecuta `setup.sh -t group` |
| `can't use getUpdates method while webhook is active` | Otro servicio usa el bot | Crea un bot solo para los avisos |

**`setup.sh` no detecta el chat:**

- Usa el código de la ejecución actual, porque cambia cada vez.
- Comprueba que el tipo de chat coincide con `-t`.
- Comprueba que ningún otro programa esté leyendo los mensajes del bot.
