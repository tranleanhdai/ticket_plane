import 'package:flutter/material.dart';

class Home3 extends StatelessWidget {
  const Home3({super.key});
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

       body : Center(
        child : Column (
          children : [Row(
            children : [Icon(Icons.home),Icon(Icons.home),Icon(Icons.home)]
          ),]
        ),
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
