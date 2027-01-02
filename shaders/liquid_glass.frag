#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// 前两项由引擎自动填写：输入图像尺寸和内容
uniform vec2 uSize;
// 玻璃在屏幕上的位置和尺寸（物理像素）
uniform vec4 uRect;
// 上边两角、下边两角的圆角半径
uniform vec2 uRadii;
uniform float uDpr;
// 明暗适配：正数是浅色面板的亮度下限，负数是深色面板的亮度上限，0 不处理
uniform float uTone;
uniform sampler2D uTexture;

out vec4 fragColor;

vec4 sampleAt(vec2 p, vec2 origin) {
  vec2 uv = clamp((p + origin) / uSize, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uTexture, uv);
}

vec3 adapt(vec3 color, float alpha) {
  // 提高饱和度，避免发灰
  float gray = dot(color, vec3(0.299, 0.587, 0.114));
  color = mix(vec3(gray), color, 1.35);

  // 仿 iOS：不靠厚白底，只压缩背景的明暗范围。亮度挪到可读区间，颜色保留
  float lum = dot(color, vec3(0.299, 0.587, 0.114));
  if (uTone > 0.0) {
    float target = uTone * alpha + (1.0 - uTone) * lum;
    return vec3(target) + (color - vec3(lum)) * 0.8;
  } else if (uTone < 0.0) {
    return color * -uTone;
  }
  return color;
}

void main() {
  // 输入比玻璃大时是整屏坐标，否则是玻璃自身坐标
  vec2 origin = vec2(0.0);
  if (uSize.x > uRect.z + 2.0 || uSize.y > uRect.w + 2.0) {
    origin = uRect.xy;
  }
  vec2 p = FlutterFragCoord().xy - origin;
  vec2 halfSize = uRect.zw * 0.5;
  vec2 c = p - halfSize;
  float radius = min(c.y < 0.0 ? uRadii.x : uRadii.y, min(halfSize.x, halfSize.y));

  // 圆角矩形的有向距离和法线
  vec2 q = abs(c) - (halfSize - radius);
  float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
  float bezel = min(22.0 * uDpr, min(halfSize.x, halfSize.y));

  // 大面板的绝大部分像素在折射带以内：只需采样一次，不用算色散和高光
  if (dist < -max(bezel, 4.0 * uDpr)) {
    vec4 s = sampleAt(p - c * 0.015, origin);
    fragColor = vec4(clamp(adapt(s.rgb, s.a), 0.0, s.a), s.a);
    return;
  }

  vec2 n;
  if (q.x > 0.0 && q.y > 0.0) {
    n = normalize(q);
  } else if (q.x > q.y) {
    n = vec2(1.0, 0.0);
  } else {
    n = vec2(0.0, 1.0);
  }
  n *= vec2(c.x < 0.0 ? -1.0 : 1.0, c.y < 0.0 ? -1.0 : 1.0);

  // 折射：越靠边弯得越厉害，中心只有很轻的放大
  float t = clamp(1.0 + dist / bezel, 0.0, 1.0);
  float bend = t * t * t;
  vec2 offset = -n * bend * bezel * 0.9 - c * 0.015;

  // 边缘轻微色散
  float spread = 0.10 * bend;
  // 淡入淡出时可能采不到背景（全透明），要保留透明度，否则会闪黑
  float alpha = sampleAt(p + offset, origin).a;
  vec3 color;
  color.r = sampleAt(p + offset * (1.0 + spread), origin).r;
  color.g = sampleAt(p + offset, origin).g;
  color.b = sampleAt(p + offset * (1.0 - spread), origin).b;

  color = adapt(color, alpha);

  // 高光：左上强、右下弱，不做整圈白边
  float ang = atan(n.y, n.x);
  // 角度差要绕圈计算：atan 在左边框中点从 -π 跳到 π，直接相减会断层
  float a = atan(sin(ang + 2.38), cos(ang + 2.38)) / 0.75;
  float b = atan(sin(ang - 0.76), cos(ang - 0.76)) / 0.75;
  float light = exp(-a * a) * 0.95 + exp(-b * b) * 0.65;
  float h = (dist + 1.0 * uDpr) / (0.9 * uDpr);
  float hairline = exp(-h * h);
  float glow = bend * 0.22;
  color = mix(color, vec3(alpha),
              clamp(hairline * (0.18 + light) + glow * light, 0.0, 0.85));

  fragColor = vec4(clamp(color, 0.0, alpha), alpha);
}
