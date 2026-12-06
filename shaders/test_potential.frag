
#version 460 core
#include <flutter/runtime_effect.glsl>

uniform float u_scale;

uniform float u_countObjects;
uniform float u_potentialX;
uniform float u_potentialY;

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

int inRange(float n,float a,float b){
	if(min(a,b)<=n && max(a,b)>=n){
		return 1;
	}
	return 0;
}

void main(void) {
  vec2 pos = FlutterFragCoord().xy/u_scale;

  float testP = getPotential(vec2(u_potentialX,u_potentialY));

	float p = getPotential(pos);
	float p1 = getPotential(vec2(pos.x,pos.y-0.0005));
	float p2 = getPotential(vec2(pos.x+0.0005,pos.y));
	float p3 = getPotential(vec2(pos.x,pos.y+0.0005));
	float p4 = getPotential(vec2(pos.x-0.0005,pos.y));

	if(p!=p1 && p!=p2 && p!=p3 && p!=p4 && (inRange(testP,p,p1)==1 || inRange(testP,p,p2)==1 || inRange(testP,p,p3)==1 || inRange(testP,p,p4)==1)){
		fragColor = vec4(0.0,0.0,0.0,1.0);
	}else{
		fragColor = vec4(0.0);
  }
}