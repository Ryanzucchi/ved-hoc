#version 100
precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    float stripe = sin(v_texcoord.x * 200.0) * 0.05;
    vec4 pix = texture2D(tex, v_texcoord);
    gl_FragColor = vec4(pix.rgb + stripe, pix.a);
}
