precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;
const float size = {{size}};
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float d = length(fract(v_texcoord * size) - 0.5);
    float dot_val = smoothstep(0.4, 0.45, d) * 0.2 * relief;
    pix.rgb += dot_val;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
