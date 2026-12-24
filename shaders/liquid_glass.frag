#include <flutter/runtime_effect.glsl>

uniform vec2 uSize; // size of the backdrop, set by the engine
uniform vec4 uRect; // the glass in physical pixels
uniform float uRadius;
uniform float uDpr;
uniform vec4 uTint;
uniform sampler2D uTexture;

out vec4 fragColor;

vec3 pixel(vec2 pos) {
  vec2 uv = clamp(pos / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uTexture, uv).rgb;
}

// Blends the four pixels around [pos]. The backdrop is read without any
// smoothing of its own, which turns bent letters into stair steps.
vec3 behind(vec2 pos) {
  vec2 corner = floor(pos - 0.5) + 0.5;
  vec2 f = pos - corner;
  return mix(
      mix(pixel(corner), pixel(corner + vec2(1.0, 0.0)), f.x),
      mix(pixel(corner + vec2(0.0, 1.0)), pixel(corner + vec2(1.0, 1.0)), f.x),
      f.y);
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
  // One smooth lens all around, with a slope below one so that nothing folds
  // back, and a slight magnification that runs through the whole pane.
  vec2 bend = -p * 0.05 - normal * pow(rim, 2.2) * band * 0.3;
  vec2 split = normal * pow(rim, 2.2) * band * 0.0028;
  vec3 color = vec3(
      behind(pos + bend - split).r,
      behind(pos + bend).g,
      behind(pos + bend + split).b);

  // An even tint, a little stronger where the background would compete with
  // the text: bright things behind dark glass, dark things behind light glass.
  vec3 weights = vec3(0.299, 0.587, 0.114);
  float light = dot(color, weights);
  float compete = dot(uTint.rgb, weights) < 0.5 ? light : 1.0 - light;
  float tint = uTint.a + 0.14 * compete - 0.18 * smoothstep(0.15, 1.0, rim);
  color = mix(color, uTint.rgb, tint);

  // A thin outline, strongest at the top left and bottom right.
  float facing = abs(dot(normal, vec2(0.6, 0.8)));
  float line = clamp(distance / uDpr + 1.4, 0.0, 1.0);
  color += line * (0.06 + 0.38 * facing * facing);
  // Reflections along the top and bottom edges.
  float side = p.x / extent.x;
  float along = pow(max(1.0 - side * side, 0.0001), 0.7);
  float top = max(-normal.y, 0.0);
  float bottom = max(normal.y, 0.0);
  color += exp(distance / (5.0 * uDpr)) * along *
      (0.22 * top * top + 0.15 * bottom * bottom);
  float second = (distance + 7.0 * uDpr) / (1.2 * uDpr);
  color += exp(-second * second) * along * normal.y * normal.y * 0.07;
  fragColor = vec4(color, 1.0);
}
