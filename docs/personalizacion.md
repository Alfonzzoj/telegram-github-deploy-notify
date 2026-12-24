# Personalización

## Imagen del bot

1. Abre [@BotFather](https://t.me/BotFather) y envía `/setuserpic`.
2. Elige tu bot.
3. Envía la imagen como foto, no como archivo. Mejor cuadrada, porque Telegram la recorta en círculo.

Si quieres usar el logo de GitHub, consulta antes sus [normas de uso](https://github.com/logos).

## Mensaje

Edita la línea `printf -v TEXT` del workflow. Admite el [HTML de Telegram](https://core.telegram.org/bots/api#html-style). Pasa por `escape` cualquier valor nuevo que no controles, como títulos o nombres de rama.

## Rama

```yaml
on:
  push:
    branches: [main, staging]
```

## Avisar solo si falla

En el paso `Notificar a Telegram`, cambia `if: always()` por:

```yaml
if: failure()
```

## Cambiar de chat

Ejecuta `setup.sh` otra vez con otro `-t`. Reemplaza los secretos anteriores.
