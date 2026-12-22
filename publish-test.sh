#!/usr/bin/env bash
# Публикация новой версии ТОЛЬКО в тестовый канал (для Basov).
# Stable (Настя) не трогается. В stable версия уходит только после явного
# одобрения Basov через ./publish-stable.sh --approved
#
# Использование:
#   ./publish-test.sh              # собрать игру, версия test +1, запушить
#   ./publish-test.sh --no-build   # взять готовый game/my-best-cafe.html
#   ./publish-test.sh 45           # явно задать номер версии test
source "$(dirname "$0")/channel-common.sh"

BUILD=1
VERSION=""
for arg in "$@"; do
  case "$arg" in
    --no-build) BUILD=0 ;;
    [0-9]*) VERSION="$arg" ;;
    *) echo "Неизвестный аргумент: $arg" >&2; exit 1 ;;
  esac
done

if [ "$BUILD" = "1" ]; then
  echo "Собираю игру (build.py)..."
  (cd "$ROOT/game" && python3 build.py)
fi

mkdir -p "$HOSTING/test"
MENU_VERSION="$(next_menu_version test "$ROOT/apk/assets/menu.mp4")"
cp "$ROOT/game/my-best-cafe.html" "$HOSTING/test/game.html"
cp "$ROOT/apk/assets/menu.mp4" "$HOSTING/test/menu.mp4"
cp "$HOSTING/stable/index.html" "$HOSTING/test/index.html" 2>/dev/null || true

[ -n "$VERSION" ] || VERSION=$(( $(channel_version test) + 1 ))
write_version test "$VERSION" "$MENU_VERSION"
backup_channel test "$VERSION"
commit_push "My Best Café test v$VERSION"
echo "Тестовый канал: https://dexowe.github.io/my-best-cafe/test/ (версия $VERSION)"
echo "Stable не изменён. После одобрения Basov: ./publish-stable.sh --approved"
