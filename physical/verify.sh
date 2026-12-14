#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=${WORK_HOME:-$here/../build/physical}
base=sky130hd/alu/base
res=$root/results/$base
logs=$root/logs/$base
reports=$root/reports/$base
for ext in v gds def spef odb sdc; do test -s "$res/6_final.$ext"; done
export QT_QPA_PLATFORM=offscreen
klayout -b -r "$here/readback.py" -rd "gds=$res/alu.gds" | tee "$logs/readback.log"
grep -q 'Layout readback passed' "$logs/readback.log"
python3 - "$here" "$root" "$base" <<'PY'
from pathlib import Path
import sys, yaml
here, root, base = map(Path, sys.argv[1:])
obj = root/'objects'/base
cfg = yaml.safe_load((obj/'4_rsz_lec_test.yml').read_text())
cfg['input_paths'] = [str(here.parent/'rtl/alu.v'), str(root/'results'/base/'6_final.v')]
cfg['log_file'] = str(root/'logs'/base/'rtl-final.log')
(obj/'rtl-final.yml').write_text(yaml.safe_dump(cfg))
PY
"$here/lec.py" --config "$root/objects/$base/rtl-final.yml"
grep -F 'SAT proof finished - no model found: SUCCESS!' "$logs/rtl-final.log"
grep -F 'SAT proof finished - no model found: SUCCESS!' "$logs/4_rsz_lec_check.log"
