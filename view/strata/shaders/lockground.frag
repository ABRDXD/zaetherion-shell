#version 440
// The lock deck's ground (view/strata/LockGround.qml): the cover, zoomed far past recognition, twice. Copy A lies
// over the ground colour; copy B turns the other way and is blended over it by difference at 0.55, then the whole is
// scaled by `gain` (the tone's ground brightness). Each copy fills an 800 px box centred on `centre`, transformed as CSS `scale(s) rotate(r)
// translate(t)` about the box's centre: `a` and `b` are (s, r in radians, t.x, t.y in px).
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;
    vec2 centre;
    float box;
    vec4 a;
    vec4 b;
    vec4 ground;
    float gain;
};
layout(binding = 1) uniform sampler2D source;

vec4 copyOf(vec4 m, vec2 p) {
    vec2 d = (p - centre) / m.x;
    float c = cos(m.y), s = sin(m.y);
    vec2 q = vec2(c * d.x + s * d.y, -s * d.x + c * d.y) - m.zw;
    vec2 uv = q / box + 0.5;
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) return vec4(0.0);
    return texture(source, uv);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec4 ca = copyOf(a, p);
    vec4 cb = copyOf(b, p);
    vec3 base = mix(ground.rgb, ca.rgb / max(ca.a, 1e-4), ca.a);
    vec3 rgb = mix(base, abs(base - cb.rgb / max(cb.a, 1e-4)), 0.55 * cb.a) * gain;
    fragColor = vec4(rgb, 1.0) * qt_Opacity;
}
