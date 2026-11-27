import "package:flutter/materila.dart";
import "dart:ui";

class SimulationViewer extends CustomPainter{
  late FragmentShader potentialShader;

  bool shadersLoadFinished = false;
  
  SimulationViewer(){
    loadShaders();
  }

  void loadShaders() async {
    FragmentProgram potentialProgram = await FragmentProgram.fromAsset("shaders/potential.glsl");
    potentialShader = potentialProgram.fragmentShader();
    shadersLoadFinished = true;
  }
  
  @override
  void paint(Canvas canvas,Size size){
    Paint paint = Paint();
    if(shadersLoadFinished){
      paint.shader = potentialShader;
    }

    canvas.drawRect(Offset.zero & size,paint);
  }

  @override
  bool shouldRepaint(_){
    return true;
  }
}