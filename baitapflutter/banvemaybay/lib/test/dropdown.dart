import 'package:flutter/material.dart';

class Dropdown extends StatefulWidget{
  const Dropdown({super.key}); 
  @override
  State<StatefulWidget>createState() => DropdownState();
}

class DropdownState extends State<Dropdown> {
  final _formKey = GlobalKey<FormState>();
  bool _isButtonEnabled = false;
  String name = "";
  final _hotencontroller = TextEditingController();
  final _matkhaucontroller = TextEditingController();
  bool _obscureText = true;
  final List<String> _cities=["Hà Nội", "TP HCM", "Đà Nẵng","Cần Thơ"];
  String? selectedCity;
  String? _gender;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Form"),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          //Form
          child: Form(
            key : _formKey,
            child: Column(
              children: [
                //TextFromField
                TextFormField(
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  onChanged: (value){
                    if(value.isNotEmpty){
                      setState(() {
                        _isButtonEnabled = true;
                      });
                    }else{
                      setState(() {
                      _isButtonEnabled = false;
                      });
                    }
                  },
                  onSaved: (value){
                    name = value!;
                  },
                  validator: (value){
                    if(value==null || value.isEmpty){
                      return "Vui lòng nhập email";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _hotencontroller,
                  decoration: InputDecoration(
                    labelText: "Họ Tên",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  validator: (value){
                    if(value==null || value.isEmpty){
                      return "Vui lòng nhập tên";
                    }else if(value.length < 6){
                      return "tên phải có ít nhất 6 ký tự";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 20),
                TextFormField(
                  controller: _matkhaucontroller,
                  decoration: InputDecoration(
                    labelText: "Mật khẩu",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscureText,
                  validator: (value){
                    if(value==null || value.isEmpty){
                      return "Vui lòng nhập mật khẩu";
                    }else if(value.length < 6){
                      return "Mật khẩu phải có ít nhất 6 ký tự";
                    }
                    return null;
                  },
                ),        
                SizedBox(height: 20,),
                DropdownButtonFormField(
                  decoration: InputDecoration(
                    labelText: "Chọn thành phố",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),


                  items: _cities.map((city){
                    return DropdownMenuItem(
                      value: city,
                      child: Text(city),
                    );
                  }).toList(),


                  onChanged: (value) {
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Vui lòng chọn thành phố";
                    }
                    return null;
                  },
                ),
                //End TextFormField

                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _isButtonEnabled
                      ? () {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Đăng nhập thành công $name")),
                            );
                          }
                        }
                      : null, // disable khi rỗng
                  child: Text("Đăng nhập"),
                ),
                SizedBox(height: 20,),
                ElevatedButton(
                  onPressed: () {
                    _formKey.currentState!.reset();
                    setState(() {
                      _isButtonEnabled = false;
                    });
                  },
                  child: Text("Xóa"),
                ),



              ],
            ),
          ),
          //End Form

        ),
      ),
    );
  }
}