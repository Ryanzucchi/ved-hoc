#version 100
precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;
void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    gl_FragColor = pix;
}
