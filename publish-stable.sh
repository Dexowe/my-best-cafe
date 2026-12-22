#!/usr/bin/env bash
# Публикация ОДОБРЕННОЙ тестовой версии в стабильный канал (для Насти).
#
# ПРАВИЛО: запускать только после явного одобрения Basov. Без флага
# --approved скрипт ничего не делает.
#
# Использование:
#   ./publish-stable.sh --approved   # test -> stable, версия stable +1
source "$(dirname "$0")/channel-common.sh"

APPROVED=0
for arg in "$@"; do
  case "$arg" in
    --approved) APPROVED=1 ;;
    *) echo "Неизвестный аргумент: $arg" >&2; exit 1 ;;
  esac
done

if [ "$APPROVED" != "1" ]; then
  echo "СТОП: stable обновляется только после явного одобрения Basov." >&2
  echo "Если Basov одобрил тестовую версию, запусти: ./publish-stable.sh --approved" >&2
  exit 1
fi

TEST_VERSION="$(channel_version test)"
mkdir -p "$HOSTING/stable"
MENU_VERSION="$(next_menu_version stable "$HOSTING/test/menu.mp4")"
cp "$HOSTING/test/game.html" "$HOSTING/stable/game.html"
cp "$HOSTING/test/menu.mp4" "$HOSTING/stable/menu.mp4"

VERSION=$(( $(channel_version stable) + 1 ))
write_version stable "$VERSION" "$MENU_VERSION" "$TEST_VERSION"
backup_channel stable "$VERSION"
commit_push "My Best Café stable v$VERSION (from test v$TEST_VERSION, approved)"
echo "Стабильный канал: https://dexowe.github.io/my-best-cafe/stable/ (версия $VERSION, из test v$TEST_VERSION)"
