#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
uniform float iTime;
out vec4 fragColor;

const float intensity = 1.0;
const float relief = 5.0;
const float frequency = 1591.95;
const float direction = 1.0;
const float size = 240.0;
const vec3 color_tint = vec3(0.192, 0.718, 0.792);
const float color_mix = 1.0;
const float color_glow = 0.05;
const float fine_grain = 0.0;
const float speed = 5.0;
const float contrast = 3.0;

float rand(vec2 co) {
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

void main() {
    vec2 uv = v_texcoord;
    vec4 orig = texture(tex, uv);
    float bump = 0.0;
    vec2 normal = vec2(0.0);
    vec3 chroma = vec3(0.0);


    // Direction acts as WIND tilt
    vec2 p_uv = uv;
    p_uv.x += uv.y * (direction - 0.5) * 1.5;
    vec2 p = p_uv * vec2(size * 0.5, size * 0.1);
    float row_id = floor(p.x);
    p.y -= iTime * speed * 2.5 * (0.7 + rand(vec2(row_id, 1.0))); 
    vec2 f = fract(p);
    float drop = smoothstep(0.9, 1.0, rand(floor(p))) * smoothstep(0.5, 0.5 - (0.4 * contrast), length(f - vec2(0.5, 0.2)));
    bump = drop * intensity;
    normal = vec2(direction - 0.5, -1.0) * drop * 20.0;


    vec2 refract_uv = clamp(uv + normal * relief * 0.0035, vec2(0.0), vec2(1.0));
    vec4 base = texture(tex, refract_uv);
    vec3 refracted = vec3(
        texture(tex, clamp(refract_uv + vec2(chroma.r), vec2(0.0), vec2(1.0))).r,
        texture(tex, clamp(refract_uv + vec2(chroma.g), vec2(0.0), vec2(1.0))).g,
        texture(tex, clamp(refract_uv + vec2(chroma.b), vec2(0.0), vec2(1.0))).b
    );

    vec3 light = vec3(0.5) + vec3(bump * relief);
    float surface_grain = (rand(gl_FragCoord.xy + uv * 113.0) - 0.5) * fine_grain * intensity;
    vec3 glass = refracted + light * 0.16 + vec3(surface_grain * 0.08);
    vec3 stained = mix(glass, glass * (0.55 + color_tint * 0.65) + color_tint * color_glow, color_mix);
    
    // Smart Text Preservation (Luminance check)
    float text_mask = clamp(dot(orig.rgb, vec3(0.299, 0.587, 0.114)) * 1.5, 0.0, 1.0);
    vec3 final_rgb = mix(stained, orig.rgb, text_mask * 0.85);
    
    fragColor = vec4(clamp(final_rgb, 0.0, 1.0), base.a);
}
