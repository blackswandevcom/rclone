#!/bin/sh
# The daemon runs per user. Each user enables it once with:
#   systemctl --user enable --now bsrcloned.service
echo "bsrclone installed. Enable the sync daemon for your user with:"
echo "  systemctl --user enable --now bsrcloned.service"
exit 0
