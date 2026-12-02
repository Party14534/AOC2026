#version 450

layout (local_size_x = 64) in;

layout(std140, binding = 0) uniform Params { uint count; };

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint inputArray[];
};

layout(std430, binding = 2) buffer OutputBuffer {
    uint outputArray[];
};

void main() {
    // Get the global index
    uint id = gl_GlobalInvocationID.x;
    uint local_id = gl_LocalInvocationID.x;

    if (id >= count) return;

    uint index = inputArray[id] + (1000 * local_id);
    outputArray[index]++;
}
