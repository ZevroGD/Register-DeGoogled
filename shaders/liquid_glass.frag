#include <flutter/runtime_effect.glsl>

uniform vec2 uSize; // size of the backdrop, set by the engine
uniform vec4 uRect; // the glass in physical pixels
uniform float uRadius;
uniform float uDpr;
uniform vec4 uTint;
uniform sampler2D uTexture;

out vec4 fragColor;

vec3 behind(vec2 pos) {
  vec2 uv = clamp(pos / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uTexture, uv).rgb;
}

// A light frost: samples on a spiral, so that no copy of a letter stands out.
vec3 frost(vec2 pos, float radius) {
  vec3 sum = vec3(0.0);
  for (int i = 0; i < 24; i++) {
    float turn = float(i) * 2.39996323; // the golden angle
    float reach = sqrt((float(i) + 0.5) / 24.0) * radius;
    sum += behind(pos + vec2(cos(turn), sin(turn)) * reach);
  }
  return sum / 24.0;
}

// Distance to the edge of the rounded rectangle, negative inside.
float edge(vec2 p, vec2 extent) {
  vec2 q = abs(p) - extent + uRadius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - uRadius;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 extent = uRect.zw * 0.5;
  vec2 p = pos - uRect.xy - extent;
  float distance = edge(p, extent);
  if (distance > 0.0) {
    fragColor = vec4(behind(pos), 1.0);
    return;
  }
  vec2 normal = normalize(vec2(
      edge(p + vec2(1.0, 0.0), extent) - edge(p - vec2(1.0, 0.0), extent),
      edge(p + vec2(0.0, 1.0), extent) - edge(p - vec2(0.0, 1.0), extent)) +
      vec2(0.00001));
  float band = 24.0 * uDpr;
  float rim = clamp(1.0 + distance / band, 0.0, 1.0);
  // The lens. It never moves faster than the eye moves across it (the
  // slope stays below one), or the picture folds back and mirrors itself.
  vec2 bend = -normal * rim * rim * band * 0.35;
  // Clear towards the edge, frosted where the text is.
  vec3 color = frost(pos + bend, mix(4.5, 0.8, rim) * uDpr);
  color = mix(color, uTint.rgb, uTint.a * (1.0 - 0.5 * rim));
  // A thin bright line, strongest at the top left and bottom right.
  float facing = abs(dot(normal, vec2(0.6, 0.8)));
  float line = smoothstep(-1.6 * uDpr, -0.4 * uDpr, distance);
  color += line * (0.10 + 0.45 * facing * facing);
  // And a soft sheen just inside it.
  color += pow(rim, 4.0) * 0.07 * facing;
  // A hint of colour on the lower edge, as light splits there.
  float split = smoothstep(-3.0 * uDpr, -1.0 * uDpr, distance) *
      max(normal.y, 0.0);
  color += split * 0.10 * sin(pos.x / (40.0 * uDpr) + vec3(0.0, 2.1, 4.2));
  fragColor = vec4(color, 1.0);
}
