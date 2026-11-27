import "package:flutter/material.dart";
import "dart:ui";

enum EditMode{move, edit, add}
enum ViewMode{strange, potentialLine, potential}

//вся физика и данные о симуляцие здесь 
class PhysicSimulation extends ChangeNotifier{
  late FragmentShader potentialShader;
  late FragmentShader potentialLineShader;
  late FragmentShader shader;
  bool shadersLoaded = false;

  List<ElectrostaticObject> objects = [];

  double scale = 1;
  
  EditMode editMode = EditMode.move;
  int selectObject = -1;
  Offset objectOffset = const Offset(0,0);

  //mode
  ViewMode viewMode = ViewMode.strange;

  PhysicSimulation(){
    objects.add(ElectrostaticPoint(0.5,0.1,0.05));
    objects.add(ElectrostaticPoint(0.3,0.6,0.05));
    objects.add(ElectrostaticPoint(0.7,0.5,-0.05));
  }

  void startMove(Offset mouse){
    mouse/=scale;
    
    selectObject = findObject(mouse);
    objectOffset = mouse-objects[selectObject].getPosition();
    
    notifyListeners();
  }
  void updateMove(Offset mouse){
    if(selectObject==-1)return;
    mouse/=scale;

    objects[selectObject].setPosition(mouse-objectOffset);

    notifyListeners();
  }
  void stopMove(){
    objects.add(objects.removeAt(selectObject));
    selectObject = -1;
    notifyListeners();
  }

  void updateMode(){
    
  }

  Offset getStrength(double x,double y){
    Offset s = const Offset(0,0);
    for(var obj in objects){
      s+=obj.getStrength(x,y);
    }
  }

  int findObject(Offset mouse){
    int selectObject = -1;
    late ElectrostaticObject obj;
    for(int i = objects.length-1;i>=0;i--){
      obj = objects[i];
      if(obj.isPressed(mouse)){
        selectObject = i;
        break;
      }
    }
    return selectObject;
  }

  void loadShaders() async {
    FragmentProgram program = await FragmentProgram.fromAsset("shaders/potential.frag");
    potentialShader = program.fragmentShader();
    program = await FragmentProgram.fromAsset("shaders/potential_line.frag");
    potentialLineShader = program.fragmentShader();

    shader = potentialLineShader;
    shadersLoaded = true;
    notifyListeners();
  }

  void addObject(ElectrostaticObject obj){
    objects.add(obj);
    notifyListeners();
  }

  void paint(Canvas canvas, Size size){
    for(int i = 0;i < objects.length;i++){
      if(i==selectObject)continue;
      objects[i].paint(canvas,size);
    }
    if(selectObject!=-1)objects[selectObject].paint(canvas,size);
  }

  void setViewMode(ViewMode mode){
    viewMode = mode;
    if(mode==ViewMode.potential){
      shader = potentialShader;
    }else if(mode==ViewMode.potentialLine){
      shadet = potentialLineShader;
    }
    notifyListeners();
  }
}

abstract class ElectrostaticObject{
  bool isPressed(Offset mouse);

  Offset getStrength(double x,double y);

  void paint(Canvas canvas,Size size);
  
  Offset getPosition();
  void setPosition(Offset pos);
}
class ElectrostaticPoint implements ElectrostaticObject{
  double x,y,q;
  ElectrostaticPoint(this.x,this.y,this.q);

  @override
  bool isPressed(Offset mouse){
    return (Offset(x,y)-mouse).distance<0.05;
  }

  @override
  Offset getStrength(double px,double py){
    Offset v = Offset(px-x,py-y);
    double r = v.distance;
    v*=q/(r*r*r);
    return v;
  }

  @override
  void paint(Canvas canvas,Size size){
    Paint paint = Paint();
    
    if(q>0){
      paint.color = const Color.fromARGB(255,255,0,0);
    }else if(q<0){
      paint.color = const Color.fromARGB(255,0,0,255);
    }else{
      paint.color = const Color.fromARGB(255,128,128,128);
    }
    canvas.drawCircle(Offset(x*size.width,y*size.width),0.02*size.width,paint);
    
    paint.style = PaintingStyle.stroke;
    paint.color = Color.fromARGB(255,0,0,0);
    canvas.drawCircle(Offset(x*size.width,y*size.width),0.02*size.width,paint);
  }

  @override
  Offset getPosition(){
    return Offset(x,y);
  }
  @override
  void setPosition(Offset pos){
    x = pos.dx;
    y = pos.dy;
  }
}