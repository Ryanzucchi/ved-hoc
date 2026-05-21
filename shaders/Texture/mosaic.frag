precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

// --- PARAMETERS ---
const float size = {{size}};
const float intensity = {{intensity}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
// --- END ---

void main() {
    vec2 uv = v_texcoord;
    vec2 pos = floor(uv * size) / size;
    vec4 pix = texture2D(tex, pos);
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
