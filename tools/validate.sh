#!/bin/sh
# tools/validate.sh [builder folder]: checks every supplier of this catalog with the Own Everything builder's own validator,
# python3 <builder>/v10/work/log.py suppliers check <this folder>: the check every builder runs on each entry before using it, and the
# check a pull request passes (ci/validate.yml). It prints "catalog valid: N suppliers", or one line per problem; it exits 1 on a problem.
# Without a builder folder it fetches the two folders of the builder the validator needs (v10/work and v10/manufacturing) from
# BUILDER_REPO (default https://github.com/makermate/own_everything, the public builder) at
# BUILDER_REF (default main) into a temporary folder, and removes it afterwards. Nothing is fetched or written anywhere else.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
builder=${1:-}
if [ -z "$builder" ]; then
  git clone --quiet --depth 1 --filter=blob:none --sparse --branch "${BUILDER_REF:-main}" "${BUILDER_REPO:-https://github.com/makermate/own_everything}" "$tmp/builder"
  git -C "$tmp/builder" sparse-checkout set v10/work v10/manufacturing
  builder=$tmp/builder
fi
mkdir "$tmp/data"
BOARD_WORK_DATA="$tmp/data" BOARD_SUPPLIER_CATALOG_OFFLINE=1 python3 "$builder/v10/work/log.py" suppliers check "$here"
