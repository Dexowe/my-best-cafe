#!/usr/bin/env bash
# Откат тестового канала к предыдущей резервной копии.
# Использование: ./rollback-test.sh [номер версии из backups/test/]
exec "$(dirname "$0")/rollback-channel.sh" test "$@"
