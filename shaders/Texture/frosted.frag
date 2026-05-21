precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

// --- PARAMETERS ---
const float intensity = {{intensity}};
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
// --- END ---

float rand(vec2 co) { return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float grain = (rand(v_texcoord) - 0.5) * intensity;
    pix.rgb += grain * relief;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
