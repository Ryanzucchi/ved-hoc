precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

// --- PARAMETERS ---
const float frequency = {{frequency}};
const float direction = {{direction}}; // 0 for vertical, 1 for horizontal
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
// --- END ---

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    vec2 uv = v_texcoord;
    float stripe = sin((uv.x * (1.0 - direction) + uv.y * direction) * frequency) * 0.05 * relief;
    pix.rgb += stripe;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
