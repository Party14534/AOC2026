#version 450

layout (local_size_x = 1) in;

struct Result {
    uint sum;
    uint index;
};

layout(std430, binding = 0) buffer InputBuffer {
    Result inputArray[];
};

layout(std430, binding = 1) buffer Output {
    uint[] output_value;
};

void main() {
    output_value[0] = inputArray[999].index * inputArray[998].index * inputArray[997].index;

    uint count = 0;
    uint result = 0;
    for (uint i = 0; i < 1000; i++) {
        if (inputArray[i].sum == 0) continue;

        result = (count == 0) ? inputArray[i].index : result * inputArray[i].index;
        count++;

        if (count >= 3) break;
    }
    output_value[1] = result;
}
