import "package:flutter/material.dart";
import "physics.dart";
import "dart:ui";
import "physicObjects.dart";

//отрисовка симуляции на экране
class PhysicVisualizer extends StatelessWidget{
  PhysicSimulation physic;
  PhysicVisualizer(this.physic);
  
  @override
  Widget build(BuildContext context){
    return CustomPaint(
      size:Size.infinite,
      painter:PhysicVisualizerPainter(physic)
    );
  }
}

class PhysicVisualizerPainter extends CustomPainter{
  int countLines = 50;
  PhysicSimulation physic;
  PhysicVisualizerPainter(this.physic):super(repaint:physic);
  
  @override
  void paint(Canvas canvas,Size size){
    physic.scale = size.width;
    physic.sizeY = size.height/size.width;
    if(!physic.shadersLoaded)return;

    if(physic.objects.length==0){
      Paint paint = Paint();
      paint.color = const Color.fromARGB(255,255,255,255);
      canvas.drawRect(Offset.zero & size,paint);
      physic.paint(canvas,size);
      return;
    }

    if(physic.viewMode==ViewMode.strength){
      Paint paint = Paint();
      paint.color = Color.fromARGB(255,255,255,255);
      canvas.drawRect(Offset(0,0) & size,paint);
      paint.color = const Color.fromARGB(255,0,0,0);
      paint.strokeWidth = 0.1;
      late  Offset s;
      for(int y = 0;y < countLines*size.height/size.width;y++){
        for(int x = 0;x < countLines;x++){
          s = physic.getStrength(x/countLines,y/countLines)*0.01;
          if(s.distance>0.03)s*=0.03/s.distance;
          canvas.drawLine(Offset(x/countLines*size.width,y/countLines*size.width),Offset(x/countLines*size.width,y/countLines*size.width)+s*size.width,paint);
        }
      }
    }else{
      physic.shader.setFloat(0,size.width);
      physic.shader.setFloat(1,physic.objects.length.toDouble());

      sendObjects(physic.shader,2);
  
      //отрисовка
      Paint paint = Paint();
      paint.shader = physic.shader;
      canvas.drawRect(const Offset(0,0) & size,paint);
    }
    
    if(physic.showPotential){
      Paint paint = Paint();
      paint.shader = physic.testPotentialLineShader;
      sendObjects(physic.testPotentialLineShader,4);
      for(var obj in physic.testObjects){
        physic.testPotentialLineShader.setFloat(0,size.width);
        physic.testPotentialLineShader.setFloat(1,physic.objects.length.toDouble());
        physic.testPotentialLineShader.setFloat(2,obj.pos.dx);
        physic.testPotentialLineShader.setFloat(3,obj.pos.dy);

        canvas.drawRect(Offset.zero & size,paint);
      }
    }
    
    physic.paint(canvas,size);
  }

  void sendObjects(FragmentShader shader,int offset){
    for(var obj in physic.objects){
      if(obj is ElectrostaticPoint){
        shader.setFloat(offset,0);
        shader.setFloat(offset+1,obj.x);
        shader.setFloat(offset+2,obj.y);
        shader.setFloat(offset+3,obj.q);
        offset+=4;
      }else if(obj is ElectrostaticLine){
        shader.setFloat(offset,1);
        shader.setFloat(offset+1,obj.point1.dx);
        shader.setFloat(offset+2,obj.point1.dy);
        shader.setFloat(offset+3,obj.point2.dx-obj.point1.dx);
        shader.setFloat(offset+4,obj.point2.dy-obj.point1.dy);
        shader.setFloat(offset+5,obj.q);
        offset+=6;
      }else if(obj is ElectrostaticSphere){
        shader.setFloat(offset,2);
        shader.setFloat(offset+1,obj.pos.dx);
        shader.setFloat(offset+2,obj.pos.dy);
        shader.setFloat(offset+3,obj.r);
        shader.setFloat(offset+4,obj.q);
        offset+=5;
      }
    }
  }

  @override
  bool shouldRepaint(_){
    return true;
  }
}