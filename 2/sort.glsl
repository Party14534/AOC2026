#version 450

layout (local_size_x = 64) in;

layout(std140, binding = 0) uniform Params { 
    uint length;
    uint parity;
};

layout(std430, binding = 1) buffer InputBuffer {
    uint input[];
};

const uint RED = 6u; // so Red is first
const uint ORANGE = 1u;
const uint YELLOW = 2u;
const uint GREEN = 3u;
const uint BLUE = 4u;
const uint VIOLET = 5u;

uint mapToEnum(uint c) {
    switch (c) {
        case 114u: // r
            return RED;
            break;
        case 111u: // o
            return ORANGE;
            break;
        case 121: // y
            return YELLOW;
            break;
        case 103: // g
            return GREEN;
            break;
        case 98: // b
            return BLUE;
            break;
        case 118: // v
            return VIOLET;
            break;
        default:
            return RED;
            break;
    }

    return RED;
}

void main() {
    uint id = gl_GlobalInvocationID.x;

    // pass
    uint a = id * 2u + parity;
    uint b = a + 1u;

    if (b >= length) return;

    uint valA = mapToEnum(input[a]);
    uint valB = mapToEnum(input[b]);

    if (valA < valB) {
        uint temp = input[a];
        input[a] = input[b];
        input[b] = temp;
    }
}
