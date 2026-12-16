#!/usr/bin/env bash
# One-time setup: python deps into the project's venv (created if missing), then a preflight. Touches nothing in third_party.
#   bash evolve/setup_env.sh            (PYTHON=python3.12 bash evolve/setup_env.sh  to choose the interpreter)
set -euo pipefail
cd "$(dirname "$0")/.."
if [ -z "${VIRTUAL_ENV:-}" ]; then
  [ -f .venv/bin/activate ] || "${PYTHON:-python3}" -m venv .venv
  # shellcheck disable=SC1091
  source .venv/bin/activate
fi
python3 -m pip install -q --upgrade pip
python3 -m pip install -r evolve/requirements.txt
command -v gcc >/dev/null || echo "WARNING: gcc not found (sudo apt install gcc)"
python3 evolve/oe_check.py --no-api
echo "next:  export OPENAI_API_KEY=<your Gemini key>;  python3 evolve/oe_check.py   (checks key + model names)"
