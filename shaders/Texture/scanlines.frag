precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

// --- PARAMETERS ---
const float frequency = {{frequency}};
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
// --- END ---

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float s = mod(gl_FragCoord.y, 4.0) < 2.0 ? 0.05 : -0.05;
    pix.rgb += s * relief;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
