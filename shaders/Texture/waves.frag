precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;
const float frequency = {{frequency}};
const float relief = {{relief}};
const vec3 color_tint = {{color_tint}};
const float color_mix = {{color_mix}};
void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float w = sin(v_texcoord.y * frequency + sin(v_texcoord.x * 20.0)) * 0.1 * relief;
    pix.rgb += w;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    gl_FragColor = pix;
}
