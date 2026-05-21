precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    // VARIABLES_START
    vec3 color_tint = vec3(1.0, 1.0, 1.0);
    float color_mix = 0.0;
    float density = 100.0;
    // VARIABLES_END
    
    float grid = (mod(v_texcoord.x * density, 1.0) < 0.05 || mod(v_texcoord.y * density, 1.0) < 0.05) ? 0.15 : 0.0;
    pix.rgb += grid;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    
    gl_FragColor = pix;
}
