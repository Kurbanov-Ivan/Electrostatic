import "package:flutter/material.dart";
import "dart:ui";
import "dart:math";
import "interface.dart";
import "examples.dart";

enum EditMode{move, edit, add}
enum ViewMode{strength, potentialLine, potential}

//вся физика и данные о симуляцие здесь 
class PhysicSimulation extends ChangeNotifier{
  late FragmentShader potentialShader;
  late FragmentShader potentialLineShader;
  late FragmentShader shader;
  late FragmentShader testPotentialLineShader;
  bool shadersLoaded = false;

  List<ElectrostaticObject> objects = [];
  List<ElectrostaticTest> testObjects = [];

  double scale = 1;
  double sizeY = 1;
  double scaleQ = 20;
  
  EditMode editMode = EditMode.move;
  int selectObject = -1;
  Offset objectOffset = const Offset(0,0);
  late ElectrostaticObject createdObject;
  bool moveTestObject = false;

  //mode
  ViewMode viewMode = ViewMode.strength;
  //view
  bool showForce = false;
  bool showStrength = false;
  bool showPotential = false;

  //edit
  double selectQ = 0.0;
  int selectObjectType = 0;

  late GlobalKey<MainInterfaceState> interfaceKey;

  PhysicSimulation(){
    
  }

  void startMove(Offset mouse){
    mouse/=scale;
    
    selectObject = findTestObject(mouse);
    
    if(selectObject==-1){
      selectObject = findObject(mouse);
      objectOffset = mouse-objects[selectObject].getPosition();
      notifyListeners();
      return;
    }
    
    objectOffset = mouse-testObjects[selectObject].pos;
    moveTestObject = true;
    notifyListeners();
  }
  void updateMove(Offset mouse){
    if(selectObject==-1)return;
    mouse/=scale;

    if(moveTestObject){
      testObjects[selectObject].pos = mouse-objectOffset;
      notifyListeners();
      return;
    }

    objects[selectObject].setPosition(mouse-objectOffset);
    notifyListeners();
  }
  void stopMove(){
    if(moveTestObject){
      testObjects.add(testObjects.removeAt(selectObject));
      moveTestObject = false;
      selectObject = -1;
      notifyListeners();
      return;
    }
    objects.add(objects.removeAt(selectObject));
    selectObject = -1;
    notifyListeners();
  }

  void startAddObject(Offset mouse){
    if(objects.length>=63)return;
    mouse/=scale;
    if(selectObjectType==1){
      createdObject = ElectrostaticLine(mouse.dx,mouse.dy,mouse.dx,mouse.dy,selectQ/scaleQ);
      addObject(createdObject);
    }else if(selectObjectType==2){
      createdObject = ElectrostaticSphere(mouse.dx,mouse.dy,0,selectQ/scaleQ);
      addObject(createdObject);
    }
  }
  void updateAddObject(Offset mouse){
    mouse/=scale;
    if(createdObject is ElectrostaticLine){
      (createdObject as ElectrostaticLine).point2 = mouse;
    }else if(createdObject is ElectrostaticSphere){
      (createdObject as ElectrostaticSphere).r = (mouse-(createdObject as ElectrostaticSphere).pos).distance;
    }
    notifyListeners();
  }
  void stopAddObject(Offset mouse){
    mouse/=scale;
    if(selectObjectType==0){
      addObject(ElectrostaticPoint(mouse.dx,mouse.dy,selectQ/scaleQ));
    }else if(selectObjectType==1){
      if(((createdObject as ElectrostaticLine).point2-(createdObject as ElectrostaticLine).point1).distance<0.005){
        objects.removeAt(objects.length-1);
        notifyListeners();
      }
      createdObject = ElectrostaticPoint(0,0,0);
    }else if(selectObjectType==2){
      createdObject = ElectrostaticPoint(0,0,0);
      notifyListeners();
    }else if(selectObjectType==3){
      testObjects.add(ElectrostaticTest(mouse.dx,mouse.dy));
      notifyListeners();
    }
  }

  void startEdit(Offset mouse){
    
  }
  void updateEdit(Offset mouse){
    
  }
  void stopEdit(Offset mouse){
    mouse/=scale;

    selectObject = findTestObject(mouse);
    if(selectObject!=-1){
      notifyListeners();
      moveTestObject = true;
      return;
    }

    selectObject = findObject(mouse);
    
    if(selectObject!=-1){
      interfaceKey.currentState?.setEditSliderValue(objects[selectObject].getQ()*scaleQ);
      notifyListeners();
    }
  }
  void onSelectQ(double q){
    selectQ = q;
    if(selectObject!=-1){
      objects[selectObject].setQ(q/scaleQ);
    }
    notifyListeners();
  }
  void updateViewParametrs(){
    notifyListeners();
  }

  void updateMode(){
    
  }

  Offset getStrength(double x,double y){
    Offset s = const Offset(0,0);
    for(var obj in objects){
      s+=obj.getStrength(x,y);
    }
    return s;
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
  int findTestObject(Offset mouse){
    int selectObject = -1;
    late ElectrostaticTest obj;
    for(int i = testObjects.length-1;i>=0;i--){
      obj = testObjects[i];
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
    /*
    program = await FragmentProgram.fromAsset("shaders/test_potential.frag");
    testPotentialLineShader = program.fragmentShader();
    */
    shader = potentialLineShader;
    shadersLoaded = true;
    notifyListeners();
  }

  void addObject(ElectrostaticObject obj){
    objects.add(obj);
    notifyListeners();
  }
  void deleteObject(){
    if(selectObject!=-1){
      if(moveTestObject){
        moveTestObject = false;
        testObjects.removeAt(selectObject);
      }else{
        objects.removeAt(selectObject);
      }
      selectObject = -1;
      notifyListeners();
    }
  }

  void loadExample(int id){
    loadExamples(this,id);
    notifyListeners();
  }

  void paint(Canvas canvas, Size size){
    for(int i = 0;i < objects.length;i++){
      objects[i].paint(canvas,size);
    }
    for(int i = 0;i < testObjects.length;i++){
      testObjects[i].paint(canvas,size);
    }

    if(moveTestObject){
      if(selectObject!=-1)testObjects[selectObject].paintSelect(canvas,size);
    }else{
      if(selectObject!=-1)objects[selectObject].paintSelect(canvas,size);
    }
    if(showForce){
      for(var obj in objects){
        if(obj is ElectrostaticPoint){
          obj.showForce(canvas,size,getStrength(obj.x,obj.y));
        }
      }
    }
    if(showStrength){
      for(var obj in testObjects){
        obj.showStrength(canvas,size,getStrength(obj.pos.dx,obj.pos.dy));
      }
    }
  }

  void setViewMode(ViewMode mode){
    viewMode = mode;
    selectObject = -1;
    if(mode==ViewMode.potential){
      shader = potentialShader;
    }else if(mode==ViewMode.potentialLine){
      shader = potentialLineShader;
    }
    notifyListeners();
  }
  void switchEditMode(EditMode mode){
    editMode = mode;
    selectObject = -1;
    moveTestObject = false;
  }

  void setInterfaceKey(GlobalKey<MainInterfaceState> key){
    interfaceKey = key;
  }
}

abstract class ElectrostaticObject{
  bool isPressed(Offset mouse);

  Offset getStrength(double x,double y);

  void paint(Canvas canvas,Size size);
  void paintSelect(Canvas canvas,Size size);
  
  Offset getPosition();
  void setPosition(Offset pos);
  void setQ(double q);
  double getQ();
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
    if(r<0.0005)return Offset.zero;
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
  void paintSelect(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.color = const Color.fromARGB(255,0,0,0);
    paint.style = PaintingStyle.stroke;
    canvas.drawRect(Offset((x-0.03)*size.width,(y-0.03)*size.width) & Size(0.06*size.width,0.06*size.width),paint);
  }
  void showForce(Canvas canvas,Size size,Offset e){
    Offset pos = Offset(x,y);
    Paint paint = Paint();
    paint.strokeWidth = 0.005*size.width;
    paint.strokeCap = StrokeCap.round;
    paint.color = const Color.fromARGB(255,0,0,0);

    e*=q;
    if(e.distance>0.065)e*=0.065/e.distance;
    canvas.drawLine(pos*size.width,(pos+e*3)*size.width,paint);

    paint.strokeWidth = 0.002*size.width;
    paint.color = const Color.fromARGB(255,255,255,255);
    canvas.drawLine(pos*size.width,(pos+e*0.3)*size.width,paint);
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
  @override
  void setQ(double q){
    this.q = q;
  }
  @override
  double getQ(){
    return q;
  }
}

class ElectrostaticLine implements ElectrostaticObject{
  late Offset point1,point2;
  late double q;
  ElectrostaticLine(double x1,double y1,double x2,double y2,double q){
    point1 = Offset(x1,y1);
    point2 = Offset(x2,y2);
    this.q = q;
  }
  
  bool isPressed(Offset mouse){
    return getDist(mouse)<0.05;
  }

  Offset getStrength(double x,double y){
    Offset r = Offset(x-point1.dx,y-point1.dy);
    Offset v = point1-point2;
      
    double n = sqrt(pow(v.dx+r.dx,2)+pow(v.dy+r.dy,2));
      
    Offset b1 = Offset(v.dx,v.dy);
    b1*=r.dx*r.dx+r.dy*r.dy;
    Offset a1 = Offset(r.dx,r.dy);
    a1*=r.dot(v);
    b1-=a1;
    b1*=n;
      
    Offset a2 = Offset(r.dx,r.dy);
    a2*=v.dx*r.dx+v.dx*v.dx+v.dy*v.dy+v.dy*r.dy;
    Offset b2 = Offset(v.dx,v.dy);
    b2*=r.dx*r.dx+v.dx*r.dx+v.dy*r.dy+r.dy*r.dy;
    a2-=b2;
    a2*=sqrt(r.dx*r.dx+r.dy*r.dy);
      
    b1+=a2;
    double d = n*sqrt(r.dx*r.dx+r.dy*r.dy)*pow(v.dy*r.dx-v.dx*r.dy,2);
    //if(d<0.0001)return Offset.zero;
    b1/=d;
    b1*=q;
    return b1;
  }

  void paint(Canvas canvas,Size size){
    Paint paint = Paint();

    paint.color = const Color.fromARGB(255,0,0,0);
    paint.strokeWidth = 0.024*size.width;
    paint.strokeCap = StrokeCap.round;
    canvas.drawLine(point1*size.width,point2*size.width,paint);
    
    if(q>0){
      paint.color = const Color.fromARGB(255,255,0,0);
    }else if(q<0){
      paint.color = const Color.fromARGB(255,0,0,255);
    }else{
      paint.color = const Color.fromARGB(255,128,128,128);
    }

    paint.strokeWidth = 0.02*size.width;
    canvas.drawLine(point1*size.width,point2*size.width,paint);
  }
  void paintSelect(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.color = const Color.fromARGB(255,0,0,0);
    paint.style = PaintingStyle.stroke;
    Offset v = point2-point1;
    v/=v.distance;
    canvas.drawRect(Rect.fromPoints((point1-v*0.03)*size.width,(point2+v*0.03)*size.width),paint);
  }

  double getDist(Offset point){
    Offset size = point2-point1;
    Offset a = point-point1;
    double t = (a.dx*size.dx+a.dy*size.dy)/(a.distance*size.distance);
    if(t<=0){
      return a.distance;
    }
    Offset b = point-point2;
    t = (b.dx*(-size.dx)+b.dy*(-size.dy))/(b.distance*size.distance);
    if(t<=0){
      return b.distance;
    }
    
    return (a.dx*b.dy-a.dy*b.dx).abs()/size.distance;
  }
  
  Offset getPosition(){
    return point1;
  }
  void setPosition(Offset pos){
    point2+=pos-point1;
    point1 = pos;
  }
  void setQ(double q){
    this.q = q;
  }
  double getQ(){
    return q;
  }
}

class ElectrostaticSphere implements ElectrostaticObject{
  late Offset pos;
  late double r,q;
  ElectrostaticSphere(double x,double y,double r,double q){
    pos = Offset(x,y);
    this.r = r;
    this.q = q;
  }
  bool isPressed(Offset mouse){
    double d = (mouse-pos).distance;
    return d<=r+0.03 && d>=r-0.03;
  }

  Offset getStrength(double x,double y){
    Offset v = Offset(x,y)-pos;
    double d = v.distance;
    if(d<=r+0.0000001)return Offset.zero;
    return v*(q/(d*d*d));
  }

  void paint(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.024*size.width;
    paint.color = const Color.fromARGB(255,0,0,0);
    canvas.drawCircle(pos*size.width,r*size.width,paint);

    paint.strokeWidth = 0.02*size.width;
    if(q>0){
      paint.color = const Color.fromARGB(255,255,0,0);
    }else if(q<0){
      paint.color = const Color.fromARGB(255,0,0,255);
    }else{
      paint.color = const Color.fromARGB(255,128,128,128);
    }
    canvas.drawCircle(pos*size.width,r*size.width,paint);
  }
  void paintSelect(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.color = const Color.fromARGB(255,0,0,0);
    paint.style = PaintingStyle.stroke;

    canvas.drawRect((pos-Offset(r+0.03,r+0.03))*size.width & Size(r*2+0.06,r*2+0.06)*size.width,paint);
  }
  
  Offset getPosition(){
    return pos;
  }
  void setPosition(Offset pos){
    this.pos = pos;
  }
  void setQ(double q){
    this.q = q;
  }
  double getQ(){
    return q;
  }
}

class ElectrostaticTest{
  late Offset pos;
  ElectrostaticTest(double x,double y){
    pos = Offset(x,y);
  }

  void paint(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.color = const Color.fromARGB(255,255,0,0);

    canvas.drawCircle(pos*size.width,0.02*size.width,paint);

    paint.color = const Color.fromARGB(255,0,0,0);
    paint.style = PaintingStyle.stroke;
    
    canvas.drawCircle(pos*size.width,0.015*size.width,paint);

    paint.style = PaintingStyle.fill;
    
    canvas.drawCircle(pos*size.width,0.007*size.width,paint);
  }
  void paintSelect(Canvas canvas,Size size){
    Paint paint = Paint();
    paint.color = const Color.fromARGB(255,0,0,0);
    paint.style = PaintingStyle.stroke;
    canvas.drawRect((pos-(const Offset(0.025,0.025)))*size.width & Size(0.05*size.width,0.05*size.width),paint);
  }
  void showStrength(Canvas canvas,Size size,Offset e){
    Paint paint = Paint();
    paint.strokeWidth = 0.005*size.width;
    paint.strokeCap = StrokeCap.round;
    paint.color = const Color.fromARGB(255,0,0,0);

    if(e.distance>1)e*=1/e.distance;
    canvas.drawLine(pos*size.width,(pos+e*0.3)*size.width,paint);
    paint.strokeWidth = 0.002*size.width;
    paint.color = const Color.fromARGB(255,255,255,255);
    canvas.drawLine(pos*size.width,(pos+e*0.3)*size.width,paint);
  }

  bool isPressed(Offset mouse){
    return (mouse-pos).distance<=0.05;
  }
}

extension OffsetMath on Offset {
  double dot(Offset other) => dx * other.dx + dy * other.dy;
}