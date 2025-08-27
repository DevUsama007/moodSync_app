import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:moodsync/OTP_screens/verifyOTP.dart';
import 'package:email_otp/email_otp.dart';

class forgot_password_email extends StatefulWidget {
  const forgot_password_email({super.key});

  @override
  State<forgot_password_email> createState() => _forgot_password_emailState();
}

class _forgot_password_emailState extends State<forgot_password_email> {
  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";
  bool sending_otp = false;

  var cont_colr = Colors.black;
  String forgot_pass_image = "assets/images/forgot_pass_light.png";
  TextEditingController forgot_email = TextEditingController();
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

  email_verification() async {
    setState(() {
      sending_otp = true;
    });
    if (forgot_email.text.isEmpty) {
      setState(() {
        sending_otp = false;
      });
      errorMessage("Enter the Email");
    } else {
      if (await EmailOTP.sendOTP(email: forgot_email.text)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("OTP  sent")));
        setState(() {
          sending_otp = false;
        });
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Verify_OTP(
                email: forgot_email.text,
                otp: EmailOTP.getOTP.toString(),
                name: '',
                password: '',
                lastname: '',
                isforgotPassword: 'true',
              ),
            ));
      } else {
        setState(() {
          sending_otp = false;
        });
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("OTP failed sent")));
      }
    }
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
                    'Email Verification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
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
                              controller: forgot_email,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    borderSide: BorderSide(
                                      color: Colors
                                          .white, // Color of the border when focused
                                      width:
                                          2.0, // Width of the border when focused
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(
                                        10.0), // Optional: for rounded corners
                                    borderSide: BorderSide(
                                      color:
                                          Colors.white, // Color of the border
                                      width: 2.0, // Width of the border
                                    ),
                                  ),
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Email",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.email,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter your Email",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          SizedBox(
                            height: 22,
                          ),
                          sending_otp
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
                                          ),
                                        )),
                                  ),
                                )
                              : SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      email_verification();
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
                                        'Verify',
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
