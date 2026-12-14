"""Materialize top-level DEF pin rectangles on Sky130 drawing layers."""
import pya

layout = pya.Layout()
layout.read(source_gds)
top = layout.top_cell()
if top.name != "alu":
    raise ValueError("Unexpected top")
count = 0
for layer in (69, 70):
    pins = top.shapes(layout.find_layer(layer, 16))
    routing = top.shapes(layout.find_layer(layer, 20))
    for pin in pins.each():
        if not pin.is_box():
            raise ValueError("Expected rectangular DEF pins")
        routing.insert(pin.box)
        count += 1
if count != 99:
    raise ValueError("Expected 99 signal pins, got %d" % count)
layout.write(output_gds)
print("Materialized %d signal pin rectangles" % count)
