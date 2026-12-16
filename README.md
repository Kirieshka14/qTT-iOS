# qTT for iOS (`v0.6.0`)

Порт модификации **qTT** для TikTok на iOS (1-в-1 по структуре экранов и функций с Android qTT 0.6.0).

## Особенности сборки
- **Self-contained `qTT.dylib`**: компилируется через Theos с `LOGOS_DEFAULT_GENERATOR = internal` (чистый ObjC runtime, **без зависимости** от CydiaSubstrate / ElleKit) + встроенный `fishhook`.
- **Работает без джейлбрейка** (инжект в расшифрованный `.ipa` для TrollStore / AltStore / SideStore / ESign / Feather) и **с джейлбрейком** (rootless / rootful `.deb`).
- **SwiftUI UI (iOS 16.0+)**: фирменный `LavaHeader`, плитки 2×2 (Регион, Лента, Внешний вид, Автопродление), Режим призрака, Удалённые сообщения, Бейджи (`badges.json`), Фейк-статистика, Прыгающие персонажи (Тето и багет).
- **Диагностика AWE\*-классов**: встроенный дампер ObjC-классов и селекторов TikTok прямо в настройках мода.

## Как открыть настройки мода
1. **Профиль → ☰ → Настройки и конфиденциальность → кнопка ноты `♪` вверху справа**.
2. **Тап тремя пальцами** в любом месте экрана TikTok.
3. **Зажать иконку приложения** на рабочем столе iOS → **Настройки мода**.

## AltStore / SideStore / ESign / Feather источник
```
https://raw.githubusercontent.com/Kirieshka14/qTT-iOS/main/repo.json
```
