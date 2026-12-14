#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
export WORK_HOME=$(realpath -m "${WORK_HOME:-$here/../build/physical}")
export QT_QPA_PLATFORM=offscreen
make -C "${ORFS_FLOW:-$HOME/OpenROAD-flow-scripts/flow}" \
    DESIGN_CONFIG="$here/config.mk" WORK_HOME="${WORK_HOME:-$here/../build/physical}" \
    OPENROAD_EXE="$(command -v openroad)" YOSYS_EXE="$(command -v yosys)" \
    LEC_CHECK=1 KEPLER_FORMAL_EXE="$here/lec.py" \
    KLAYOUT_CMD="$(command -v klayout)" NUM_CORES=2 "${@:-all}"
