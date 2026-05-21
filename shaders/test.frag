precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    gl_FragColor = vec4(pix.r * 1.5, pix.g * 0.5, pix.b * 0.5, pix.a);
}
