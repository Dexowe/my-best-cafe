#!/usr/bin/env bash
# Откат стабильного канала (Настя) к предыдущей резервной копии.
# Только после явного одобрения Basov: ./rollback-stable.sh --approved [версия]
exec "$(dirname "$0")/rollback-channel.sh" stable "$@"
