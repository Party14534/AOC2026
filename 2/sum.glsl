#version 450

layout (local_size_x = 1) in;

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint input[];
};

layout(std430, binding = 2) buffer OutputBuffer {
    uint output;
};

void main() {
    uint sum = 0u;

    for (uint i = 0u; i < 4; i++) {
        sum += input[i];
    }
    
    output = sum;
}
