import 'package:flutter/material.dart';

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    // tra ve scaffold - widget cung cap bo cuc material design co ban
    // man hinh
    return Scaffold(
      //tieu de
       appBar: AppBar(
        title : Text("Plicket"),
        backgroundColor : Colors.blue[100],
        elevation : 20,
        actions : [
          IconButton(onPressed:(){print("pressed 1");},icon : Icon(Icons.search)),
          IconButton(onPressed:(){print("pressed 2");},icon : Icon(Icons.more_vert))
        ]
       ),
       backgroundColor: Colors.white,

       body : Center(child : Container(
          width : 200,
          height : 200,
          padding : const EdgeInsets.all(50),
          margin : const EdgeInsets.all(50),
          decoration : BoxDecoration(
            borderRadius : BorderRadius.circular(50),
            color:Colors.green,
            boxShadow: [
              BoxShadow(color : Colors.red, spreadRadius:5,blurRadius:7,offset:const Offset(0,3)),
            ]
          ),
          child : Align(
            alignment : Alignment.center,
            child : const Text("Haha",style : TextStyle(color : Colors.white, fontSize : 24,),),

          )
        )
       ),


       floatingActionButton: FloatingActionButton(onPressed:(){print("pressed");},child : const Icon(Icons.add_ic_call)),
       bottomNavigationBar :
        BottomNavigationBar(items : 
          [BottomNavigationBarItem(icon: const Icon(Icons.search), label: "Tìm kiếm"),
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: "Hồ sơ")]),
    );
  }
}
