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
            physic.startEdit(event.localPosition);
          }else if(physic.editMode==EditMode.add){
            physic.startAddObject(event.localPosition);
          }
        },
        onPointerMove:(PointerMoveEvent event){
          if(physic.editMode==EditMode.move){
            physic.updateMove(event.localPosition);
          }else if(physic.editMode==EditMode.edit){
            physic.updateEdit(event.localPosition);
          }else if(physic.editMode==EditMode.add){
            physic.updateAddObject(event.localPosition);
          }
        },
        onPointerUp:(PointerUpEvent event){
          if(physic.editMode==EditMode.move){
            physic.stopMove();
          }else if(physic.editMode==EditMode.edit){
            physic.stopEdit(event.localPosition);
          }else if(physic.editMode==EditMode.add){
            physic.stopAddObject(event.localPosition);
          }
        },
        onPointerCancel:(PointerCancelEvent event){
          if(physic.editMode==EditMode.move){
            physic.stopMove();
          }else if(physic.editMode==EditMode.edit){
            physic.stopEdit(event.localPosition);
          }else if(physic.editMode==EditMode.add){
            physic.stopAddObject(event.localPosition);
          }
        }
      )
    );
  }
}