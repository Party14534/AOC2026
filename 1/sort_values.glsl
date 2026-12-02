#version 450

layout (local_size_x = 64) in;

layout(std140, binding = 0) uniform Params { uint parity; };

struct Result {
    uint sum;
    uint index;
};

layout(std430, binding = 1) buffer InputBuffer {
    Result inputArray[];
};

void main() {
    // Get the global index
    uint id = gl_GlobalInvocationID.x;
    uint count = 1000;

    // odd pass
    uint a = id * 2 + parity;
    uint b = a + 1;

    if (a < count && b < count && inputArray[a].sum > inputArray[b].sum) {
        Result temp = inputArray[a];
        inputArray[a] = inputArray[b];
        inputArray[b] = temp;
    }
}
