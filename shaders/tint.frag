#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 tintColor;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 color = texture(source, qt_TexCoord0);
    // Aplica o tint multiplicando, mas preservando o brilho original
    vec3 tinted = mix(color.rgb, color.rgb * tintColor.rgb, tintColor.a);
    fragColor = vec4(tinted, color.a) * qt_Opacity;
}
