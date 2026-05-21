precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

float rand(vec2 co) { return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453); }

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    // VARIABLES_START
    vec3 color_tint = vec3(0.000, 0.000, 1.000);
    float color_mix = 1.000;
    float intensity = 0.15;
    // VARIABLES_END
    
    float noise = (rand(v_texcoord) - 0.5) * intensity;
    pix.rgb += noise;
    pix.rgb = mix(pix.rgb, pix.rgb * color_tint, color_mix);
    
    gl_FragColor = pix;
}
