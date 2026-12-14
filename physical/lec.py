#!/usr/bin/env python3
"""ORFS LEC config adapter for this combinational ALU using Yosys."""
import argparse
import subprocess
from pathlib import Path
import yaml

parser = argparse.ArgumentParser()
parser.add_argument("--config", required=True)
args = parser.parse_args()
cfg = yaml.safe_load(Path(args.config).read_text())
gold, gate = cfg["input_paths"]
lib, = cfg["liberty_files"]
if cfg["format"] != "verilog":
    raise ValueError("Expected structural Verilog")
script = []
for name, src in [("gold", gold), ("gate", gate)]:
    script.extend([
        f'read_liberty -ignore_miss_func "{lib}"',
        f'read_verilog "{src}"',
        'hierarchy -check -top alu', 'proc', 'flatten', 'opt_clean',
        'check -assert', f'rename alu {name}', f'design -stash {name}'
    ])
script.extend(['design -copy-from gold gold', 'design -copy-from gate gate',
               'miter -equiv -flatten gold gate miter', 'hierarchy -top miter',
               'opt', 'sat -verify -prove trigger 0 -show-inputs -show-outputs'])
with open(cfg["log_file"], "w") as log:
    subprocess.run(["yosys", "-p", "; ".join(script)], stdout=log,
                   stderr=subprocess.STDOUT, check=True)
