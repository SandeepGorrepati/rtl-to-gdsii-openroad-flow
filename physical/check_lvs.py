"""Check named top net correspondence in KLayout 0.30.7 text LVS database."""
import re
import sys
from pathlib import Path

db = Path(sys.argv[1]).read_text()
def section(name):
    return db.split("\n X(" + name + "\n", 1)[1].split("\n )", 1)[0]

def names(name):
    return {i: s.strip("'").upper() for i, s in
            re.findall(r"^  N\((\d+) I\(([^)]+)\)", section(name), re.M)}

layout, reference = names("alu"), names("ALU")
pairs = re.findall(r"^   N\((\d+) (\d+) 1\)", section("alu ALU 1"), re.M)
expected = {"VDD", "VSS"} | {f"{bus}[{i}]" for bus, n in
                              [("A",32), ("B",32), ("OP",3), ("Y",32)] for i in range(n)}
same = {layout[i] for i,j in pairs if i in layout and layout[i] == reference.get(j)}
if not expected <= same or "M(E B(" in db:
    sys.exit(f"LVS failed or top nets not matched by name: {sorted(expected - same)}")
print("All 101 named terminal nets matched, including VDD and VSS")
