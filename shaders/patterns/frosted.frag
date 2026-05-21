#version 100
precision highp float;
varying vec2 v_texcoord;
uniform sampler2D tex;

float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
    vec4 pix = texture2D(tex, v_texcoord);
    float noise = (rand(v_texcoord) - 0.5) * 0.15;
    gl_FragColor = vec4(pix.rgb + noise, pix.a);
}
