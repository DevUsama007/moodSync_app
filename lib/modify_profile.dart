import 'package:flutter/material.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:theme_provider/theme_provider.dart';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';

class Modify_profile extends StatefulWidget {
  const Modify_profile({super.key});

  @override
  State<Modify_profile> createState() => _Modify_profileState();
}

// ignore: camel_case_types
class _Modify_profileState extends State<Modify_profile> {
  String u_name = "usama";
  String u_lastname = "basharat";
  String u_email = "uuusama0023@gmail.com";
  String u_password = "password";
  DateTime? _lastClicked;
  TextEditingController name = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  message(String title) {
    final snackBar = SnackBar(
      /// need to set following properties for best effect of awesome_snackbar_content
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
          color: Theme.of(context).dialogBackgroundColor,
          title: title.toString(),
          message: 'Data Is Updated Successfuly',

          /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants

          contentType:
              title == "Error" ? ContentType.failure : ContentType.warning),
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

  bool is_click = false;
  bool visibl = false;
  bool updating = false;
  bool chek = false;
  var iconn = Icons.remove_red_eye_outlined;
  bool show = true;
  var iconn2 = Icons.remove_red_eye_outlined;
  bool show2 = true;
  var mess = "";
  validation() {
    bool emailValid = RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email.text.trim());
    bool validPassword =
        RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9])(?=.*?[!@#\$&*~]).{8,}$')
            .hasMatch(password.text.trim());

    if (email.text.isEmpty || password.text.isEmpty) {
      errorMessage("field is empty");
    } else if (!emailValid) {
      errorMessage("Enter the valid email");
    } else if (!validPassword) {
      errorMessage("Enter the valid password");
    } else {
      updateUserData();
    }
  }

  String? id;
  getUserId() async {
    print("check the id");
    // Obtain shared preferences.
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      id = prefs.getString('user_id').toString();
    });

    print("User id of the user ${id}");
    await getUserData();
  }

  bool geting_userData = false;
  late var list = [];
  Future getUserData() async {
    try {
      list.clear();
      setState(() {
        geting_userData = true;
      });
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/get_user_data.php"),
          body: {
            "user_id": id.toString(),
          });
      var result = jsonDecode(res.body);

      if (result.toString() == '[]') {
        //means lis of the songs is empty
        setState(() {
          geting_userData = false;
        });
        showPlatformDialog(
          context: context,
          builder: (context) {
            return Container(
              height: 150,
              width: 129,
              decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(20)),
              child: TextButton(
                  onPressed: () {
                    getUserData();
                    Navigator.pop(context);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Failed to get User Data",
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text(
                        "Retry",
                        style: TextStyle(color: cont_colr),
                      ),
                    ],
                  )),
            );
          },
        );
      } else {
        setState(() {
          geting_userData = false;
          list.addAll(result);
        });

        setState(() {
          name.text = list[0]["name"];
          lastname.text = list[0]["last_name"];
          email.text = list[0]["email"];
          password.text = list[0]["password"];
        });
      }
    } catch (e) {
      setState(() {
        geting_userData = false;
      });
      errorMessage("Check Internet Connection");
    }
  }

  Future updateUserData() async {
    try {
      setState(() {
        updating = true;
      });
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/modify_profile.php"),
          body: {
            "user_id": id.toString(),
            "user_name": name.text,
            "last_name": lastname.text,
            "user_email": email.text,
            "user_pass": password.text,
          });
      print(res.body);
      var result = jsonDecode(res.body);

      if (result["Success"] == true) {
        setState(() {
          updating = false;
        });
        message("Update Successfuly");
        getUserData();
        // update successfuly
      } else {
        // due to some issue cannnot store in database
        setState(() {
          updating = false;
        });
        showTopSnackBar(
          Overlay.of(context),
          CustomSnackBar.error(
            message: "Fail to update",
          ),
        );
      }
    } catch (e) {
      errorMessage("Error Occured");
    }
  }

  // check the theme of the app
  String imagepath = "assets/images/appBackground3.png";
  var modify_image = "assets/images/editProfile_light.png";
  var cont_colr = Colors.black;
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
    setState(() {
      modify_image = brightness == Brightness.light
          ? "assets/images/editProfile_light.png"
          : "assets/images/editProfile_dark.png";
    });
    setState(() {
      cont_colr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getUserId();
  }

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);

    // Call checkTheme() here in the build method
    checkTheme();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text("Modify Profile", style: TextStyle(color: Colors.white)),
      ),
      // backgroundColor: ,
      body: Container(
        height: MediaQuery.of(context).size.height,
        // height: 700,
        width: MediaQuery.of(context).size.width,

        decoration: BoxDecoration(
          image:
              DecorationImage(fit: BoxFit.cover, image: AssetImage(imagepath)),
        ),
        child: SingleChildScrollView(
          child: Container(
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage("assets/images/login_background.png"))),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onHorizontalDragEnd: (details) {
                      print(details);
                    },
                    child: Container(
                        padding: EdgeInsets.only(top: 20, bottom: 10),
                        child: Image.asset(
                          modify_image,
                          width: 220,
                          height: 220,
                        )),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Form(
                      child: Opacity(
                    opacity: 0.8,
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 25),
                      width: MediaQuery.of(context).size.width * 0.9,
                      decoration: BoxDecoration(
                        color: Theme.of(context).dialogBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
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
                                        color: Color.fromARGB(
                                            255, 133, 132, 132))),
                              ),
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: TextFormField(
                                controller: lastname,
                                style: TextStyle(color: Colors.white),
                                cursorColor: Colors.white,
                                decoration: InputDecoration(
                                    // style: TextStyle(color: Colors.pinkAccent),

                                    fillColor: Colors.white,
                                    labelText: "Last Name",
                                    labelStyle: TextStyle(color: Colors.white),
                                    prefixIcon: Icon(
                                      Icons.person,
                                      color: cont_colr,
                                    ),
                                    hintText: "Enter your Last Name",

                                    // focusColor: Colors.white,
                                    hintStyle: TextStyle(
                                        color: Color.fromARGB(
                                            255, 133, 132, 132))),
                              ),
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: TextFormField(
                                controller: email,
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
                                    hintText: "Enter your email",

                                    // focusColor: Colors.white,
                                    hintStyle: TextStyle(
                                        color: Color.fromARGB(
                                            255, 133, 132, 132))),
                              ),
                            ),
                            SizedBox(
                              height: 10,
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.8,
                              child: TextFormField(
                                style: TextStyle(color: Colors.white),
                                controller: password,
                                obscureText: show,
                                cursorColor: Colors.white,
                                decoration: InputDecoration(
                                  fillColor: Colors.white,
                                  labelText: "Password",
                                  labelStyle: TextStyle(color: Colors.white),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: cont_colr,
                                  ),
                                  suffixIcon: GestureDetector(
                                      onTap: () {
                                        if (show == true) {
                                          setState(() {
                                            show = false;
                                            iconn = Icons.remove_red_eye_sharp;
                                          });
                                        } else {
                                          setState(() {
                                            show = true;
                                            iconn =
                                                Icons.remove_red_eye_outlined;
                                          });
                                        }
                                      },
                                      child: Icon(
                                        iconn,
                                        color: cont_colr,
                                      )),
                                  hintText: "Enter your Password",
                                  // focusColor: Colors.white,
                                  hintStyle: TextStyle(
                                      color:
                                          Color.fromARGB(255, 133, 132, 132)),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            geting_userData == true
                                ? GestureDetector(
                                    onTap: () {},
                                    child: Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.8,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: cont_colr,
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: Center(
                                          child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Fetching Data",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16),
                                          ),
                                          SizedBox(
                                            width: 5,
                                          ),
                                          Container(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                              ))
                                        ],
                                      )),
                                    ))
                                : GestureDetector(
                                    onTap: () {
                                      updateUserData();
                                    },
                                    child: Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.8,
                                      height: 40,
                                      decoration: BoxDecoration(
                                          color: cont_colr,
                                          borderRadius:
                                              BorderRadius.circular(10)),
                                      child: Center(
                                          child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            "Change",
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16),
                                          ),
                                        ],
                                      )),
                                    ),
                                  ),
                            SizedBox(
                              height: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )),
                  SizedBox(
                    height: 30,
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
