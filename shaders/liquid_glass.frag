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

// A little frost, so that text on the glass stays readable.
vec3 frost(vec2 pos) {
  float r = 3.0 * uDpr;
  float d = r * 0.7;
  return behind(pos) * 0.2 +
      (behind(pos + vec2(r, 0.0)) + behind(pos - vec2(r, 0.0)) +
       behind(pos + vec2(0.0, r)) + behind(pos - vec2(0.0, r))) * 0.12 +
      (behind(pos + vec2(d, d)) + behind(pos - vec2(d, d)) +
       behind(pos + vec2(d, -d)) + behind(pos - vec2(d, -d))) * 0.08;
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
  float band = 30.0 * uDpr;
  float rim = clamp(1.0 + distance / band, 0.0, 1.0);
  // The lens: flat in the middle, bending hard towards the edge.
  vec2 bend = -normal * rim * rim * rim * band * 1.4;
  vec3 color = frost(pos + bend);
  // Colours part slightly where the glass bends most.
  color.r = mix(color.r, behind(pos + bend * 1.18).r, rim);
  color.b = mix(color.b, behind(pos + bend * 0.82).b, rim);
  color = mix(color, uTint.rgb, uTint.a);
  // Light catches the rim, most at the top left and bottom right.
  float shine = pow(rim, 10.0) *
      (0.12 + 0.45 * abs(dot(normal, vec2(0.6, 0.8))));
  fragColor = vec4(color + shine, 1.0);
}
