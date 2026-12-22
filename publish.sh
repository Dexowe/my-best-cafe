#!/usr/bin/env bash
# УСТАРЕЛО: публикация одним каналом больше не используется.
# Новые версии публикуются только в тестовый канал:
#   ./publish-test.sh
# В стабильный канал (Настя) — только после явного одобрения Basov:
#   ./publish-stable.sh --approved
echo "publish.sh больше не публикует. Используй ./publish-test.sh" >&2
echo "Stable (Настя) — только после одобрения Basov: ./publish-stable.sh --approved" >&2
exit 1
