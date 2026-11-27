import "package:flutter/material.dart";
import "physics.dart";

//основной класс для обработки нажатий
class TouchListener extends StatelessWidget{
  PhysicSimulation physic;
  TouchListener(this.physic);
  
  @override
  Widget build(BuildContext context){
    return SizedBox.expand(
      child:Listener(
        behavior:HitTestBehavior.opaque,
        onPointerDown:(PointerDownEvent event){
          if(physic.editMode==EditMode.move){
            physic.startMove(event.localPosition);
          }else if(physic.editMode==EditMode.edit){
            
          }else if(physic.editMode==EditMode.add){
            
          }
        },
        onPointerMove:(PointerMoveEvent event){
          if(physic.editMode==EditMode.move){
            physic.updateMove(event.localPosition);
          }else if(physic.editMode==EditMode.edit){
            
          }else if(physic.editMode==EditMode.add){
            
          }
        },
        onPointerUp:(PointerUpEvent event){
          if(physic.editMode==EditMode.move){
            physic.stopMove();
          }else if(physic.editMode==EditMode.edit){
            
          }else if(physic.editMode==EditMode.add){
            
          }
        },
        onPointerCancel:(PointerCancelEvent event){
          if(physic.editMode==EditMode.move){
            physic.stopMove();
          }else if(physic.editMode==EditMode.edit){
            
          }else if(physic.editMode==EditMode.add){
            
          }
        }
      )
    );
  }
}