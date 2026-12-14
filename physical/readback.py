"""Run inside KLayout with -b -r readback.py -rd gds=..."""
import pya

layout = pya.Layout()
layout.read(gds)
top = layout.top_cell()
if top is None or top.name != "alu" or top.bbox().empty():
    raise RuntimeError("Missing or empty ALU layout")
empty = [cell.name for cell in layout.each_cell() if cell.is_empty()]
if empty:
    raise RuntimeError("Empty cells: " + str(empty))
print("GDS top=%s cells=%d instances=%d dbu_um=%g bbox_um=%s" %
      (top.name, layout.cells(), sum(1 for _ in top.each_inst()),
       layout.dbu, top.dbbox()))
for layer in (68, 69, 70, 71, 72):
    idx = layout.find_layer(layer, 20)
    if idx is None or top.shapes(idx).is_empty():
        raise RuntimeError("Missing top metal geometry on %d/20" % layer)
    print("layer %d/20 shapes=%d" % (layer, top.shapes(idx).size()))
print("Layout readback passed")
