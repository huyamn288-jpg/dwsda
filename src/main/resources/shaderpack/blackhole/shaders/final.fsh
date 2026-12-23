#version 150 compatibility

uniform sampler2D colortex0;
uniform float viewWidth;
uniform float viewHeight;

in vec2 texcoord;
out vec4 fragColor;

void main() {
    vec2 res = vec2(viewWidth, viewHeight);
    vec2 center = 0.5 * res;
    vec2 p = gl_FragCoord.xy - center;
    float r = length(p) / res.y;

    float R = 0.07;
    float ringR = R * 1.35;

    // Gravitational lensing: the background is pulled around the core
    float pull = (R * R) / (r * r + 0.0004);
    vec2 src = center + p * (1.0 + 0.9 * pull);
    vec3 scene = texture(colortex0, clamp(src / res, 0.0, 1.0)).rgb;

    // Black core
    if (r < R) {
        fragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    vec3 col = scene * 0.35;

    // Photon ring: very thin, very bright
    float ring = exp(-pow((r - ringR) / 0.0035, 2.0));
    col += vec3(1.0, 0.95, 0.85) * ring * 3.0;

    // Accretion disk glow, brighter on one side (Doppler)
    float a = atan(p.y, p.x);
    float doppler = 0.55 + 0.45 * cos(a);
    float disk = exp(-pow((r - R * 2.4) / (R * 1.1), 2.0));
    col += mix(vec3(1.0, 0.55, 0.2), vec3(1.0, 0.95, 0.8), doppler) * disk * doppler * 1.2;

    // Soft outer bloom
    col += vec3(0.45, 0.65, 1.0) * exp(-r * 7.0) * 0.35;

    // Tone mapping so bright parts become white instead of clipping
    col = col / (1.0 + col);

    fragColor = vec4(col, 1.0);
}
