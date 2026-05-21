precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float p = sin(v_texcoord.x * 100.0 + 16.0) * sin(v_texcoord.y * 100.0 + 16.0) * 0.1 * relief;
    pix.rgb += p;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
