# Сборка Android

## GitHub Actions
1. Создать репозиторий.
2. Загрузить всё содержимое проекта.
3. Открыть Actions.
4. Выбрать `Build Android`.
5. `Run workflow`.
6. После зелёной сборки скачать artifact `derzhava-android-debug`.

## Локальная сборка
Для desktop-сборки Godot рекомендует OpenJDK 17 и Android SDK. Точные требования зависят от версии Godot; см. официальную документацию.

Для Google Play нужен подписанный release AAB, а не debug APK.
