import "package:flutter/material.dart";
import "physics.dart";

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

  PhysicSimulation physic;
  PhysicVisualizerPainter(this.physic):super(repaint:physic);
  
  @override
  void paint(Canvas canvas,Size size){
    physic.scale = size.width;
    if(!physic.shadersLoaded)return;

    if(physic.viewMode==ViewMode.strange){
      Paint paint = Paint();
      paint.color = const Color.fromARGB(255,0,0,0);
      paint.strokeWidth = const 1;

     late  Offset s;
      for(int y = 0;y < 100*size.height/size.width;y++){
        for(int x = 0;x < 100;x++){
          s = physic.getStrength(x/100,y/100)*size.width*0.01;
          paint.drawLine(Offset(x/100*size.width,y/100*size.width),Offset(x/100*size.width,y/100*size.width)+s,paint);
        }
      }
    }else{
      physic.shader.setFloat(0,size.width);//ширина экрана
      
      physic.shader.setFloat(1,physic.objects.length.toDouble());//количество объектов
      //отправка объектов
      int offset = 2;
      for(var obj in physic.objects){
        if(obj is ElectrostaticPoint){
          physic.shader.setFloat(offset,0);
          physic.shader.setFloat(offset+1,obj.x);
          physic.shader.setFloat(offset+2,obj.y);
          physic.shader.setFloat(offset+3,obj.q);
          offset+=4;
        }
      }
  
      //отрисовка
      Paint paint = Paint();
      paint.shader = physic.shader;
      canvas.drawRect(const Offset(0,0) & size,paint);
  
      physic.paint(canvas,size);
    }
  }

  @override
  bool shouldRepaint(_){
    return true;
  }
}