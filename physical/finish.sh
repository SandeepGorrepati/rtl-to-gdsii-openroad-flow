#!/usr/bin/env bash
# Run only after run.sh all completed for the same WORK_HOME.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
export WORK_HOME="$(realpath "${WORK_HOME:-$here/../build/physical}")"
export QT_QPA_PLATFORM=offscreen
base=sky130hd/alu/base
res=$WORK_HOME/results/$base
obj=$WORK_HOME/objects/$base
logs=$WORK_HOME/logs/$base
reports=$WORK_HOME/reports/$base
platform=${ORFS_FLOW:-$HOME/OpenROAD-flow-scripts/flow}/platforms/sky130hd
"$here/run.sh" "$obj/6_final_concat.cdl"
klayout -b -rd source_gds="$res/6_final.gds" -rd output_gds="$res/alu.gds" -r "$here/pins.py"
"$here/verify.sh"
klayout -b -rd in_gds="$res/alu.gds" -rd report_file="$reports/alu.lyrdb" \
    -r "$platform/drc/sky130hd.lydrc" >"$logs/alu-drc.log" 2>&1
python3 - "$reports/alu.lyrdb" <<'PY'
import sys, xml.etree.ElementTree as ET
root = ET.parse(sys.argv[1]).getroot()
if root.find("items") is None or root.find("categories/category") is None:
    sys.exit("Incomplete DRC report")
count = len(root.findall(".//item"))
print("KLayout DRC markers:", count)
if count:
    sys.exit(1)
PY
# Translate CDL syntax for KLayout. Keep every subcircuit and connection.
sed -E '/^[Xx]/s@ / (sky130_[^ ]+) *$@ \1@; /^[rR]/s/ short$/ 0/' \
    "$obj/6_final_concat.cdl" >"$obj/normalized.cdl"
# Local copy only. Include physical P taps in substrate and simplify both sides.
sed -e 's/report(\$report_file)/report_lvs($report_file)/' \
    -e '/^PTAP =/a SUB = SUB + PTAP' -e 's/^#schematic.simplify/schematic.simplify/' \
    "$platform/lvs/sky130hd.lylvs" >"$obj/alu.lylvs"
klayout -b -rd in_gds="$res/alu.gds" -rd cdl_file="$obj/normalized.cdl" \
    -rd target_netlist="$res/extracted.cir" -rd report_file="$res/compare.lvsdb" \
    -r "$obj/alu.lylvs" >"$logs/alu-lvs.log" 2>&1
grep -F 'Congratulations! Netlists match.' "$logs/alu-lvs.log"
python3 "$here/check_lvs.py" "$res/compare.lvsdb"
sha256sum "$res/alu.gds"
