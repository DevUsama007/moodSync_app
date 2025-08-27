import 'dart:convert';
import 'dart:ui';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:moodsync/Login_SighnUP/login.dart';
import 'package:moodsync/OTP_screens/verifyOTP.dart';

import 'package:http/http.dart' as http;

class update_password extends StatefulWidget {
  String email;
  update_password({super.key, required this.email});

  @override
  State<update_password> createState() => _update_passwordState();
}

class _update_passwordState extends State<update_password> {
  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";

  var cont_colr = Colors.black;
  String forgot_pass_image = "assets/images/forgot_pass_light.png";
  TextEditingController pass = TextEditingController();
  TextEditingController confirm_pass = TextEditingController();
  bool updating = false;

  validat() {
    if (widget.email.isEmpty ||
        pass.text.isEmpty ||
        confirm_pass.text.isEmpty) {
      errorMessage("field is empty");
      setState(() {
        updating = false;
      });
    } else if (pass.text != confirm_pass.text) {
      errorMessage("Password and confirm Password are not matched");
      setState(() {
        updating = false;
      });
    } else {
      UpdatePassword();
    }
  }

  Future UpdatePassword() async {
    try {
      setState(() {
        updating = true;
      });
      print(widget.email);
      print(pass.text);
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/forgot_password.php"),
          body: {
            "user_email": widget.email.toString().trim(),
            "password": pass.text.toString().trim(),
          });

      var result = jsonDecode(res.body);
      print(result.toString());
      print('chk');
      if (result['Success'] == false) {
        errorMessage("Password not changed");
        setState(() {
          updating = false;
        });
      } else {
        setState(() {
          updating = false;
        });
        message("Password Updated Successfuly");
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => login_page(),
            ));
      }
    } catch (e) {
      setState(() {
        updating = false;
      });
      errorMessage(e);
    }
  }

  message(String title) {
    final snackBar = SnackBar(
      /// need to set following properties for best effect of awesome_snackbar_content
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
          color: Theme.of(context).dialogBackgroundColor,
          title: 'Success',
          message: title.toString(),

          /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants

          contentType: ContentType.success),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  errorMessage(mess) {
    showPlatformDialog(
      context: context,
      builder: (context) => BasicDialogAlert(
        title: Text(
          "Field Error",
          style: TextStyle(color: cont_colr),
        ),
        content: Text(
          "Please check , $mess",
          style: TextStyle(color: Colors.white),
        ),
        actions: <Widget>[
          BasicDialogAction(
            title: Text(
              "OK",
              style: TextStyle(color: cont_colr),
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
    print(mess);
  }

  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
    setState(() {
      forgot_pass_image = brightness == Brightness.light
          ? "assets/images/forgot_pass_light.png"
          : "assets/images/forgot_pass_dark.png";
    });
    setState(() {
      cont_colr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

  @override
  Widget build(BuildContext context) {
    checkTheme();
    return Scaffold(
      resizeToAvoidBottomInset: true,
      // backgroundColor: ,
      body: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height,
          // height: 700,
          width: MediaQuery.of(context).size.width,

          decoration: BoxDecoration(
            image: DecorationImage(
                fit: BoxFit.cover, image: AssetImage(imagepath)),
          ),
          child: SingleChildScrollView(
            child: Container(
              height: MediaQuery.of(context).size.height,
              // height: 700,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage("assets/images/login_background.png"))),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    forgot_pass_image,
                    width: 200,
                    height: 200,
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Text(
                    "Email : " + widget.email,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Opacity(
                    opacity: 0.8,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 25),
                      width: MediaQuery.of(context).size.width * 0.9,
                      decoration: BoxDecoration(
                        color: Theme.of(context).dialogBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: pass,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    borderSide: BorderSide(
                                      color:
                                          cont_colr, // Color of the border when focused
                                      width:
                                          2.0, // Width of the border when focused
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        10.0), // Optional: for rounded corners
                                    borderSide: BorderSide(
                                      color: cont_colr, // Color of the border
                                      width: 2.0, // Width of the border
                                    ),
                                  ),
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "password",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.password,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter password",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          SizedBox(
                            height: 20,
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: confirm_pass,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    borderSide: BorderSide(
                                      color:
                                          cont_colr, // Color of the border when focused
                                      width:
                                          2.0, // Width of the border when focused
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        10.0), // Optional: for rounded corners
                                    borderSide: BorderSide(
                                      color: cont_colr, // Color of the border
                                      width: 2.0, // Width of the border
                                    ),
                                  ),
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Confirm Password",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.password,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter password again",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          SizedBox(
                            height: 22,
                          ),
                          updating
                              ? SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {},
                                    style: ButtonStyle(
                                      foregroundColor:
                                          WidgetStateProperty.all<Color>(
                                              Colors.white),
                                      backgroundColor:
                                          WidgetStateProperty.all<Color>(
                                              cont_colr),
                                      shape: WidgetStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                        padding: EdgeInsets.all(14.0),
                                        child: Container(
                                            width: 25,
                                            height: 25,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ))),
                                  ),
                                )
                              : SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      validat();
                                    },
                                    style: ButtonStyle(
                                      foregroundColor:
                                          WidgetStateProperty.all<Color>(
                                              Colors.white),
                                      backgroundColor:
                                          WidgetStateProperty.all<Color>(
                                              cont_colr),
                                      shape: WidgetStateProperty.all<
                                          RoundedRectangleBorder>(
                                        RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10.0),
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(14.0),
                                      child: Text(
                                        'UPDATE',
                                        style: TextStyle(
                                            fontSize: 16, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 18,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
