#version 460 core
#include <flutter/runtime_effect.glsl>

out vec4 fragColor;

void main() {
  // Получаем текущие координаты пикселя во Flutter
  vec2 uv = FlutterFragCoord().xy / 1000.0;

  fragColor = vec4(uv.x,uv.y,1.0, 1.0);
}
