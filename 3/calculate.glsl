#version 450

layout (local_size_x = 64) in;

layout(std140, binding = 0) uniform Params { 
    uint width;
    uint height;
};

layout(std430, binding = 1) readonly buffer InputBuffer {
    uint input[];
};

layout(std430, binding = 2) buffer OutputBuffer {
    uint output[];
};

const uint GROUND = 46u;
const uint TREE = 35u;

uint coordToIndex(uint x, uint y) {
    return y * (width + 1u) + x;
}

mat2 makeRotMat(float ang) {
    ang *= 0.0174533; // convert to rad

    return mat2(cos(ang), sin(ang),
                -sin(ang), cos(ang));
}

void main() {
    // Get the global index
    uint id = gl_GlobalInvocationID.x;

    uint x = id % (width + 1u);
    uint y = id / (width + 1u);
    
    if (x >= width || y >= height) return;
    if (input[id] != TREE) return;

    // get max square size
    //uint x_max = width - x - 1u;
    //uint y_max = height - y - 1u;
    //uint max = min(x_max, y_max);

    uint sum = 0u;
    for (uint i = 1u; i < width; i++) {
        uint top_left = id;
        uint top_right = coordToIndex(x+i, y);
        uint bottom_left = coordToIndex(x, y+i);
        uint bottom_right = coordToIndex(x+i, y+i);
        if (    x+i < width && y+i < height &&
                input[top_left] == input[top_right] &&
                input[top_left] == input[bottom_left] &&
                input[top_left] == input[bottom_right]) {
            sum++;
        }
        
        
        // Check Rotation
        for (uint j = 1; j < i; j++) {
            uint tr_x = x + i - j;
            uint tr_y = y + j;
            top_right = coordToIndex(tr_x, tr_y);

            uint br_y = tr_y + i - j;
            uint br_x = tr_x - j;
            bottom_right = coordToIndex(br_x, br_y);
            
            uint bl_x = br_x - i + j;
            uint bl_y = br_y - j;
            bottom_left = coordToIndex(bl_x, bl_y);

            if (    tr_x < width && tr_y < height &&
                    br_x < width && br_y < height &&
                    bl_x < width && bl_y < height &&
                    input[top_left] == input[top_right] &&
                    input[top_left] == input[bottom_left] &&
                    input[top_left] == input[bottom_right]) {
                sum++;
            }

        }
    }

    output[id] = sum;
}
