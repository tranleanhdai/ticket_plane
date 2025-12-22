import 'package:flutter/material.dart';

class Textfield extends StatelessWidget {
  const Textfield({super.key});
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

       body : Padding(
        padding: EdgeInsets.symmetric(horizontal:20.0),
        child: SingleChildScrollView(
          child:Center(
            child : Column(
              children : [
                SizedBox(height:50),
                TextField(
                  decoration:InputDecoration(
                    labelText:"Nhập văn bản",
                    hintText:"Văn bản",
                    border : OutlineInputBorder(),
                  ),
                ),

                SizedBox(height:50),
                TextField(
                  decoration: InputDecoration(
                    labelText : "email",
                    helperText: "Nhập email của bạn",
                    prefixIcon: Icon(Icons.email),
                    suffixIcon: Icon(Icons.clear),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    filled: true,
                    fillColor: Colors.blue[200],
                  ),
                ),

                SizedBox(height: 50,),
                TextField(
                  decoration: InputDecoration(
                    labelText: "Số điện thoại",
                    hintText: "Nhập số điện thoại của bạn",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100)
                    ),
                  ),
                  keyboardType: TextInputType.datetime,
                ),

                SizedBox(height: 50,),
                TextField(
                  decoration: InputDecoration(
                    labelText: "Mật khẩu",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100)
                    ),
                  ),
                  obscureText: true,
                ),
              ]
            ),
          ),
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
