#!/usr/bin/env bash

# ------------------------------------
# Disable Sparkle updates for Telegram
# ------------------------------------
# 
# Workarounds:
# 
# 1. Run this script in the terminal:
#
#   $ ./002-disable-sparkle-for-telegram.sh

echo "${HOME:?}" &>/dev/null

CACHEDIR="${HOME}/Library/Caches/ru.keepcoder.Telegram"
SPARKLEDIR="${CACHEDIR}/org.sparkle-project.Sparkle"

rm -rf "${SPARKLEDIR}/PersistentDownloads"
ln -s /private/tmp "${SPARKLEDIR}/PersistentDownloads"
