#version 450

// o o o o o o o o o o
// 10 / 4 = 2
// 
layout (local_size_x = 4) in;
const uint WORKER_COUNT = 4u;

layout(std140, binding = 0) uniform Params { uint length; };

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint inputArray[];
};

layout(std430, binding = 2) buffer OutputBuffer {
    uint output[];
};

const uint RED = 0u;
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

uint getDistance(uint start, uint end) {
    return (end > start) ? end - start : (6u - start) + end; 
}

void main() {
    // Get the global index
    uint id = gl_GlobalInvocationID.x;

    uint l_mod = length % WORKER_COUNT;
    uint work_amount = length / WORKER_COUNT;
    work_amount += (id == 0u) ? l_mod : 0u;

    uint index = id * work_amount;
    index += (id == 0u) ? 0u : l_mod;

    if (index >= length) return;

    uint sum = 0u;
    uint count = 0u;
    uint prev = (index == 0u) ? RED : mapToEnum(inputArray[index - 1]);
    uint f_prev = prev;
    uint current = mapToEnum(inputArray[index]);
    sum += getDistance(prev, current);

    for (uint i = index + 1; i < index + work_amount; i++) {
        prev = current;
        current = mapToEnum(inputArray[i]);
        sum += getDistance(prev, current);
    }

    output[id] = sum;
}
