import 'package:flutter/material.dart';

class StateFull extends StatefulWidget {
  const StateFull({super.key});
  @override 
  State<StateFull> createState() => _StateFullState();
}

class _StateFullState extends State<StateFull>{
  final _textController = TextEditingController();
  String _inputText = "";
  bool isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Stateful Widget"),
      ),


      body : SingleChildScrollView(
        child:Column(
          children:[
            SizedBox(height:50),
            TextField(
              controller: _textController,
              decoration: InputDecoration(
                labelText: "Enter text",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                suffixIcon:IconButton(
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    _textController.clear();
                    setState(() {
                      _inputText = "";
                    });
                  },
                ),
              ),
              onChanged: (value){
                setState(() {
                  _inputText = value;
                });
              },
            ),
            SizedBox(height:50),
            Text("Ban da nhap: ${_inputText}"),
          ]
        ),
      ),
    );
  }
}