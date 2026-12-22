#!/usr/bin/env bash
# Внутренний откат канала к резервной копии. Вызывается через
# rollback-test.sh / rollback-stable.sh.
#
# Откат публикуется под НОВЫМ номером версии (текущая +1) со старым
# содержимым: иначе телефоны, уже скачавшие сломанную версию, не увидят
# обновление и останутся на ней.
source "$(dirname "$0")/channel-common.sh"

CHANNEL="$1"; shift
TARGET=""
APPROVED=0
for arg in "$@"; do
  case "$arg" in
    --approved) APPROVED=1 ;;
    [0-9]*) TARGET="$arg" ;;
    *) echo "Неизвестный аргумент: $arg" >&2; exit 1 ;;
  esac
done

if [ "$CHANNEL" = "stable" ] && [ "$APPROVED" != "1" ]; then
  echo "СТОП: откат stable — только после явного одобрения Basov." >&2
  echo "Если Basov одобрил откат, запусти: ./rollback-stable.sh --approved [версия]" >&2
  exit 1
fi

CURRENT="$(channel_version "$CHANNEL")"
if [ -z "$TARGET" ]; then
  # Последняя резервная копия старше текущей версии.
  TARGET="$(ls "$HOSTING/backups/$CHANNEL" 2>/dev/null | sed -n 's/^v\([0-9]*\)$/\1/p' \
    | awk -v cur="$CURRENT" '$1 < cur' | sort -n | tail -1)"
fi
if [ -z "$TARGET" ] || [ ! -f "$HOSTING/backups/$CHANNEL/v$TARGET/game.html" ]; then
  echo "Нет резервной копии backups/$CHANNEL/v$TARGET для отката." >&2
  ls "$HOSTING/backups/$CHANNEL" 2>/dev/null >&2 || true
  exit 1
fi

MENU_VERSION="$(next_menu_version "$CHANNEL" "$HOSTING/backups/$CHANNEL/v$TARGET/menu.mp4")"
cp "$HOSTING/backups/$CHANNEL/v$TARGET/game.html" "$HOSTING/$CHANNEL/game.html"
cp "$HOSTING/backups/$CHANNEL/v$TARGET/menu.mp4" "$HOSTING/$CHANNEL/menu.mp4"

VERSION=$(( CURRENT + 1 ))
write_version "$CHANNEL" "$VERSION" "$MENU_VERSION"
backup_channel "$CHANNEL" "$VERSION"
commit_push "My Best Café $CHANNEL rollback to v$TARGET content as v$VERSION"
echo "Канал $CHANNEL откачен к содержимому v$TARGET, опубликовано как версия $VERSION."
