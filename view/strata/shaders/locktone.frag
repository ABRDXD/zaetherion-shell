#version 440
// The lock deck's monochrome (view/strata/LockDeckTone.qml; the tones are view/lock/Deck.js's TONES): luminance
// (Rec. 709) through a tone curve of `count` values evenly spaced over 0–1, linear between them or, with `steps`, in
// flat bands (SVG feComponentTransfer's table and discrete), then from `ink` to `paper`. Paper above 1 tints, as CSS
// sepia does; the result is clamped.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 c0;
    vec4 c1;
    vec4 c2;
    float count;
    float steps;
    vec3 ink;
    vec3 paper;
};
layout(binding = 1) uniform sampler2D source;

// The curve's value number i. No arrays: the GL driver's GLSL takes no array initialisers.
float at(float i) {
    vec4 c = i < 4.0 ? c0 : i < 8.0 ? c1 : c2;
    float j = mod(i, 4.0);
    return j < 1.0 ? c.x : j < 2.0 ? c.y : j < 3.0 ? c.z : c.w;
}

float curve(float x) {
    if (steps > 0.5) return at(min(floor(x * count), count - 1.0));
    float f = x * (count - 1.0);
    float k = min(floor(f), count - 2.0);
    return mix(at(k), at(k + 1.0), f - k);
}

void main() {
    vec4 c = texture(source, qt_TexCoord0);
    float l = c.a > 0.0 ? dot(c.rgb / c.a, vec3(0.2126, 0.7152, 0.0722)) : 0.0;
    vec3 rgb = clamp(mix(ink, paper, curve(clamp(l, 0.0, 1.0))), 0.0, 1.0);
    fragColor = vec4(rgb * c.a, c.a) * qt_Opacity; // premultiplied
}
