#!/usr/bin/env python3
import sys
import os
import subprocess

# Config
os.environ["LC_NUMERIC"] = "C"
LOG_FILE = "/tmp/visualfx_engine.log"
HOME = os.getenv("HOME")
PLUGIN_DIR = f"{HOME}/.config/noctalia/plugins/visualfx"
LUA_FILE = f"{HOME}/.config/hypr/conf/visualfx.lua"
CONF_FILE = f"{HOME}/.config/hypr/conf/visualfx.conf"
ACTIVE_SHADER = f"{PLUGIN_DIR}/shaders/active_texture.frag"
ACTIVE_DARKWINDOW_SHADER = f"{PLUGIN_DIR}/shaders/visualfx_darkwindow.glsl"
LOCAL_DARKWINDOW_PLUGIN = f"{PLUGIN_DIR}/bin/hypr-darkwindow.so"
TEXTURE_DIR = f"{PLUGIN_DIR}/shaders/Texture"

def log(msg):
    with open(LOG_FILE, "a") as f:
        f.write(f"{msg}\n")

def run_hypr(*args):
    try:
        result = subprocess.run(["hyprctl", *args], capture_output=True, text=True)
        if result.returncode != 0:
            log(f"hyprctl failed: {' '.join(args)} :: {result.stderr.strip()}")
    except FileNotFoundError:
        log("hyprctl not found.")

def hypr_output(*args):
    try:
        result = subprocess.run(["hyprctl", *args], capture_output=True, text=True)
        return result.stdout + result.stderr
    except FileNotFoundError:
        return ""

def has_plugin(name):
    return name.lower() in hypr_output("plugin", "list").lower()

def ensure_darkwindow_loaded():
    if has_plugin("darkwindow"):
        return True
    if os.path.exists(LOCAL_DARKWINDOW_PLUGIN):
        run_hypr("plugin", "load", LOCAL_DARKWINDOW_PLUGIN)
        return has_plugin("darkwindow")
    return False

def hex_to_vec3(hex_str):
    hex_str = hex_str.lstrip('#')
    try:
        rgb = [int(hex_str[i:i+2], 16) / 255.0 for i in (0, 2, 4)]
    except:
        rgb = [1.0, 1.0, 1.0]
    return f"vec3({rgb[0]:.3f}, {rgb[1]:.3f}, {rgb[2]:.3f})"

TEXTURE_IDS = {
    "grain", "frosted", "reeded", "mosaic", "grid", "dots", "honeycomb", "waves",
    "prism", "ice", "rain", "brushed", "etched", "bubbles", "cracked",
    "sand", "vintage", "marble", "scanlines", "carbon",
}

def safe_num(value, default):
    try:
        return str(float(str(value).replace(",", ".")))
    except (TypeError, ValueError):
        return str(default)

def safe_int(value, default):
    try:
        return str(int(round(float(str(value).replace(",", ".")))))
    except (TypeError, ValueError):
        return str(default)

def lua_bool(value, default=False):
    if value is None:
        return "true" if default else "false"
    return "true" if str(value).lower() == "true" else "false"

def clamp_float(value, default, min_value, max_value):
    try:
        parsed = float(str(value).replace(",", "."))
    except (TypeError, ValueError):
        parsed = default
    return max(min_value, min(max_value, parsed))

def fmt_float(value):
    text = f"{value:.6f}".rstrip("0").rstrip(".")
    return text if "." in text else f"{text}.0"

def shader_branch(texture_id):
    branches = {
        "grain": """
    float n = rand(uv * frequency * 0.1 + iTime * speed * 0.02);
    bump = (n - 0.5) * intensity;
    normal = vec2(rand(uv + 0.1), rand(uv + 0.2)) * bump * 1.5;
""",
        "frosted": """
    vec2 p = uv * frequency * 0.01;
    float n = 0.0;
    n += rand(p + iTime * speed * 0.005) * 0.5;
    n += rand(p * 2.3 - iTime * speed * 0.003) * 0.25;
    bump = (n - 0.4) * intensity * contrast;
    normal = vec2(rand(p + 1.0) - 0.5, rand(p + 1.3) - 0.5) * bump * 10.0;
""",
        "reeded": """
    float axis = mix(uv.x, uv.y, direction);
    float wave = sin(axis * frequency * 0.2);
    float ridges = pow(abs(wave), 4.0 * contrast) * sign(wave);
    bump = ridges * intensity;
    vec2 dir_vec = vec2(1.0 - direction, direction);
    normal = dir_vec * cos(axis * frequency * 0.2) * (1.0 + abs(ridges) * 5.0);
""",
        "mosaic": """
    vec2 p = uv * size * 0.2;
    vec2 id = floor(p);
    vec2 f = fract(p);
    float n = rand(id);
    float border = smoothstep(0.0, 0.1 / contrast, f.x) * smoothstep(1.0, 1.0 - 0.1 / contrast, f.x) *
                   smoothstep(0.0, 0.1 / contrast, f.y) * smoothstep(1.0, 1.0 - 0.1 / contrast, f.y);
    bump = (n - 0.5) * intensity * border;
    normal = (f - 0.5) * border * intensity * 8.0;
    chroma = vec3(n - 0.5, 0.0, 0.5 - n) * 0.05 * intensity * border;
""",
        "grid": """
    vec2 g = abs(fract(uv * size * 0.5) - 0.5);
    float line = smoothstep(0.5 - (0.05 * contrast), 0.5, max(g.x, g.y));
    bump = line * intensity;
    normal = (step(0.48, g) - 0.5) * intensity * 5.0;
""",
        "dots": """
    vec2 p = fract(uv * size * 0.4) - 0.5;
    float d = length(p);
    float spot = smoothstep(0.4, 0.4 - (0.1 * contrast), d);
    bump = spot * intensity;
    normal = normalize(p + 0.001) * spot * 6.0;
""",
        "honeycomb": """
    vec2 q = uv * size * 0.3;
    q.x *= 0.866;
    vec2 r = fract(q + vec2(step(1.0, mod(floor(q.y), 2.0)) * 0.5, 0.0)) - 0.5;
    float d = max(abs(r.x) * 0.866 + abs(r.y) * 0.5, abs(r.y));
    float h = smoothstep(0.48, 0.48 - (0.1 * contrast), d);
    bump = h * intensity;
    normal = r * h * 10.0;
""",
        "waves": """
    float w = sin(uv.x * frequency * 0.05 + iTime * speed);
    w += sin(uv.y * frequency * 0.07 - iTime * speed * 0.6 + w) * 0.8;
    bump = w * intensity * contrast;
    normal = vec2(cos(uv.x * frequency * 0.05), cos(uv.y * frequency * 0.07)) * w * 2.0;
""",
        "prism": """
    vec2 p = (uv - 0.5) * frequency * 0.05;
    float a = atan(p.y, p.x);
    float d = length(p);
    float p_val = sin(d * 5.0 * contrast - a * 3.0 + iTime * speed);
    chroma = vec3(0.02, 0.0, -0.02) * relief * intensity * p_val;
    bump = p_val * intensity;
    normal = vec2(cos(a + p_val), sin(a + p_val)) * 3.0;
""",
        "ice": """
    vec2 p = uv * size * 0.2;
    float n = 0.0;
    for(float i=1.0; i<4.0; i++) {
        p = vec2(p.x*0.5 - p.y*0.8, p.x*0.8 + p.y*0.5) * 1.5;
        n += abs(rand(floor(p)) - 0.5) / i;
    }
    float sharp_n = pow(n, contrast);
    bump = sharp_n * intensity;
    normal = vec2(fract(n*13.0)-0.5, fract(n*17.0)-0.5) * intensity * 12.0;
""",
        "rain": """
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
""",
        "brushed": """
    float f_axis = mix(uv.x, uv.y, direction);
    float s_axis = mix(uv.y, uv.x, direction);
    float n = rand(vec2(f_axis * frequency * 0.1, floor(s_axis * size * 0.8)));
    float b = pow(abs(n - 0.5) * 2.0, contrast);
    bump = b * intensity * sign(n - 0.5);
    vec2 d_vec = vec2(1.0 - direction, direction);
    normal = d_vec * bump * 15.0;
""",
        "etched": """
    float s = sin(uv.x * frequency * 0.05) * cos(uv.y * frequency * 0.05);
    float e = smoothstep(0.0, 0.05 / contrast, s + (rand(uv)-0.5)*0.1);
    bump = e * intensity;
    normal = vec2(rand(uv), rand(uv+0.1)) * e * 5.0;
""",
        "bubbles": """
    vec2 p = uv * size * 0.3;
    vec2 f = fract(p) - 0.5;
    float d = length(f);
    float b = smoothstep(0.45, 0.45 - (0.1 * contrast), d) * smoothstep(0.2, 0.3, d) * step(0.5, rand(floor(p)));
    bump = b * intensity;
    normal = f * b * 15.0;
""",
        "cracked": """
    vec2 p = uv * size * 0.2;
    vec2 f = fract(p);
    float n = rand(floor(p));
    float d = abs(f.x - f.y + (n - 0.5) * 2.0);
    float c = smoothstep(0.05 * contrast, 0.0, d);
    bump = c * intensity;
    normal = vec2(1.0, -1.0) * c * 10.0;
""",
        "sand": """
    float n = pow(rand(uv * frequency * 0.2 + iTime * speed * 0.01), 10.0 / contrast);
    bump = n * intensity;
    normal = vec2(rand(uv), rand(uv + 0.5)) * intensity * 20.0;
""",
        "vintage": """
    float v = sin(uv.y * frequency * 0.1 + iTime * speed * 2.0);
    float g = (rand(uv + iTime * speed * 0.01) - 0.5) * 0.5;
    bump = pow(abs(v + g), 1.0 / contrast) * intensity * sign(v + g);
    normal = vec2(0.0, 1.0) * bump * 3.0;
""",
        "marble": """
    vec2 p = uv * frequency * 0.01;
    for(int i=0; i<4; i++) {
        p += sin(p.yx * 2.0 + vec2(iTime * speed * 0.1, 1.0));
    }
    float m = sin((p.x + p.y) * contrast);
    bump = m * intensity;
    normal = vec2(cos(p.x), sin(p.y)) * intensity * 5.0;
""",
        "scanlines": """
    float axis = mix(gl_FragCoord.y, gl_FragCoord.x, direction);
    float s = sin(axis * (1.0 + contrast) + iTime * speed);
    bump = s * intensity * 0.5;
    vec2 d_vec = vec2(direction, 1.0 - direction);
    normal = d_vec * s * 0.5;
""",
        "carbon": """
    float ang = direction * 1.5707;
    mat2 rot = mat2(cos(ang), -sin(ang), sin(ang), cos(ang));
    vec2 p = fract((uv - 0.5) * rot * size * 0.4) - 0.5;
    float pattern = step(p.x * p.y, 0.0);
    bump = (pattern - 0.5) * intensity * contrast;
    normal = p * pattern * 6.0;
""",
    }
    return branches.get(texture_id, branches["frosted"])

def darkwindow_branch(texture_id):
    branches = {
        "grain": """
    float n = rand(x_PixelPos * 0.1 * frequency / 200.0 + x_Time * speed * 0.02);
    mask = (n - 0.5) * intensity;
    normal = vec2(rand(uv + 0.1), rand(uv + 0.2)) * mask * 1.5;
""",
        "frosted": """
    vec2 p = uv * frequency * 0.01;
    float n = 0.0;
    n += rand(p + x_Time * speed * 0.005) * 0.5;
    n += rand(p * 2.3 - x_Time * speed * 0.003) * 0.25;
    mask = (n - 0.4) * intensity * contrast;
    normal = vec2(rand(p + 1.0) - 0.5, rand(p + 1.3) - 0.5) * mask * 10.0;
""",
        "reeded": """
    float axis = mix(uv.x, uv.y, direction);
    float wave = sin(axis * frequency * 0.2);
    float ridges = pow(abs(wave), 4.0 * contrast) * sign(wave);
    mask = ridges * intensity;
    vec2 dir_vec = vec2(1.0 - direction, direction);
    normal = dir_vec * cos(axis * frequency * 0.2) * (1.0 + abs(ridges) * 5.0);
""",
        "mosaic": """
    vec2 p = uv * size * 0.2;
    vec2 id = floor(p);
    vec2 f = fract(p);
    float n = rand(id);
    float border = smoothstep(0.0, 0.1 / contrast, f.x) * smoothstep(1.0, 1.0 - 0.1 / contrast, f.x) *
                   smoothstep(0.0, 0.1 / contrast, f.y) * smoothstep(1.0, 1.0 - 0.1 / contrast, f.y);
    mask = (n - 0.5) * intensity * border;
    normal = (f - 0.5) * border * intensity * 8.0;
""",
        "grid": """
    vec2 g = abs(fract(uv * size * 0.5) - 0.5);
    float line = smoothstep(0.45 - (0.05 * contrast), 0.5, max(g.x, g.y));
    mask = line * intensity;
    normal = (step(0.48, g) - 0.5) * intensity * 5.0;
""",
        "dots": """
    vec2 p = fract(uv * size * 0.4) - 0.5;
    float d = length(p);
    float spot = smoothstep(0.4, 0.4 - (0.1 * contrast), d);
    mask = spot * intensity;
    normal = normalize(p + 0.001) * spot * 6.0;
""",
        "honeycomb": """
    vec2 q = uv * size * 0.3;
    q.x *= 0.866;
    vec2 r = fract(q + vec2(step(1.0, mod(floor(q.y), 2.0)) * 0.5, 0.0)) - 0.5;
    float d = max(abs(r.x) * 0.866 + abs(r.y) * 0.5, abs(r.y));
    float h = smoothstep(0.48, 0.48 - (0.1 * contrast), d);
    mask = h * intensity;
    normal = r * h * 10.0;
""",
        "waves": """
    float w = sin(uv.x * frequency * 0.05 + x_Time * speed);
    w += sin(uv.y * frequency * 0.07 - x_Time * speed * 0.6 + w) * 0.8;
    mask = w * intensity * contrast;
    normal = vec2(cos(uv.x * frequency * 0.05), cos(uv.y * frequency * 0.07)) * w * 2.0;
""",
        "prism": """
    vec2 p = (uv - 0.5) * frequency * 0.05;
    float a = atan(p.y, p.x);
    float d = length(p);
    float p_val = sin(d * 5.0 * contrast - a * 3.0 + x_Time * speed);
    mask = p_val * intensity;
    normal = vec2(cos(a + p_val), sin(a + p_val)) * 3.0;
""",
        "ice": """
    vec2 p = uv * size * 0.2;
    float n = 0.0;
    for(float i=1.0; i<4.0; i++) {
        p = vec2(p.x*0.5 - p.y*0.8, p.x*0.8 + p.y*0.5) * 1.5;
        n += abs(rand(floor(p)) - 0.5) / i;
    }
    float sharp_n = pow(n, contrast);
    mask = sharp_n * intensity;
    normal = vec2(fract(n*13.0)-0.5, fract(n*17.0)-0.5) * intensity * 12.0;
""",
        "rain": """
    vec2 p_uv = uv;
    p_uv.x += uv.y * (direction - 0.5) * 1.5;
    vec2 p = p_uv * vec2(size * 0.5, size * 0.1);
    float row_id = floor(p.x);
    p.y -= x_Time * speed * 2.5 * (0.7 + rand(vec2(row_id, 1.0))); 
    vec2 f = fract(p);
    float drop = smoothstep(0.9, 1.0, rand(floor(p))) * smoothstep(0.5, 0.5 - (0.4 * contrast), length(f - vec2(0.5, 0.2)));
    mask = drop * intensity;
    normal = vec2(direction - 0.5, -1.0) * drop * 20.0;
""",
        "brushed": """
    float f_axis = mix(uv.x, uv.y, direction);
    float s_axis = mix(uv.y, uv.x, direction);
    float n = rand(vec2(f_axis * frequency * 0.1, floor(s_axis * size * 0.8)));
    float b = pow(abs(n - 0.5) * 2.0, contrast);
    mask = b * intensity * sign(n - 0.5);
    vec2 d_vec = vec2(1.0 - direction, direction);
    normal = d_vec * mask * 15.0;
""",
        "etched": """
    float s = sin(uv.x * frequency * 0.05) * cos(uv.y * frequency * 0.05);
    float e = smoothstep(0.0, 0.05 / contrast, s + (rand(uv)-0.5)*0.1);
    mask = e * intensity;
    normal = vec2(rand(uv), rand(uv+0.1)) * e * 5.0;
""",
        "bubbles": """
    vec2 p = uv * size * 0.3;
    vec2 f = fract(p) - 0.5;
    float d = length(f);
    float b = smoothstep(0.45, 0.45 - (0.1 * contrast), d) * smoothstep(0.2, 0.3, d) * step(0.5, rand(floor(p)));
    mask = b * intensity;
    normal = f * b * 15.0;
""",
        "cracked": """
    vec2 p = uv * size * 0.2;
    vec2 f = fract(p);
    float n = rand(floor(p));
    float d = abs(f.x - f.y + (n - 0.5) * 2.0);
    float c = smoothstep(0.05 * contrast, 0.0, d);
    mask = c * intensity;
    normal = vec2(1.0, -1.0) * c * 10.0;
""",
        "sand": """
    float n = pow(rand(uv * frequency * 0.2 + x_Time * speed * 0.01), 10.0 / contrast);
    mask = n * intensity;
    normal = vec2(rand(uv), rand(uv + 0.5)) * intensity * 20.0;
""",
        "vintage": """
    float v = sin(uv.y * frequency * 0.1 + x_Time * speed * 2.0);
    float g = (rand(uv + x_Time * speed * 0.01) - 0.5) * 0.5;
    mask = pow(abs(v + g), 1.0 / contrast) * intensity * sign(v + g);
    normal = vec2(0.0, 1.0) * mask * 3.0;
""",
        "marble": """
    vec2 p = uv * frequency * 0.01;
    for(int i=0; i<4; i++) {
        p += sin(p.yx * 2.0 + vec2(x_Time * speed * 0.1, 1.0));
    }
    float m = sin((p.x + p.y) * contrast);
    mask = m * intensity;
    normal = vec2(cos(p.x), sin(p.y)) * intensity * 5.0;
""",
        "scanlines": """
    float axis = mix(x_PixelPos.y, x_PixelPos.x, direction);
    float s = sin(axis * (1.0 + contrast) + x_Time * speed);
    mask = s * intensity * 0.5;
    vec2 d_vec = vec2(direction, 1.0 - direction);
    normal = d_vec * s * 0.5;
""",
        "carbon": """
    float ang = direction * 1.5707;
    mat2 rot = mat2(cos(ang), -sin(ang), sin(ang), cos(ang));
    vec2 p = fract((uv - 0.5) * rot * size * 0.4) - 0.5;
    float pattern = step(p.x * p.y, 0.0);
    mask = (pattern - 0.5) * intensity * contrast;
    normal = p * pattern * 6.0;
""",
    }
    return branches.get(texture_id, branches["frosted"])

def build_shader(texture_id, s):
    texture_id = texture_id if texture_id in TEXTURE_IDS else "frosted"
    intensity = clamp_float(s.get("texIntensity"), 0.35, 0.0, 1.0)
    relief = clamp_float(s.get("texRelief"), 1.0, 0.0, 5.0)
    frequency = clamp_float(s.get("texFrequency"), 180.0, 1.0, 1600.0)
    direction = clamp_float(s.get("texDirection"), 0.0, 0.0, 1.0)
    size = clamp_float(s.get("texSize"), 48.0, 2.0, 240.0)
    color_mix = clamp_float(s.get("shaderColorMix"), 0.0, 0.0, 1.0)
    color_glow = clamp_float(s.get("shaderColorGlow"), 0.35, 0.0, 1.0)
    fine_grain = clamp_float(s.get("texFineGrain"), 0.5, 0.0, 1.0)
    speed = clamp_float(s.get("texSpeed"), 1.0, 0.0, 10.0)
    contrast = clamp_float(s.get("texContrast"), 1.0, 0.1, 10.0)
    return f"""#version 300 es
precision highp float;

in vec2 v_texcoord;
uniform sampler2D tex;
uniform float iTime;
out vec4 fragColor;

const float intensity = {fmt_float(intensity)};
const float relief = {fmt_float(relief)};
const float frequency = {fmt_float(frequency)};
const float direction = {fmt_float(direction)};
const float size = {fmt_float(size)};
const vec3 color_tint = {hex_to_vec3(s.get("shaderColor", "#ffffff"))};
const float color_mix = {fmt_float(color_mix)};
const float color_glow = {fmt_float(color_glow)};
const float fine_grain = {fmt_float(fine_grain)};
const float speed = {fmt_float(speed)};
const float contrast = {fmt_float(contrast)};

float rand(vec2 co) {{
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}}

void main() {{
    vec2 uv = v_texcoord;
    vec4 orig = texture(tex, uv);
    float bump = 0.0;
    vec2 normal = vec2(0.0);
    vec3 chroma = vec3(0.0);

{shader_branch(texture_id)}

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
}}
"""

def build_darkwindow_shader(texture_id, s):
    texture_id = texture_id if texture_id in TEXTURE_IDS else "frosted"
    intensity = clamp_float(s.get("texIntensity"), 0.25, 0.0, 1.0)
    relief = clamp_float(s.get("texRelief"), 0.8, 0.0, 5.0)
    frequency = clamp_float(s.get("texFrequency"), 180.0, 1.0, 1600.0)
    direction = clamp_float(s.get("texDirection"), 0.0, 0.0, 1.0)
    size = clamp_float(s.get("texSize"), 48.0, 2.0, 240.0)
    color_mix = clamp_float(s.get("shaderColorMix"), 0.0, 0.0, 1.0)
    color_glow = clamp_float(s.get("shaderColorGlow"), 0.25, 0.0, 1.0)
    fine_grain = clamp_float(s.get("texFineGrain"), 0.35, 0.0, 1.0)
    speed = clamp_float(s.get("texSpeed"), 1.0, 0.0, 10.0)
    contrast = clamp_float(s.get("texContrast"), 1.0, 0.1, 10.0)
    return f"""// Generated by VisualFX for Hypr-DarkWindow.
const float intensity = {fmt_float(intensity)};
const float relief = {fmt_float(relief)};
const float frequency = {fmt_float(frequency)};
const float direction = {fmt_float(direction)};
const float size = {fmt_float(size)};
const vec3 color_tint = {hex_to_vec3(s.get("shaderColor", "#ffffff"))};
const float color_mix = {fmt_float(color_mix)};
const float color_glow = {fmt_float(color_glow)};
const float fine_grain = {fmt_float(fine_grain)};
const float speed = {fmt_float(speed)};
const float contrast = {fmt_float(contrast)};

float rand(vec2 co) {{
    return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}}

void windowShader(inout vec4 color) {{
    vec2 uv = x_TexCoord;
    vec4 orig = color;
    float mask = 0.0;
    vec2 normal = vec2(0.0);

{darkwindow_branch(texture_id)}

    vec4 shifted = x_TextureOffset(normal * relief * 2.0);
    float surface_grain = (rand(x_PixelPos + uv * 113.0) - 0.5) * fine_grain * intensity;
    vec3 glass = mix(color.rgb, shifted.rgb, clamp(relief * 0.12, 0.0, 0.45));
    glass += vec3(mask * relief * 0.12 + surface_grain * 0.06);
    glass = mix(glass, glass * (0.55 + color_tint * 0.65) + color_tint * color_glow, color_mix);

    // Smart Text Preservation
    float text_lum = dot(orig.rgb, vec3(0.299, 0.587, 0.114));
    float text_mask = smoothstep(0.05, 0.25, text_lum); 
    color.rgb = clamp(mix(glass, orig.rgb, text_mask * 0.9), 0.0, 1.0);
    color.a = max(color.a, clamp(0.08 + color_mix * 0.20 + intensity * 0.08, 0.08, 0.45));
}}
"""

def apply_shader(texture_id, s):
    log(f"Applying Shader: {texture_id}")
    
    # 1. Limpeza Global Primeiro
    run_hypr("keyword", "windowrule", "match:class .*, shader none")
    run_hypr("keyword", "decoration:screen_shader", "")
    run_hypr("dispatch", "darkwindow:shade", "class:kitty", "")

    if texture_id == "none":
        return

    write_shader_files(texture_id, s)

    advanced = str(s.get("shaderBackend", "darkwindow")).lower() in ("darkwindow", "advanced")
    if advanced and ensure_darkwindow_loaded():
        import time
        # Pequeno delay para o Hyprland processar o reload anterior
        time.sleep(0.15)
        
        # Tenta aplicar até 3 vezes caso o Hyprland ainda esteja registrando o shader
        for i in range(3):
            result = subprocess.run(["hyprctl", "dispatch", "darkwindow:shade", "class:kitty", "visualfx_vitral"], 
                                  capture_output=True, text=True)
            if "Unable to find shader" not in result.stderr and result.returncode == 0:
                break
            time.sleep(0.2)
        return

    # screen_shader é global e pode inutilizar a tela. Só aplica com opt-in explícito.
    if str(s.get("shaderGlobal", "false")).lower() == "true":
        run_hypr("keyword", "decoration:screen_shader", ACTIVE_SHADER)
        return

    log("Shader generated but not applied: Hypr-DarkWindow is not loaded and shaderGlobal=false.")

def write_shader_files(texture_id, s):
    if texture_id == "none":
        return
    with open(ACTIVE_SHADER, "w") as f:
        f.write(build_shader(texture_id, s))
    with open(ACTIVE_DARKWINDOW_SHADER, "w") as f:
        f.write(build_darkwindow_shader(texture_id, s))

def apply_runtime_config(s):
    active_opacity = safe_num(s.get("hyprActiveOpacity"), 1.0)
    inactive_opacity = safe_num(s.get("hyprInactiveOpacity"), 1.0)
    fullscreen_opacity = safe_num(s.get("hyprFullscreenOpacity"), 1.0)

    run_hypr("keyword", "general:gaps_in", safe_int(s.get("hyprGaps"), 5))
    run_hypr("keyword", "general:gaps_out", safe_int(s.get("hyprGaps"), 5))
    run_hypr("keyword", "general:border_size", safe_int(s.get("hyprBorder"), 2))
    run_hypr("keyword", "decoration:rounding", safe_int(s.get("hyprRounding"), 5))
    run_hypr("keyword", "decoration:active_opacity", active_opacity)
    run_hypr("keyword", "decoration:inactive_opacity", inactive_opacity)
    run_hypr("keyword", "decoration:fullscreen_opacity", fullscreen_opacity)
    run_hypr("keyword", "decoration:shadow:range", safe_int(s.get("hyprShadowRange"), 4))
    run_hypr("keyword", "decoration:blur:enabled", lua_bool(s.get("hyprBlurEnabled"), True))
    run_hypr("keyword", "decoration:blur:size", safe_int(s.get("hyprBlurSize"), 5))
    run_hypr("keyword", "decoration:blur:noise", safe_num(s.get("hyprBlurNoise"), 0.0))
    run_hypr("keyword", "decoration:blur:vibrancy", safe_num(s.get("hyprBlurVibrancy"), 0.16))
    run_hypr("keyword", "decoration:blur:contrast", safe_num(s.get("hyprBlurContrast"), 1.0))
    run_hypr("keyword", "decoration:blur:brightness", safe_num(s.get("hyprBlurBrightness"), 1.0))
    run_hypr("keyword", "decoration:blur:xray", lua_bool(s.get("hyprBlurXray"), False))

    global_filter = str(s.get("filterGlobal", "false")).lower() == "true"
    terminal_filter = str(s.get("filterTerminal", "true")).lower() == "true"
    browser_filter = str(s.get("filterBrowser", "false")).lower() == "true"

    run_hypr("keyword", "windowrule", "match:class .*, opacity 1.0 1.0")
    if global_filter:
        run_hypr("keyword", "windowrule", f"match:class .*, opacity {active_opacity} {inactive_opacity}")
    else:
        if terminal_filter:
            run_hypr("keyword", "windowrule", f"match:class kitty, opacity {active_opacity} {inactive_opacity}")
        if browser_filter:
            for klass in ("firefox", "zen", "brave-browser"):
                run_hypr("keyword", "windowrule", f"match:class {klass}, opacity {active_opacity} {inactive_opacity}")
    run_hypr("keyword", "windowrule", f"match:fullscreen 1, opacity {fullscreen_opacity} {fullscreen_opacity}")

def write_lua(s):
    active_opacity = safe_num(s.get("hyprActiveOpacity"), 1.0)
    inactive_opacity = safe_num(s.get("hyprInactiveOpacity"), 1.0)
    fullscreen_opacity = safe_num(s.get("hyprFullscreenOpacity"), 1.0)
    global_filter = str(s.get("filterGlobal", "false")).lower() == "true"
    terminal_filter = str(s.get("filterTerminal", "true")).lower() == "true"
    browser_filter = str(s.get("filterBrowser", "false")).lower() == "true"

    rules = []
    if global_filter:
        rules.append(f'"match:class .*, opacity {active_opacity} {inactive_opacity}"')
    else:
        if terminal_filter:
            rules.append(f'"match:class kitty, opacity {active_opacity} {inactive_opacity}"')
        if browser_filter:
            rules.append(f'"match:class firefox, opacity {active_opacity} {inactive_opacity}"')
            rules.append(f'"match:class zen, opacity {active_opacity} {inactive_opacity}"')
            rules.append(f'"match:class brave-browser, opacity {active_opacity} {inactive_opacity}"')
    rules.append(f'"match:fullscreen 1, opacity {fullscreen_opacity} {fullscreen_opacity}"')
    windowrules = ",\n        ".join(rules)
    texture_id = s.get("activeTexture", "none")
    shader_backend = str(s.get("shaderBackend", "darkwindow")).lower()
    use_darkwindow = texture_id != "none" and shader_backend in ("darkwindow", "advanced")
    darkwindow_lua = ""
    if use_darkwindow:
        darkwindow_lua = f"""

if hl.plugin ~= nil and hl.plugin.darkwindow ~= nil then
    hl.plugin.darkwindow.load_shader("visualfx_vitral", {{
        path = "{ACTIVE_DARKWINDOW_SHADER}",
        introduces_transparency = true,
    }})
    hl.window_rule({{
        match = {{ class = "kitty" }},
        ["darkwindow:shade"] = "visualfx_vitral",
    }})
end
"""

    lua_content = f"""
-- AUTO GENERATED BY VISUALFX - DO NOT EDIT
hl.config({{
    decoration = {{
        rounding = {safe_int(s.get('hyprRounding'), 5)},
        active_opacity = {active_opacity},
        inactive_opacity = {inactive_opacity},
        fullscreen_opacity = {fullscreen_opacity},
        screen_shader = "{ACTIVE_SHADER if s.get('activeTexture', 'none') != 'none' and str(s.get('shaderGlobal', 'false')).lower() == 'true' else ''}",
        shadow_range = {safe_int(s.get('hyprShadowRange'), 4)},
        blur = {{
            enabled = {lua_bool(s.get('hyprBlurEnabled'), True)},
            size = {safe_int(s.get('hyprBlurSize'), 5)},
            noise = {safe_num(s.get('hyprBlurNoise'), 0.0)},
            vibrancy = {safe_num(s.get('hyprBlurVibrancy'), 0.16)},
            contrast = {safe_num(s.get('hyprBlurContrast'), 1.0)},
            brightness = {safe_num(s.get('hyprBlurBrightness'), 1.0)},
            xray = {lua_bool(s.get('hyprBlurXray'), False)}
        }}
    }},
    general = {{
        gaps_in = {safe_int(s.get('hyprGaps'), 5)},
        gaps_out = {safe_int(s.get('hyprGaps'), 5)},
        border_size = {safe_int(s.get('hyprBorder'), 2)}
    }},
    windowrules = {{
        {windowrules}
    }}
}})
{darkwindow_lua}
"""
    with open(LUA_FILE, "w") as f:
        f.write(lua_content)

def write_conf(s):
    active_opacity = safe_num(s.get("hyprActiveOpacity"), 1.0)
    inactive_opacity = safe_num(s.get("hyprInactiveOpacity"), 1.0)
    fullscreen_opacity = safe_num(s.get("hyprFullscreenOpacity"), 1.0)
    texture_id = s.get("activeTexture", "none")
    shader_backend = str(s.get("shaderBackend", "darkwindow")).lower()
    use_darkwindow = texture_id != "none" and shader_backend in ("darkwindow", "advanced")

    rules = []
    if str(s.get("filterGlobal", "false")).lower() == "true":
        rules.append(f"windowrule = opacity {active_opacity} {inactive_opacity}, match:class .*")
    else:
        if str(s.get("filterTerminal", "true")).lower() == "true":
            rules.append(f"windowrule = opacity {active_opacity} {inactive_opacity}, match:class kitty")
        if str(s.get("filterBrowser", "false")).lower() == "true":
            for klass in ("firefox", "zen", "brave-browser"):
                rules.append(f"windowrule = opacity {active_opacity} {inactive_opacity}, match:class {klass}")
    rules.append(f"windowrule = opacity {fullscreen_opacity} {fullscreen_opacity}, match:fullscreen true")

    darkwindow_conf = ""
    if use_darkwindow:
        darkwindow_conf = f"""
plugin:darkwindow {{
    shader[visualfx_vitral] {{
        path = {ACTIVE_DARKWINDOW_SHADER}
        introduces_transparency = true
    }}
}}

windowrule = darkwindow:shade visualfx_vitral, match:class kitty
"""

    conf_content = f"""# AUTO GENERATED BY VISUALFX - DO NOT EDIT
general {{
    gaps_in = {safe_int(s.get('hyprGaps'), 5)}
    gaps_out = {safe_int(s.get('hyprGaps'), 5)}
    border_size = {safe_int(s.get('hyprBorder'), 2)}
}}

decoration {{
    rounding = {safe_int(s.get('hyprRounding'), 5)}
    active_opacity = {active_opacity}
    inactive_opacity = {inactive_opacity}
    fullscreen_opacity = {fullscreen_opacity}
    screen_shader = {ACTIVE_SHADER if texture_id != 'none' and str(s.get('shaderGlobal', 'false')).lower() == 'true' else ''}
    blur {{
        enabled = {lua_bool(s.get('hyprBlurEnabled'), True)}
        size = {safe_int(s.get('hyprBlurSize'), 5)}
        noise = {safe_num(s.get('hyprBlurNoise'), 0.0)}
        vibrancy = {safe_num(s.get('hyprBlurVibrancy'), 0.16)}
        contrast = {safe_num(s.get('hyprBlurContrast'), 1.0)}
        brightness = {safe_num(s.get('hyprBlurBrightness'), 1.0)}
        xray = {lua_bool(s.get('hyprBlurXray'), False)}
    }}
    shadow {{
        range = {safe_int(s.get('hyprShadowRange'), 4)}
    }}
}}

{chr(10).join(rules)}
{darkwindow_conf}
"""
    with open(CONF_FILE, "w") as f:
        f.write(conf_content)

def apply_terminal_colors(s):
    bg = s.get("termColorBackground", "#000000")
    fg = s.get("termColorForeground", "#ffffff")
    
    # Defesa contra valores corrompidos do QML
    if bg == "undefined" or not bg: bg = "#000000"
    if fg == "undefined" or not fg: fg = "#ffffff"
    
    log(f"Applying Terminal Colors (File Method): BG={bg}, FG={fg}")
    
    # Caminho para o arquivo de cores isolado
    conf_path = os.path.expanduser("~/.config/kitty/visualfx-colors.conf")
    
    try:
        # 1. Escreve as cores no arquivo de include
        with open(conf_path, "w") as f:
            f.write(f"background {bg}\n")
            f.write(f"foreground {fg}\n")
        
        # 2. Tenta recarregar via comando oficial (mais forte que sinal)
        # Usamos o caminho completo para o config
        subprocess.run(["kitten", "@", "set-colors", "--all", "--configured", conf_path], capture_output=True)
        
        # 3. Envia sinal SIGUSR1 como fallback redundante
        subprocess.run(["pkill", "-USR1", "kitty"], capture_output=True)
        
        log("Terminal color sync success.")
    except Exception as e:
        log(f"Terminal color sync (File Method) failed: {str(e)}")

def main():
    if len(sys.argv) < 3: return
    
    raw_args = sys.argv[2].split(',')
    s = {}
    for a in raw_args:
        if '=' in a:
            k, v = a.split('=', 1)
            s[k] = v

    active_texture = s.get('activeTexture', 'none')
    write_shader_files(active_texture, s)
    write_lua(s)
    write_conf(s)

    # Recarrega primeiro; em seguida aplica runtime para não perder efeito
    # quando o arquivo isolado ainda não estiver referenciado pela config base.
    run_hypr("reload")
    apply_runtime_config(s)
    apply_shader(active_texture, s)
    apply_terminal_colors(s)
    log("Sync & Reload Complete.")

if __name__ == "__main__":
    main()
