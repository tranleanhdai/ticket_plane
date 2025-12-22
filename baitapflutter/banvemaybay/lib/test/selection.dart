import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
class Selection extends StatefulWidget{
  const Selection({super.key}); 
  @override
  State<StatefulWidget>createState() => SelectionState();
}

class SelectionState extends State<Selection> {
  final _formKey = GlobalKey<FormState>();
  final _hotencontroller = TextEditingController();
  final _matkhaucontroller = TextEditingController();
  final List<String> _cities=["Hà Nội", "TP HCM", "Đà Nẵng","Cần Thơ"];
  final _ngaysinhcontroller=TextEditingController();
  final ImagePicker _picker = ImagePicker();

  bool _isButtonEnabled = false;
  String name = "";
  bool _obscureText = true;
  String? selectedCity;
  String? _gender;
  bool _isAgree=false;
  DateTime? _ngaysinh;
  File? _image;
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
                SizedBox(height:20),
                TextFormField(
                  controller: _ngaysinhcontroller,
                  decoration: InputDecoration(
                    labelText: "Ngày sinh",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  readOnly: true,
                  onTap:() async {
                    DateTime? pickedDate = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if(pickedDate != null){
                      setState(() {
                        _ngaysinh = pickedDate;
                        _ngaysinhcontroller.text = DateFormat('dd/MM/yyyy').format(pickedDate);
                      });
                    }
                  },
                  validator: (value) {
                    if(value == null || value.isEmpty){
                      return "Vui lòng chọn ngày sinh";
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
                SizedBox(height:20),
                FormField<String>(
                  validator : (value){
                    if(value==null||value.isEmpty){
                      return "Vui lòng chọn giới tính";
                    }
                    return null;
                  },
                  initialValue: _gender,
                  builder: (FormFieldState<String> state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Chọn giới tính", style: TextStyle(fontSize: 16, color: Colors.grey[700]),),
                        Row(

                          children: [
                            Expanded(
                              child :RadioListTile<String>(
                                title: Text("Nam"),
                                value: "Nam",
                                groupValue: _gender,
                                onChanged: (value) {
                                  setState(() {
                                    _gender = value;
                                    state.didChange(value);
                                  });
                                },
                              ),
                            ),
                            Expanded(
                              child :RadioListTile<String>(
                                title: Text("Nữ"),
                                value: "Nữ",
                                groupValue: _gender,
                                onChanged: (value) {
                                  setState(() {
                                    _gender = value;
                                    state.didChange(value);
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        if(state.hasError)
                            Padding(
                              padding: const EdgeInsets.only(left: 16.0, top: 4.0),
                              child: Text(
                                state.errorText!,
                                style: TextStyle(color: Colors.red, fontSize: 12),
                              ),
                          ),
                      ],
                    );
                  },
                ),
                SizedBox(height: 20,),
                CheckboxListTile(
                  title:Text("Đồng ý với điều khoản và dịch vụ"),
                  value: _isAgree, 
                  onChanged: (value){
                    setState(() {
                      _isAgree=value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),


                SizedBox(height:20,),



              FormField<File>(
                //Validate
                validator: (value) {
                  if (value == null) {
                    return "Vui lòng chọn tệp";
                  }
                  return null;
                },

                //Builder 
                builder: (FormFieldState<File> state) {
                  //Column của builder
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    //Con của column
                    children: [
                      const Text("Ảnh đại diện"),
                      const SizedBox(height: 5),
                      //Phần center
                      Center(
                        //Con của Center : GestureDetector
                        child: GestureDetector(
                          //Sự kiện onTTap
                          onTap: () async {
                            //Phần show dialog ra cho chọn
                            final XFile? pickedFile = await showDialog(
                              context: context,
                              //Phần builder của Dialog để show ra
                              builder: (context) => AlertDialog(
                                title: const Text("Chọn ảnh"),
                                //Phần column để sắp xếp 2 chữ
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  //Con của column
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.camera),
                                      title: const Text("Chụp ảnh"),
                                      //Sự kiện onTap
                                      onTap: () async {
                                        final XFile? photo = await _picker.pickImage(
                                            source: ImageSource.camera);
                                        Navigator.pop(context, photo);
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.photo_library),
                                      title: const Text("Chọn từ thư viện"),
                                      //Sự kiện onTap
                                      onTap: () async {
                                        final XFile? galleryImage = await _picker.pickImage(
                                            source: ImageSource.gallery);
                                        Navigator.pop(context, galleryImage);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );

                            //If để lấy ảnh gán vào UI
                            if (pickedFile != null) {
                              // Cập nhật giá trị cho FormField
                              state.didChange(File(pickedFile.path));
                            }
                          },
                          //Phần container hiển thị
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey),
                            ),
                            //Phần này xác định xem nếu ảnh đã được chọn thì lấy ảnh đó
                            child: state.value == null
                                ? const Icon(Icons.person, size: 80, color: Colors.grey)
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(60),
                                    child: Image.file(
                                      state.value!,
                                      width: 120,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 4.0, left: 16.0),
                          child: Text(
                            state.errorText!,
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        )
                    ],
                  );
                },
              ),



                //End Form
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
                      _gender=null;
                      _matkhaucontroller.clear();
                      _hotencontroller.clear();
                      _ngaysinhcontroller.clear();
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