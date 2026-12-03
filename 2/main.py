import sys
from compushady import HEAP_DEFAULT, HEAP_READBACK, HEAP_UPLOAD, Compute, Buffer
from compushady.shaders import glsl
import numpy as np
from numpy._core.numeric import dtype

calc_shader = glsl.compile(open("calculate.glsl").read(), entry_point="main")
sum_shader = glsl.compile(open("sum.glsl").read(), entry_point="main")
sort_shader = glsl.compile(open("sort.glsl").read(), entry_point="main")
input_raw = open("input.txt").read()
input = [ord(c) for c in input_raw]
input = input[:-1]
input_len = len(input)

uint_size = np.dtype(np.uint32).itemsize;

input_buff = Buffer(input_len * uint_size, HEAP_DEFAULT, stride=uint_size)
input_staging = Buffer(input_len * uint_size, HEAP_UPLOAD)
input_staging.upload(np.array(input, dtype=np.uint32))
input_staging.copy_to(input_buff)

params_buff = Buffer(16, HEAP_DEFAULT)
params_staging = Buffer(16, HEAP_UPLOAD)

dispatch_count = int(np.ceil(input_len / 64))
print(input_len)
for i in range(input_len):
    params_staging.upload(np.array([input_len, i & 1, 0, 0], dtype=np.uint32))
    params_staging.copy_to(params_buff)
    
    sort_compute = Compute(sort_shader, srv=[params_buff], uav=[input_buff])
    sort_compute.dispatch(dispatch_count, 1, 1)

sort_readback = Buffer(input_len * uint_size, HEAP_READBACK, stride=uint_size)
input_buff.copy_to(sort_readback)
data = sort_readback.readback()
assert data is not None
sort_result = np.frombuffer(data, dtype=np.uint32)
print(sort_result)

calc_readback = Buffer(4 * uint_size, HEAP_READBACK, stride=uint_size)
calc_output_buff = Buffer(4 * uint_size, HEAP_DEFAULT, stride=uint_size)

sum_readback = Buffer(16, HEAP_READBACK, stride=uint_size)
sum_output_buff = Buffer(16, HEAP_DEFAULT, stride=uint_size)

calc_compute = Compute(calc_shader, srv=[params_buff, input_buff], uav=[calc_output_buff])
calc_compute.dispatch(1, 1, 1)
calc_output_buff.copy_to(calc_readback)
data = calc_readback.readback()
assert data is not None
calc_result = np.frombuffer(data, dtype=np.uint32)
print(calc_result)

sum_compute = Compute(sum_shader, srv=[calc_output_buff], uav=[sum_output_buff])
sum_compute.dispatch(1, 1, 1)
sum_output_buff.copy_to(sum_readback)
data = sum_readback.readback()
assert data is not None
sum_result = np.frombuffer(data, dtype=np.uint32)
print(sum_result)
