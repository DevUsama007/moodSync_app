import 'package:flutter/material.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:moodsync/Login_SighnUP/login.dart';
import 'package:moodsync/OTP_screens/verifyOTP.dart';
import 'package:moodsync/homepage.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:email_otp/email_otp.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sign_up extends StatefulWidget {
  const Sign_up({super.key});

  @override
  State<Sign_up> createState() => _Sign_upState();
}

class _Sign_upState extends State<Sign_up> {
  bool processing = false;
  int Userid = -1;
  TextEditingController name = TextEditingController();
  TextEditingController last_name = TextEditingController();
  TextEditingController email_id = TextEditingController();
  TextEditingController pass = TextEditingController();
  TextEditingController confirm_password = TextEditingController();
  // errorMessage(mess) {
  //   showTopSnackBar(
  //     Overlay.of(context),
  //     CustomSnackBar.success(
  //       message: mess,
  //     ),
  //   );
  // }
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

  validation() {
    setState(() {
      processing = true;
    });
    bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email_id.text.trim());
    bool validPassword =
        RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$')
            .hasMatch(pass.text.trim());

    if (name.text.isEmpty ||
        last_name.text.isEmpty ||
        email_id.text.isEmpty ||
        pass.text.isEmpty ||
        confirm_password.text.isEmpty) {
      errorMessage("field is empty");
      setState(() {
        processing = false;
      });
    } else if (!emailValid) {
      errorMessage("Enter the valid email");
      setState(() {
        processing = false;
      });
    } else if (!validPassword) {
      errorMessage("Enter the valid password");
    } else if (pass.text != confirm_password.text) {
      errorMessage("Password and confirm password are not matched");
      setState(() {
        processing = false;
      });
    } else {
      email_verification();
    }
  }

  var cont_colr = Colors.amber;
  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";
  String register_image = "assets/images/register_light.png";
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
    setState(() {
      register_image = brightness == Brightness.light
          ? "assets/images/register_light.png"
          : "assets/images/register_dark.png";
    });
    setState(() {
      cont_colr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

  bool sending_otp = false;
  email_verification() async {
    setState(() {
      sending_otp = true;
    });

    if (await EmailOTP.sendOTP(email: email_id.text)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("OTP  sent")));
      setState(() {
        sending_otp = false;
      });
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => Verify_OTP(
                name: name.text.toString(),
                lastname: last_name.text.toString(),
                password: pass.text.toString(),
                isforgotPassword: "false",
                email: email_id.text,
                otp: EmailOTP.getOTP().toString()),
          ));
    } else {
      setState(() {
        sending_otp = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("OTP failed sent")));
    }
  }

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);

    // Call checkTheme() here in the build method
    checkTheme();

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          decoration: BoxDecoration(
            image: DecorationImage(
                fit: BoxFit.cover, image: AssetImage(imagepath)),
          ),
          child: Container(
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage("assets/images/login_background.png"))),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 40,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 25),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: Image.asset(
                            register_image,
                            width: 190,
                            height: 190,
                          ),
                        ),
                        Text(
                          "Get On Board!",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w900),
                        ),
                        Text("Create your profile to start your journey",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                            )),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Opacity(
                    opacity: 0.9,
                    child: Container(
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      padding: EdgeInsets.symmetric(vertical: 10),
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Theme.of(context).dialogBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: name,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Name",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.person,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter your Name",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: last_name,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Last Name",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.person_2,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter your Last Name",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: email_id,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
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
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: pass,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Password",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.password,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter your Password",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          Container(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: TextFormField(
                              controller: confirm_password,
                              style: TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: InputDecoration(
                                  // style: TextStyle(color: Colors.pinkAccent),

                                  fillColor: Colors.white,
                                  labelText: "Confirm Password",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.password_sharp,
                                    color: cont_colr,
                                  ),
                                  hintText: "Enter your Confirm Password",

                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132))),
                            ),
                          ),
                          SizedBox(
                            height: 20,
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
                              : GestureDetector(
                                  onTap: () {
                                    validation();
                                  },
                                  child: Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.8,
                                    height: 40,
                                    decoration: BoxDecoration(
                                        color: cont_colr,
                                        // color: Color.fromARGB(255, 2, 7, 76),

                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Center(
                                        child: Text(
                                      "REGISTER",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    )),
                                  ),
                                ),
                          SizedBox(
                            height: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          "Already Have Account?",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(
                          width: 5,
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => login_page()));
                          },
                          child: Text(
                            "Login",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: cont_colr,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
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
