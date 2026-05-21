precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    // VARIABLES_START
    vec3 color_tint = vec3(1.0, 1.0, 1.0);
    float color_mix = 0.0;
    float frequency = 200.0;
    // VARIABLES_END
    
    float stripe = sin(v_texcoord.x * frequency) * 0.05;
    pix.rgb += stripe;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    
    gl_FragColor = pix;
}
