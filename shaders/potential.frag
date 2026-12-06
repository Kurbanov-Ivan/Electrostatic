#version 460 core
#include <flutter/runtime_effect.glsl>

uniform float u_scale;

uniform float u_countObjects;

uniform float data[256];

out vec4 fragColor;

float getPointPotential(vec2 pos,float x,float y,float q){
  return q/length(pos-vec2(x,y));
}
float getLinePotential(vec2 point,vec2 pos,vec2 size,float q){
  if(length(size)<0.0001)return getPointPotential(point,pos.x,pos.y,q);
  vec2 r = pos-point;
  vec2 r2 = r+size;
  float sizeL = length(size);
  if(abs(dot(size,r)/sizeL/length(r))>=0.9999){
    float d = min(distance(point,pos),distance(point,pos+size));
    return q*log(1.0+sizeL/d)/sizeL;
  }
  float ln = log(abs((sizeL*length(r2)+size.x*(size.x+r.x)+size.y*(size.y+r.y))/(sizeL*length(r)+dot(size,r))));
  ln/=sizeL;
  ln*=q;
  return ln;
}
float getSpherePotential(vec2 point,vec2 pos,float r,float q){
  float d = length(point-pos);
  if(d<=r){
    return q/r;
  }
  return q/d;
}
float getPotential(vec2 pos){
  float potential = 0.0;
  int type;
  int offset = 0;
  for(int i = 0;i < 256;i++){
    if(i>=round(u_countObjects))break;
    type = int(data[offset]);
    if(type==0){
      potential+=getPointPotential(pos,data[offset+1],data[offset+2],data[offset+3]);
      offset+=4;
    }else if(type==1){
      potential+=getLinePotential(pos,vec2(data[offset+1],data[offset+2]),vec2(data[offset+3],data[offset+4]),data[offset+5]);
      offset+=6;
    }else if(type==2){
      potential+=getSpherePotential(pos,vec2(data[offset+1],data[offset+2]),data[offset+3],data[offset+4]);
      offset+=5;
    }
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