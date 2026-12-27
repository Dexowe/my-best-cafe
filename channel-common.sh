# Общие функции публикации My Best Café. Подключается скриптами каналов.
# Каналы: test (Basov) и stable (Настя).
# ПРАВИЛО: новые версии публикуются ТОЛЬКО в test. В stable — только после
# явного одобрения Basov (publish-stable.sh требует флаг --approved).
set -euo pipefail

HOSTING="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HOSTING/.." && pwd)"
REPO_URL="git@github.com:Dexowe/my-best-cafe.git"
# Deploy key с write-доступом только к этому репозиторию. Ключ лежит в
# hosting/.ssh/ и в git не попадает (.gitignore).
# Прямой SSH наружу закрыт, идём через HTTP CONNECT прокси (proxy-connect.py
# читает https_proxy из окружения; без прокси соединяется напрямую).
export GIT_SSH_COMMAND="ssh -i \"$HOSTING/.ssh/github_mybestcafe\" -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o ProxyCommand=\"$HOSTING/proxy-connect.py %h %p\""

json_field() { # file field default
  python3 - "$1" "$2" "$3" <<'PY'
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
try:
    print(json.loads(p.read_text()).get(sys.argv[2], sys.argv[3]))
except Exception:
    print(sys.argv[3])
PY
}

channel_version() { json_field "$HOSTING/$1/version.json" version 0; }
channel_menu_version() { json_field "$HOSTING/$1/version.json" menuVersion 1; }

write_version() { # channel version menuVersion [sourceTestVersion]
  python3 - "$HOSTING" "$1" "$2" "$3" "${4:-}" <<'PY'
import hashlib, json, sys
from pathlib import Path
hosting, channel = Path(sys.argv[1]), sys.argv[2]
d = hosting / channel
def sha(name):
    return hashlib.sha256((d / name).read_bytes()).hexdigest()
out = {
    "channel": channel,
    "version": int(sys.argv[3]),
    "game": "game.html",
    "sha256": sha("game.html"),
    "size": (d / "game.html").stat().st_size,
    "menuVersion": int(sys.argv[4]),
    "menu": "menu.mp4",
    "menuSha256": sha("menu.mp4"),
    "menuSize": (d / "menu.mp4").stat().st_size,
}
if sys.argv[5]:
    out["sourceTestVersion"] = int(sys.argv[5])
(d / "version.json").write_text(json.dumps(out, ensure_ascii=False) + "\n")
print(f"{channel}/version.json: версия {out['version']}, menuVersion {out['menuVersion']}")
PY
}

backup_channel() { # channel version
  local dest="$HOSTING/backups/$1/v$2"
  mkdir -p "$dest"
  cp "$HOSTING/$1/game.html" "$HOSTING/$1/menu.mp4" "$HOSTING/$1/version.json" "$dest/"
  echo "Резервная копия: backups/$1/v$2/"
}

# Меню-версия для канала после замены menu.mp4: поднять, только если файл изменился.
next_menu_version() { # channel newMenuFile
  local cur_hash new_hash
  cur_hash="$(json_field "$HOSTING/$1/version.json" menuSha256 "")"
  new_hash="$(sha256sum "$2" | awk '{print $1}')"
  if [ -n "$cur_hash" ] && [ "$cur_hash" != "$new_hash" ]; then
    echo $(( $(channel_menu_version "$1") + 1 ))
  else
    channel_menu_version "$1"
  fi
}

commit_push() { # message
  cd "$HOSTING"
  if [ "${HOSTING_NO_PUSH:-0}" = "1" ]; then
    echo "HOSTING_NO_PUSH=1: коммит и пуш пропущены (локальный тест)."
    return
  fi
  if [ ! -d .git ]; then
    git init -b main
    git remote add origin "$REPO_URL"
  fi
  git add .gitignore index.html proxy-connect.py README.md channel-common.sh publish.sh \
    publish-test.sh publish-stable.sh rollback-test.sh rollback-stable.sh rollback-channel.sh \
    test stable backups
  git -c user.name="My Best Café" -c user.email="publish@mybestcafe.local" \
    commit -m "$1" || echo "Изменений нет, коммит пропущен."
  git push -u origin main
  echo "Опубликовано: https://dexowe.github.io/my-best-cafe/ (Pages обновляется 1-10 минут)"
}
