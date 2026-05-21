#version 100
precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    float grid = (mod(v_texcoord.x * 100.0, 1.0) < 0.05 || mod(v_texcoord.y * 100.0, 1.0) < 0.05) ? 0.1 : 0.0;
    vec4 pix = texture2D(tex, v_texcoord);
    gl_FragColor = vec4(pix.rgb + grid, pix.a);
}
