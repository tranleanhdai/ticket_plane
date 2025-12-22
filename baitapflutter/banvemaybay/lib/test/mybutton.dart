import 'package:flutter/material.dart';

class MyButton extends StatelessWidget {
  const MyButton({super.key});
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
        child : Column(
          children:[
            SizedBox(height:50),
            ElevatedButton(
              onPressed:(){print("con cac");},
              onLongPress: (){print("long press");},
              child: Icon(Icons.add),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)
                  ),
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                elevation: 10,
                ),
            ),
            SizedBox(height:50),
            TextButton(
              onPressed: (){print("con cac");},
              child: Text("Con Cặc"),
              style: TextButton.styleFrom(
                backgroundColor: Colors.yellow,
                foregroundColor: Colors.black,
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                elevation: 10,
              )
            ),
            SizedBox(height:50),
            OutlinedButton(
              onPressed: (){print("con cac");},
              child: Text("Con Cặc")),
            SizedBox(height:50),
            IconButton(onPressed: (){print("con cac");}, icon: Icon(Icons.favorite)),
            SizedBox(height:50),
            FloatingActionButton(onPressed: (){print("con cac");}, child: Icon(Icons.add)),
            SizedBox(height:50),
            GestureDetector(
              onDoubleTap: () {
                print("double tap");
              },
              onPanUpdate: (details) {
                print("pan update ${details.delta}");
              },
              child : Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text("Con Cặc", style: TextStyle(color: Colors.white),),
              ),
            ),
          ]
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
