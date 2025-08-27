import 'dart:convert';
import 'dart:ui';
import 'package:email_otp/email_otp.dart';
import 'package:moodsync/homepage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:moodsync/forgot_password/update_password.dart';

import 'package:http/http.dart' as http;

class Verify_OTP extends StatefulWidget {
  String email;
  String otp;
  String name;
  String lastname;
  String password;
  String isforgotPassword;
  Verify_OTP(
      {super.key,
      required this.email,
      required this.otp,
      required this.name,
      required this.lastname,
      required this.password,
      required this.isforgotPassword});

  @override
  State<Verify_OTP> createState() => _Verify_OTPState();
}

class _Verify_OTPState extends State<Verify_OTP> {
  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";

  var cont_colr = Colors.black;
  String message = "Verify";
  var forgot_image = "assets/images/forgot_pass_light.png";
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
    setState(() {
      forgot_image = brightness == Brightness.light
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

  otp_verification(String entered_otp) {
    if (entered_otp == widget.otp) {
      widget.isforgotPassword == "true"
          ? Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => update_password(email: widget.email),
              ))
          : Insert();
    } else {
      errorMessage("otp not matched");
    }
  }

  sendOTP() async {
    if (await EmailOTP.sendOTP(email: widget.email.toString())) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("OTP  sent")));
      setState(() {
        processing = false;
        message = "Verify";
      });
    } else {}
  }

  bool processing = false;
  int Userid = -1;
  Future Insert() async {
    try {
      setState(() {
        processing = true;
        message = "Insert Data";
      });
      print("oiuyy");
      var res = await http
          .post(Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/Register.php"), body: {
        "user_name": widget.name,
        "last_name": widget.lastname,
        "user_email": widget.email,
        "user_pass": widget.password,
      });
      print(res.body);
      var result = jsonDecode(res.body);
      if (result["Success"] == true) {
        errorMessage("email already used");
        setState(() {
          message = "Verify";
          processing = false;
        });
      } else if (result["Success"] == false) {
        errorMessage("Insertion successful");
        setState(() {
          message = "Verify";
          processing = false;
        });
      } else if (result["Success"] == "connection failed") {
        errorMessage("connection failed");
      } else {
        Userid = result["Success"];

        setthevalue() async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('user_id', Userid.toString());
        }

        setthevalue();

        Navigator.push(
            context, MaterialPageRoute(builder: (context) => Homepage()));

        print("id is: $Userid");
        setState(() {
          message = "Verify";
          processing = false;
        });
      }
    } catch (e) {
      setState(() {
        processing = false;
      });
      errorMessage("Check your Internet Connection");
    }
  }

  @override
  Widget build(BuildContext context) {
    checkTheme();
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
                  Container(
                    width: 200,
                    height: 200,
                    child: Image.asset(
                      forgot_image,
                    ),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Text(
                    'Verification',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Email : ${widget.email}",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 28,
                  ),
                  Opacity(
                    opacity: 0.9,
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
                          OtpTextField(
                            textStyle: TextStyle(color: Colors.white),
                            disabledBorderColor: cont_colr,
                            numberOfFields: 6,
                            borderColor: cont_colr,
                            enabledBorderColor:
                                Color.fromARGB(255, 169, 155, 101),
                            focusedBorderColor: Colors.amber,
                            //set to true to show as box or false to show as dash
                            showFieldAsBox: true,
                            //runs when a code is typed in
                            onCodeChanged: (String code) {
                              //handle validation or checks here
                            },
                            //runs when every textfield is filled
                            onSubmit: (String verificationCode) {
                              otp_verification(verificationCode.toString());
                            }, // end onSubmit
                          ),
                          SizedBox(
                            height: 22,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ButtonStyle(
                                foregroundColor: WidgetStateProperty.all<Color>(
                                    Colors.white),
                                backgroundColor:
                                    WidgetStateProperty.all<Color>(cont_colr),
                                shape: WidgetStateProperty.all<
                                    RoundedRectangleBorder>(
                                  RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(14.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      message + "  ",
                                      style: TextStyle(
                                          fontSize: 16, color: Colors.white),
                                    ),
                                    processing
                                        ? Container(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              color: Colors.white,
                                            ))
                                        : Container()
                                  ],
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
                  Text(
                    "Didn't you receive any code?",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(
                    height: 18,
                  ),
                  processing
                      ? Container()
                      : InkWell(
                          onTap: () {
                            setState(() {
                              processing = true;
                              message = "Sending OTP";
                            });
                            sendOTP();
                          },
                          child: Text(
                            "Resend New Code",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber,
                            ),
                            textAlign: TextAlign.center,
                          ),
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
