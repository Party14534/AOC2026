import sys
from compushady import HEAP_DEFAULT, HEAP_READBACK, HEAP_UPLOAD, Compute, Buffer
from compushady.shaders import glsl
import numpy as np
from numpy._core.numeric import dtype

sum_code = open("sum_values.glsl").read()
sum_shader = glsl.compile(sum_code, entry_point="main")
sort_code = open("sort_values.glsl").read()
sort_shader = glsl.compile(sort_code, entry_point="main")
combine_code = open("combine_values.glsl").read()
combine_shader = glsl.compile(combine_code, entry_point="main")

problem_input = open("input.txt").read()

stride = np.dtype(np.int32).itemsize
input = np.array([int(x) for x in problem_input.splitlines()], dtype=np.uint32)
print(len(input))

params_staging = Buffer(16, HEAP_UPLOAD)
params_buff = Buffer(16, HEAP_DEFAULT)
params_staging.upload(np.array([len(input), 0, 0, 0], dtype=np.uint32))
params_staging.copy_to(params_buff)

staging = Buffer(input.nbytes, HEAP_UPLOAD)
input_buff = Buffer(input.nbytes, HEAP_DEFAULT, stride=stride)
staging.upload(input)
staging.copy_to(input_buff)

sum_readback = Buffer(1000 * 2 * stride, HEAP_READBACK, stride=stride)
sum_output_buff = Buffer(1000 * 2 * stride, HEAP_DEFAULT, stride=stride)
sort_readback = Buffer(1000 * 2 * stride, HEAP_READBACK, stride=stride)
combine_readback = Buffer(16, HEAP_READBACK, stride=stride)
combine_output_buff = Buffer(16, HEAP_DEFAULT, stride=stride)

sum_compute = Compute(sum_shader, srv=[params_buff, input_buff], uav=[sum_output_buff])
dispatch_count = int(np.ceil(1000 / 64))
print(dispatch_count, len(input))

sum_compute.dispatch(dispatch_count, 1, 1)
sum_output_buff.copy_to(sum_readback)
data = sum_readback.readback()
assert data is not None
sum_result = np.frombuffer(data, dtype=np.int32)

dispatch_count = int(np.ceil(1000 / 64))

for i in range (1000):
    # odd pass
    params_staging.upload(np.array([0, 0, 0, 0], dtype=np.uint32))
    params_staging.copy_to(params_buff)
    sort_compute = Compute(sort_shader, srv=[params_buff], uav=[sum_output_buff])
    sort_compute.dispatch(dispatch_count, 1, 1)

    # even pass
    params_staging.upload(np.array([1, 0, 0, 0], dtype=np.uint32))
    params_staging.copy_to(params_buff)
    sort_compute = Compute(sort_shader, srv=[params_buff], uav=[sum_output_buff])
    sort_compute.dispatch(dispatch_count, 1, 1)

sum_output_buff.copy_to(sort_readback)
data = sort_readback.readback()
assert data is not None
sort_result = np.frombuffer(data, dtype=np.uint32)

combine_compute = Compute(combine_shader, srv=[sum_output_buff], uav=[combine_output_buff])
combine_compute.dispatch(1, 1, 1)

combine_output_buff.copy_to(combine_readback)
data = combine_readback.readback()
assert data is not None
combine_result = np.frombuffer(data, dtype=np.uint32)
print(combine_result)
