#version 460 core
#include <flutter/runtime_effect.glsl>

uniform float u_scale;

uniform float u_countObjects;

uniform float data[256];

out vec4 fragColor;

float getPointPotential(vec2 pos,float x,float y,float q){
  return q/length(pos-vec2(x,y));
}
float getPotential(vec2 pos){
  float potential = 0.0;
  int type;
  int offset = 0;
  for(int i = 0;i < 256;i++){
    type = int(data[offset]);
    if(type==0){
      potential+=getPointPotential(pos,data[offset+1],data[offset+2],data[offset+3]);
      offset+=4;
    }
    if(i>=int(u_countObjects))break;
  }
  return potential;
}

vec3 gradient(float a){
  vec3 blue = vec3(0.0,0.0,1.0);
  vec3 red = vec3(1.0,0.0,0.0);
  vec3 white = vec3(1.0,1.0,1.0);
  return blue*abs(min(a,0.0))+red*max(a,0.0)+white*(1.0-abs(a));
}

void main(){
  vec2 pos = FlutterFragCoord().xy/u_scale;

  float potential = getPotential(pos);
  vec3 col = gradient(potential);
  fragColor = vec4(col,1.0);
}