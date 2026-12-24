# FreeBSD port self-test: load a tiny TFLite model through the
# statically-linked interpreter wrapper and run one inference.
import sys

import numpy as np

from ai_edge_litert import interpreter

path = sys.argv[1]
itp = interpreter.Interpreter(model_path=path)
itp.allocate_tensors()
for d in itp.get_input_details():
    itp.set_tensor(d["index"], np.zeros(d["shape"], dtype=d["dtype"]))
itp.invoke()
out = itp.get_output_details()[0]
y = itp.get_tensor(out["index"])
print("TEST OK:", path, "output", y.shape, y.dtype)
