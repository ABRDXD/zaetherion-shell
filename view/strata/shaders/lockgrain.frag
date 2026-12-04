#version 440
// The lock deck's grain (view/strata/LockGrain.qml): still fractal-ish noise, signed round the middle. Brighter
// specks are white, darker ones black, so it roughens the print like the design's overlay blend without greying
// the blacks (a plain grey layer would lift them).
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
    float a = abs(n - 0.5) * 2.0;
    fragColor = vec4(vec3(step(0.5, n)) * a, a) * qt_Opacity; // premultiplied

}
