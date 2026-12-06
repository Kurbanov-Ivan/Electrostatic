import "physics.dart";
import "physicObjects.dart";

void loadExamples(PhysicSimulation physic,int id){
  physic.objects.clear();
  physic.testObjects.clear();
  if(id==0){
    physic.addObject(ElectrostaticPoint(0.5,physic.sizeY/2,0.03));
  }else if(id==1){
    physic.addObject(ElectrostaticPoint(0.5,physic.sizeY/2-0.1,0.03));
    physic.addObject(ElectrostaticPoint(0.5,physic.sizeY/2+0.1,-0.03));
  }else if(id==2){
    physic.addObject(ElectrostaticLine(0.2,physic.sizeY/2,0.8,physic.sizeY/2,0.03));
  }else if(id==3){
    physic.addObject(ElectrostaticLine(0.2,physic.sizeY/2-0.1,0.8,physic.sizeY/2-0.1,0.05));
    physic.addObject(ElectrostaticLine(0.2,physic.sizeY/2+0.1,0.8,physic.sizeY/2+0.1,-0.05));
  }else if(id==4){
    physic.addObject(ElectrostaticSphere(0.5,physic.sizeY/2,0.15,0.05));
  }else if(id==5){
    double oy = 0.087;
    physic.addObject(ElectrostaticPoint(0.4,physic.sizeY/2+oy,0.04));
    physic.addObject(ElectrostaticPoint(0.6,physic.sizeY/2+oy,0.04));
    physic.addObject(ElectrostaticPoint(0.5,physic.sizeY/2-oy,-0.04));
  }else if(id==6){
    physic.addObject(ElectrostaticPoint(0.4,physic.sizeY/2-0.1,0.04));
    physic.addObject(ElectrostaticPoint(0.6,physic.sizeY/2-0.1,0.04));
    physic.addObject(ElectrostaticPoint(0.4,physic.sizeY/2+0.1,0.04));
    physic.addObject(ElectrostaticPoint(0.6,physic.sizeY/2+0.1,-0.04));
  }
}