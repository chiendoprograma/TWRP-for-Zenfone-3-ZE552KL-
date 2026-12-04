# TWRP para Asus Zenfone 3 (ZE552KL / Z012D)

Device tree + workflow do GitHub Actions para compilar um TWRP novo na nuvem.

## Como usar

1. Crie um repositorio no GitHub e suba tudo isto.
2. Coloque o `recovery.img` original (extraido do aparelho, 32 MB) em `stock/recovery.img`
   e faca commit. O workflow extrai kernel, cmdline e offsets dele sozinho.
3. Aba **Actions** > **Build TWRP (ZE552KL / Z012D)** > **Run workflow**.
   Branch padrao: `twrp-12.1`. Se nao bootar, rode de novo com `twrp-11` ou `twrp-9.0`.
4. Ao final (1h30 a 3h) baixe o `recovery.img` em **Artifacts**.

## Extrair o recovery atual (dentro do TWRP)

    adb shell dd if=/dev/block/bootdevice/by-name/recovery of=/sdcard/recovery.img
    adb pull /sdcard/recovery.img

## Testar sem gravar

    adb reboot bootloader
    fastboot boot recovery.img

Se funcionar, grave com `fastboot flash recovery recovery.img`.

## Pontos nao verificados

- `TW_BRIGHTNESS_PATH`, `TW_INPUT_BLACKLIST` e as flags de criptografia sao valores
  comuns do msm8953; se o brilho ou o /data nao funcionarem, ajuste em `BoardConfig.mk`.
