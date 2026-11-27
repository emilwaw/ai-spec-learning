#!/usr/bin/env bash
# Commands the hooks run. Leave empty until the stack is chosen; empty means "skip".
# Examples: TEST_CMD="pnpm test --silent"  FORMAT_CMD="npx prettier --write"
#           TEST_CMD="pytest -q"           FORMAT_CMD="ruff format"
TEST_CMD="npm test --silent"
FORMAT_CMD="npx --no-install prettier --write --ignore-unknown"   # receives the edited file path as its last argument
