import "package:flutter/material.dart";
import "simulationViewer.dart";

void main(){
  runApp(ElectrostaticsApp());
}

class ElectrostaticsApp extends StatefulWidget{
  @override
  State<ElectrostaticsApp> createState() => ElectrostaticsAppState();
}
class ElectrostaticsAppState extends State<ElectrostaticsApp>{
  @override
  Widget build(BuildContext context){
    return MaterialApp(
      home:Scaffold(
        body:Stack(
          children:[
            SimulationViewer()
          ]
        )
      )
    );
  }
}