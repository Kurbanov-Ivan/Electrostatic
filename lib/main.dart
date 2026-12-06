import "package:flutter/material.dart";
import "physicVisualizer.dart";
import "touchListener.dart";
import "physics.dart";
import "interface.dart";

void main(){
  runApp(ElectrostaticsApp());
}

class ElectrostaticsApp extends StatefulWidget{
  @override
  State<ElectrostaticsApp> createState() => ElectrostaticsAppState();
}
class ElectrostaticsAppState extends State<ElectrostaticsApp>{
  PhysicSimulation physic = PhysicSimulation();

  @override
  void initState(){
    super.initState();
    physic.loadShaders();
  }
  
  @override
  Widget build(BuildContext context){
    final GlobalKey<MainInterfaceState> _interfaceKey = GlobalKey<MainInterfaceState>();
    physic.setInterfaceKey(_interfaceKey);
    return MaterialApp(
      home:Scaffold(
        body:Stack(
          children:[
            PhysicVisualizer(physic),
            TouchListener(physic),
            MainInterface(physic, key:_interfaceKey)
          ]
        )
      )
    );
  }
}