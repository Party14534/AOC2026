#version 450

layout (local_size_x = 1) in;

layout(std140, binding = 0) uniform Params { 
    uint length;
};

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint input[];
};

layout(std430, binding = 2) buffer OutputBuffer {
    uint width;
    uint height;
};
 const uint NEWLINE = 10u;

void main() {
    uint width_calculated = 0u;
    width = 0u;
    height = 0u;
    for (uint i = 0; i < length; i++) {
        if (input[i] == NEWLINE) {
            height++;
            width_calculated = 1u;
        } else if (width_calculated == 0u) {
            width++;
        }
    }
}
