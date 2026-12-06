import "package:flutter/material.dart";
import "dart:ui";
import "dart:math";
import "interface.dart";
import "examples.dart";
import "physicObjects.dart";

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
    
    program = await FragmentProgram.fromAsset("shaders/test_potential.frag");
    testPotentialLineShader = program.fragmentShader();
    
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
    if(size.width==0 || size.height==0)return;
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