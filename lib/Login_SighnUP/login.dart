import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:moodsync/Login_SighnUP/sign_up.dart';
import 'package:moodsync/forgot_password/forgot_password_email.dart';
import 'package:moodsync/homepage.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:wolt_modal_sheet/wolt_modal_sheet.dart';

class login_page extends StatefulWidget {
  const login_page({super.key});

  @override
  State<login_page> createState() => _login_pageState();
}

// ignore: camel_case_types
class _login_pageState extends State<login_page> {
  DateTime? _lastClicked;
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  errorMessage(mess) {
    showPlatformDialog(
      context: context,
      builder: (context) => BasicDialogAlert(
        title: Text(
          "Field Error",
          style: TextStyle(color: cont_clr),
        ),
        content: Text(
          "Please check , $mess",
          style: TextStyle(color: Colors.white),
        ),
        actions: <Widget>[
          BasicDialogAction(
            title: Text(
              "OK",
              style: TextStyle(color: cont_clr),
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

  bool is_click = false;
  bool visibl = false;
  bool check = false;
  upadte() {
    setState(() {
      check = visibl;
    });
  }

  bool chek = true;
  var iconn = Icons.remove_red_eye_outlined;
  bool show = true;
  var iconn2 = Icons.remove_red_eye_outlined;
  bool show2 = true;
  var mess = "";
  validation() {
    setState(() {
      visibl = true;
    });
    bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email.text.trim());
    bool validPassword =
        RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$')
            .hasMatch(password.text.trim());

    if (email.text.isEmpty || password.text.isEmpty) {
      errorMessage("field is empty");
      setState(() {
        visibl = false;
      });
    } else if (!emailValid) {
      errorMessage("Enter the valid email");
      setState(() {
        visibl = false;
      });
    } else if (!validPassword) {
      errorMessage("Enter the valid password");
      setState(() {
        visibl = false;
      });
    } else {
      login();
    }
  }

  Future login() async {
    try {
      print("1");
      setState(() {
        visibl = true;
      });
      var res = await http
          .post(Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/login.php"), body: {
        "user_email": email.text.trim(),
        "user_pass": password.text.trim(),
      });
      var result = jsonDecode(res.body);
      print(result);

      if (result.toString() == '[]') {
        setState(() {
          visibl = false;
        });
        errorMessage("Enter Valid Email or Password");
      } else {
        print("success");

        print("customer id" + result[0]['id']);
        // print("user email " + result[0]['email'].toString());

        setthevalue() async {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          prefs.setString('user_id', result[0]['id'].toString());
        }

        setthevalue();

        Navigator.push(
            context, MaterialPageRoute(builder: (context) => Homepage()));

        setState(() {
          visibl = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() {
        visibl = false;
      });
      errorMessage(e);
    }
  }

  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";
  String login_image = "assets/images/login_gif_light.gif";
  var cont_clr = Colors.amber;
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
    setState(() {
      login_image = brightness == Brightness.light
          ? "assets/images/login_gif_light.gif"
          : "assets/images/login_gif_dark.gif";
    });
    setState(() {
      cont_clr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

// Manage the storage permission in the app

// manage permission block ends here

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);

    // Call checkTheme() here in the build method
    checkTheme();

    return WillPopScope(
      onWillPop: () async {
        final now = DateTime.now();
        bool allowPop = false;
        if (_lastClicked == null ||
            now.difference(_lastClicked!) > Duration(seconds: 1)) {
          _lastClicked = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Double tap back button to exit',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              duration: Duration(seconds: 2),
              showCloseIcon: true,
              backgroundColor: Theme.of(context).dialogBackgroundColor,
            ),
          );
        } else {
          allowPop = true;
        }
        return Future<bool>.value(allowPop);
      },
      child: Scaffold(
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
            child: Container(
              decoration: BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage("assets/images/login_background.png"))),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 30),
                      child: GestureDetector(
                        onHorizontalDragEnd: (details) {
                          print(details);
                        },
                        child: Hero(
                          tag: "login_screen",
                          child: Container(
                              margin: EdgeInsets.only(top: 10, bottom: 10),
                              width: 300,
                              height: 300,
                              child: Image.asset(login_image)),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.28,
                    ),
                    GestureDetector(
                      onHorizontalDragEnd: (details) {
                        print(details);
                        showModalBottomSheet(
                          isScrollControlled: true,
                          backgroundColor: Colors.white,
                          barrierColor: Colors.transparent,
                          shape: ContinuousRectangleBorder(
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(120),
                                  topRight: Radius.circular(120))),
                          context: context,
                          builder: (context) {
                            return StatefulBuilder(
                              builder: (context, setState) {
                                return Padding(
                                  padding: EdgeInsets.only(
                                      bottom: MediaQuery.of(context)
                                          .viewInsets
                                          .bottom),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.drag_handle_rounded,
                                        color: Colors.black,
                                      ),
                                      Text(
                                        "Get into your account",
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Divider(
                                        thickness: 2.0,
                                        height: 15,
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        child: TextFormField(
                                          autofocus: true,
                                          controller: email,
                                          style: TextStyle(color: Colors.black),
                                          cursorColor: Colors.black,
                                          decoration: InputDecoration(

                                              // style: TextStyle(color: Colors.pinkAccent),

                                              fillColor: Colors.black,
                                              labelText: "Email",
                                              labelStyle: TextStyle(
                                                  color: Colors.black),
                                              prefixIcon: Icon(
                                                Icons.person,
                                                color: cont_clr,
                                              ),
                                              hintText: "Enter your email",

                                              // focusColor: Colors.white,
                                              hintStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 133, 132, 132))),
                                        ),
                                      ),
                                      Container(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        child: TextFormField(
                                          controller: password,
                                          style: TextStyle(color: Colors.black),
                                          cursorColor: Colors.black,
                                          decoration: InputDecoration(
                                              // style: TextStyle(color: Colors.pinkAccent),

                                              fillColor: Colors.black,
                                              labelText: "Password",
                                              labelStyle: TextStyle(
                                                  color: Colors.black),
                                              prefixIcon: Icon(
                                                color: cont_clr,
                                                Icons.password,
                                              ),
                                              hintText: "Enter your Password",

                                              // focusColor: Colors.white,
                                              hintStyle: TextStyle(
                                                  color: Color.fromARGB(
                                                      255, 133, 132, 132))),
                                        ),
                                      ),
                                      Container(
                                        margin: EdgeInsets.only(top: 10),
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.8,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Checkbox(
                                                  checkColor: Colors.white,
                                                  fillColor:
                                                      WidgetStatePropertyAll(
                                                          Colors.black),
                                                  activeColor: Colors.white,
                                                  overlayColor:
                                                      WidgetStatePropertyAll(
                                                          Colors.white),
                                                  value: check,
                                                  onChanged: (value) {
                                                    setState(() {
                                                      print(check);
                                                      check = !check;
                                                      // print(check);
                                                    });
                                                  },
                                                ),
                                                Text(
                                                  "Remember Me",
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                              ],
                                            ),
                                            InkWell(
                                              onTap: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          forgot_password_email(),
                                                    ));
                                              },
                                              child: Text(
                                                "Forgot Password?",
                                                style: TextStyle(
                                                    color: Colors.black,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        height: 10,
                                      ),
                                      visibl
                                          ? Container(
                                              width: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.8,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                  // color: Theme.of(context)
                                                  //     .dialogBackgroundColor
                                                  // ,
                                                  color: cont_clr,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          10)),
                                              child: Center(
                                                  child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "SIGN IN",
                                                    style: TextStyle(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 16),
                                                  ),
                                                  SizedBox(
                                                    width: 5,
                                                  ),
                                                  Container(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Colors.white,
                                                    ),
                                                  )
                                                ],
                                              )),
                                            )
                                          : GestureDetector(
                                              onTap: () {
                                                print("click");
                                                setState(() {
                                                  visibl = true;
                                                });

                                                validation();
                                              },
                                              child: Container(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.8,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                    // color: Theme.of(context)
                                                    //     .dialogBackgroundColor
                                                    // ,
                                                    color: cont_clr,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: Center(
                                                    child: Text(
                                                  "SIGN IN",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16),
                                                )),
                                              )),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Are you a new user?",
                                            style: TextStyle(
                                                color: Colors.black,
                                                fontSize: 14),
                                          ),
                                          TextButton(
                                              onPressed: () {
                                                Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          Sign_up(),
                                                    ));
                                              },
                                              child: Text(
                                                "Sign up",
                                                style: TextStyle(
                                                    color: Colors.blue),
                                              ))
                                        ],
                                      ),
                                      SizedBox(
                                        height: 40,
                                      )
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                      child: Container(
                        padding: EdgeInsets.only(left: 30),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Swipe up to",
                              style:
                                  TextStyle(fontSize: 30, color: Colors.white),
                            ),
                            Text("explore the world",
                                style:
                                    TextStyle(fontSize: 30, color: cont_clr)),
                            Text("of music",
                                style: TextStyle(
                                    fontSize: 30, color: Colors.white)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.keyboard_double_arrow_up,
                                  color: cont_clr,
                                  size: 40,
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
