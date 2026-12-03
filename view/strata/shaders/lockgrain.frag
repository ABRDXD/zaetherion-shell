#version 440
// The lock deck's grain (view/strata/LockGrain.qml): still fractal-ish noise, grey around the middle, so laid over at
// a low opacity it roughens the print without lifting or darkening it.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
};

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void main() {
    vec2 px = floor(qt_TexCoord0 * size);
    float n = 0.5 * hash(px) + 0.3 * hash(floor(px / 2.0) + 17.0) + 0.2 * hash(floor(px / 4.0) + 41.0);
    fragColor = vec4(vec3(n), 1.0) * qt_Opacity;
}
