#version 450

layout (local_size_x = 64) in;

layout(std140, binding = 0) uniform Params { uint count; };

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint inputArray[];
};

struct Result {
    uint sum;
    uint index;
};

layout(std430, binding = 2) buffer OutputBuffer {
    Result outputArray[];
};

void main() {
    // Get the global index
    uint id = gl_GlobalInvocationID.x;

    if (id >= 1000) return;

    uint sum = 0;
    for (uint i = 0; i < count; i++) {
        if(inputArray[i] == id) sum++;
    }

    outputArray[id].sum = sum;
    outputArray[id].index = id;
}
