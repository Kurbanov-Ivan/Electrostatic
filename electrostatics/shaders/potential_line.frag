#version 460 core
#include <flutter/runtime_effect.glsl>

uniform float u_scale;

uniform float u_countObjects;

uniform float data[256];

vec4 color1 = vec4(0.0,0.0,1.0,1.0);
vec4 color2 = vec4(1.0,0.0,0.0,1.0);

float step = 0.07;

out vec4 fragColor;

float getVerticalLine(float n){
	return float(floor(n/step))*step;
}

int differentStep(float p1,float p2){
	if(abs(getVerticalLine(max(p1,p2))-min(p1,p2))<=abs(p1-p2)){
		return 1;
	}
	return 0;
}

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

void main(void) {
  vec2 pos = FlutterFragCoord().xy/u_scale;

	float p = getPotential(pos);
	float p1 = getPotential(vec2(pos.x,pos.y-0.0005));
	float p2 = getPotential(vec2(pos.x+0.0005,pos.y));
	float p3 = getPotential(vec2(pos.x,pos.y+0.0005));
	float p4 = getPotential(vec2(pos.x-0.0005,pos.y));


	if(differentStep(p,p1)==1 || differentStep(p,p2)==1 || differentStep(p,p3)==1 || differentStep(p,p4)==1){
		fragColor = vec4(0.0,0.0,0.0,1.0);
	}else{
		fragColor = vec4(1.0,1.0,1.0,1.0);
	}
}