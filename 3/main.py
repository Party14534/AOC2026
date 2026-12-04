import sys
from compushady import HEAP_DEFAULT, HEAP_READBACK, HEAP_UPLOAD, Compute, Buffer
from compushady.shaders import glsl
import numpy as np
from numpy._core.numeric import dtype

width_height_shader = glsl.compile(open("width_height.glsl").read(), entry_point="main")
calc_shader = glsl.compile(open("calculate.glsl").read(), entry_point="main")
sum_shader = glsl.compile(open("sum.glsl").read(), entry_point="main")
input_raw = open("input.txt").read()
input = [ord(c) for c in input_raw]
input_len = len(input)

uint_size = np.dtype(np.uint32).itemsize;

dispatch_count = int(np.ceil(input_len / 64))

input_buff = Buffer(input_len * uint_size, HEAP_DEFAULT, stride=uint_size)
input_staging = Buffer(input_len * uint_size, HEAP_UPLOAD)
input_staging.upload(np.array(input, dtype=np.uint32))
input_staging.copy_to(input_buff)

# WIDTH HEIGHT SHADER
params_buff = Buffer(16, HEAP_DEFAULT)
params_staging = Buffer(16, HEAP_UPLOAD)
params_staging.upload(np.array([input_len, 0, 0, 0], dtype=np.uint32))
params_staging.copy_to(params_buff)

width_output_readback = Buffer(16, HEAP_READBACK, stride=uint_size)
width_output_buff = Buffer(16, HEAP_DEFAULT, stride=uint_size)

width_compute = Compute(width_height_shader, srv=[params_buff, input_buff], uav=[width_output_buff])
width_compute.dispatch(1, 1, 1)

width_output_buff.copy_to(width_output_readback)
data = width_output_readback.readback()
assert data is not None
width_result = np.frombuffer(data, dtype=np.uint32)
print(width_result[0], width_result[1])

# CALCULATE SHADER
output_buff = Buffer(input_len * uint_size, HEAP_DEFAULT, stride=uint_size)
output_readback = Buffer(input_len * uint_size, HEAP_READBACK, stride=uint_size)

calc_compute = Compute(calc_shader, srv=[width_output_buff, input_buff], uav=[output_buff])
calc_compute.dispatch(dispatch_count, 1, 1)

output_buff.copy_to(output_readback)
data = output_readback.readback()
assert data is not None
calc_result = np.frombuffer(data, dtype=np.uint32)
print(calc_result)

# SUM SHADER
sum_output_buff = Buffer(16, HEAP_DEFAULT, stride=uint_size)
sum_readback = Buffer(16, HEAP_READBACK, stride=uint_size)

sum_compute = Compute(sum_shader, srv=[params_buff, output_buff], uav=[sum_output_buff])
sum_compute.dispatch(1, 1, 1)

sum_output_buff.copy_to(sum_readback)
data = sum_readback.readback()
assert data is not None
sum_result = np.frombuffer(data, dtype=np.uint32)
print(sum_result[0])
