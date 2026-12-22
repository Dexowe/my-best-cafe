# My Best Café — хостинг обновлений, два канала

GitHub Pages: https://dexowe.github.io/my-best-cafe/
Репозиторий: https://github.com/Dexowe/my-best-cafe (публичный, иначе Pages на бесплатном тарифе не работает)

## Каналы

| Канал | Адрес | Приложение | Кто |
|---|---|---|---|
| test | https://dexowe.github.io/my-best-cafe/test/ | `com.mybestcafe.test`, «My Best Café (тест)» | Basov, проверка |
| stable | https://dexowe.github.io/my-best-cafe/stable/ | `com.mybestcafe.game`, «My Best Café» | Настя |

Оба приложения могут стоять на одном телефоне: пакеты разные, сейвы и
скачанные обновления у каждого свои и не мешают друг другу.
Корень сайта — редирект на stable.

В каждом канале: `game.html` (игра одним файлом, ~11 МБ), `menu.mp4`
(видео меню), `version.json` (версия + SHA-256, приложение сверяется при
запуске), `index.html` (редирект для браузера).

## ПРАВИЛО РАБОТЫ

**Новые версии публикуются ТОЛЬКО в test.** Basov проверяет обновление в
тестовом приложении. **В stable версия уходит только после явного
одобрения Basov** — `publish-stable.sh` без флага `--approved` ничего не
делает. То же для отката stable.

## Команды

```
./publish-test.sh               # собрать игру, версия test +1, запушить
./publish-test.sh --no-build    # без пересборки
./publish-stable.sh --approved  # одобренный test -> stable, версия stable +1
./rollback-test.sh [версия]     # откат test к резервной копии
./rollback-stable.sh --approved [версия]  # откат stable (после одобрения)
```

## Резервные копии и откат

Каждая опубликованная версия сохраняется в `backups/<channel>/vNN/`
(game.html, menu.mp4, version.json), плюс вся история в git.
Откат публикует старое содержимое под новым номером версии (текущая +1),
иначе телефоны, уже скачавшие сломанную версию, обновление не увидят.
Прогресс хранится в телефоне и при обновлении/откате не трогается.

## Доступ для публикации

SSH deploy key с write-доступом только к репозиторию
`Dexowe/my-best-cafe`. Ключ: `hosting/.ssh/github_mybestcafe`, в git не
попадает (.gitignore). Скрипты пушат через него сами.
`HOSTING_NO_PUSH=1` — локальный режим без коммита и пуша (для тестов).
