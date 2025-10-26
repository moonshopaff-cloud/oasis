#!/usr/bin/env bash
set -euo pipefail

if [ ! -f .env ]; then
  echo ">> Creating .env from template"
  cp .env.example .env
else
  echo ">> .env already exists, skipping"
fi
