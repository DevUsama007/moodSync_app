import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:face_emotion_detector/face_emotion_detector.dart';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_expandable_fab/flutter_expandable_fab.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

import 'package:image_picker/image_picker.dart';
import 'package:animated_music_indicator/animated_music_indicator.dart';
import 'package:moodsync/Login_SighnUP/login.dart';
import 'package:moodsync/Songs_Playlist/PlaylistNavigator.dart';
import 'package:moodsync/audio_players/audioPlayerwithBg.dart';
import 'package:moodsync/audio_players/on_audio_query_player.dart';
import 'package:moodsync/audio_players/trending_songs_audioPlayer.dart';
import 'package:moodsync/modify_profile.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:lottie/lottie.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  message(String title) {
    final snackBar = SnackBar(
      /// need to set following properties for best effect of awesome_snackbar_content
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
          title: title.toString(),
          message: 'This Page Is Not Available!',

          /// change contentType to ContentType.success, ContentType.warning or ContentType.help for variants

          contentType:
              title == "Error" ? ContentType.failure : ContentType.warning),
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snackBar);
  }

  String greeting = '';
  // get the greeting on time
  getGreeting() {
    // Get the current hour
    int hour = DateTime.now().hour;

    // Define the greeting based on the hour

    if (hour >= 5 && hour < 12) {
      setState(() {
        greeting = 'Good Morning';
      });
    } else if (hour >= 12 && hour < 17) {
      setState(() {
        greeting = 'Good Afternoon';
      });
    } else if (hour >= 17 && hour < 19) {
      setState(() {
        greeting = 'Good Evening';
      });
    } else {
      setState(() {
        greeting = 'Good Night';
      });
    }
  }

  // end greeting
  bool permission_grandted = false;
  final audioQuery = OnAudioQuery();
  Random random = Random();
  String imagepath = "assets/images/appBackground3.png";
  bool working = false;
  final emotionDetector = EmotionDetector();
  String username = "";
  String lastname = "";
  String? emotion;
  String? rut;
  File? iimage;
  //image picker data
  late PickedFile _image = PickedFile("");
  Future imagpicker(bool isCamera) async {
    print("function");
    final image = await ImagePicker().pickImage(
      source: isCamera ? ImageSource.camera : ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        _image = PickedFile(image.path);
      });
      final file1 = File(_image.path);
      setState(() {
        iimage = file1;
      });
      emotion_detect(_image.path);
    }
  }

  //image picker function ends here

  //emotion detection function
  Future emotion_detect(String address) async {
    setState(() {
      working = true;
      rut = address.toString();
    });
    final file = File(rut.toString());

    print("address is $rut");
    final label = await emotionDetector.detectEmotionFromImage(image: file);
    print(label);
    setState(() {
      emotion = label.toString();
    });
    if (emotion == "Face Not found" || emotion == null) {
      showPlatformDialog(
        context: context,
        builder: (context) => BasicDialogAlert(
          title: Text(
            "Face not Found",
            style: TextStyle(color: Colors.red),
          ),
          // content: Text("Please check , $mess"),
          actions: <Widget>[
            BasicDialogAction(
              title: Text(
                "Retry",
                style: TextStyle(color: cont_colr),
              ),
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  working = false;
                });
              },
            ),
          ],
        ),
      );
    } else {
      setState(() {
        working = false;
      });
      Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => BgAudio(
                    userEmotion: emotion.toString() == "Very Happy" ||
                            emotion.toString() == "Happy"
                        ? "Happy"
                        : emotion.toString() == "Not Happy"
                            ? "Sad"
                            : "Neutral",
                    id: id.toString(),
                  )));
    }
  }

// tredings songs list starts here
  bool fetching_trending_songs = false;
  late var trendig_songs_list = [];
  Future getTrendinSongs() async {
    print("geting trending songs");
    try {
      trendig_songs_list.clear();
      setState(() {
        fetching_trending_songs = true;
      });
      var res = await http.get(
        Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/trending_songs.php"),
      );
      var result = jsonDecode(res.body);

      if (result.toString() == '[]') {
        //means lis of the songs is empty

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
                    getTrendinSongs();
                    Navigator.pop(context);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Failed to Fetch the Songs",
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text("Retry"),
                    ],
                  )),
            );
          },
        );

        print("list is empty");

        //  show the dialogue that list is empty
        //need to add new songs
      } else {
        setState(() {
          trendig_songs_list.addAll(result);

          fetching_trending_songs = false;
        });
        print(trendig_songs_list[0]["title"]);
        print(trendig_songs_list[0]["discription"]);
        print(trendig_songs_list[0]["singer"]);
        print(trendig_songs_list[0]["thumbnail"]);
        print(trendig_songs_list[0]["file_name"]);

        //means list have songs
        //check the list is loaded after adding the new song

        // show the list in bottom dialogue box
        print(trendig_songs_list.length);
      }
    } catch (e) {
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
                  getTrendinSongs();
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Check Internet Conection",
                      style: TextStyle(color: Colors.white),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text("Retry"),
                  ],
                )),
          );
        },
      );
      print(e);
      print(HttpStatus.notFound);
    }
  }

  getvalue() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString("user_name")!;
    });
  }

  var cont_colr = Colors.amber;
  // check the theme of the app
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });

    setState(() {
      cont_colr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

  DateTime? _lastClicked;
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

  removeId() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("user_id");
  }

  late var list = [];
  Future getUserData() async {
    try {
      list.clear();

      var res = await http.post(
          Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/get_user_data.php"),
          body: {
            "user_id": id.toString(),
          });
      var result = jsonDecode(res.body);

      if (result.toString() == '[]') {
        //means lis of the songs is empty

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
                      Text("Retry"),
                    ],
                  )),
            );
          },
        );

        print("list is empty");

        //  show the dialogue that list is empty
        //need to add new songs
      } else {
        setState(() {
          list.addAll(result);

          username = list[0]["name"];
          lastname = list[0]["last_name"];
        });

        //means list have songs
        //check the list is loaded after adding the new song

        // show the list in bottom dialogue box
        print(list.length);
      }
    } catch (e) {
      setState(() {
        username = "";
        lastname = "";
      });
      print(e);
      print(HttpStatus.notFound);
    }
  }

// Manage the storage permission in the app
  Future checkPermissionStatusOnLoad() async {
    print("chekc");

    var androidInfo = await DeviceInfoPlugin().androidInfo;
    print(androidInfo.version.sdkInt);
    if (androidInfo.version.sdkInt >= 33) {
      var status = await Permission.audio.status;

      if (status.isGranted) {
        print("permission granted");
        setState(() {
          permission_grandted = true;
        });
        // Permission granted, proceed
      } else if (status.isDenied) {
        // Permission denied, request it

        setState(() {
          permission_grandted = false;
        });
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, ask user to go to settings
        setState(() {
          permission_grandted = false;
        });
      }
    } else {
      var status = await Permission.audio.status;
      if (status.isGranted) {
        // Permission granted, proceed
        setState(() {
          permission_grandted = true;
        });
        print("Storage permission granted!");
        // Navigate to your main app screen or perform other actions
      } else if (status.isDenied) {
        // Permission denied, request it
        setState(() {
          permission_grandted = false;
        });
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, ask user to go to settings
        setState(() {
          permission_grandted = false;
        });
      }
    }
  }

  Future checkPermissionStatus() async {
    print("chekc");

    var androidInfo = await DeviceInfoPlugin().androidInfo;
    print(androidInfo.version.sdkInt);
    if (androidInfo.version.sdkInt >= 33) {
      var status = await Permission.audio.status;

      if (status.isGranted) {
        print("permission granted");
        setState(() {
          permission_grandted = true;
        });
        // Permission granted, proceed
        print("Storage permission granted!");
        // Navigate to your main app screen or perform other actions
      } else if (status.isDenied) {
        // Permission denied, request it
        print("permssion not granted");
        requestPermissionAndroid14();
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, ask user to go to settings
        appSettingDialogue();
      }
    } else {
      var status = await Permission.audio.status;
      if (status.isGranted) {
        // Permission granted, proceed
        setState(() {
          permission_grandted = true;
        });
        print("Storage permission granted!");
        // Navigate to your main app screen or perform other actions
      } else if (status.isDenied) {
        // Permission denied, request it
        requestPermission();
      } else if (status.isPermanentlyDenied) {
        // Permission permanently denied, ask user to go to settings
        appSettingDialogue();
      }
    }
  }

  appSettingDialogue() {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text("Storage Permission"),
        content: Text(
            "Storage permission is required to proceed. Please grant the permission in the app settings."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: Text("Settings"),
          ),
        ],
      ),
    );
  }

  Future<void> requestPermissionAndroid14() async {
    var status = await Permission.audio.request();

    if (status.isGranted) {
      // Permission granted, proceed
      setState(() {
        permission_grandted = true;
      });
      print("Storage permission granted!");
      // Navigate to your main app screen or perform other actions
    } else if (status.isDenied) {
      // Permission still denied, handle accordingly
      requestPermissionAndroid14();
    } else if (status.isPermanentlyDenied) {
      // Permission permanently denied, handle accordingly
      appSettingDialogue();
    }
  }

  Future<void> requestPermission() async {
    var status = await Permission.audio.request();

    if (status.isGranted) {
      setState(() {
        permission_grandted = true;
      });
      // Permission granted, proceed
      print("Storage permission granted!");
      // Navigate to your main app screen or perform other actions
    } else if (status.isDenied) {
      // Permission still denied, handle accordingly
      requestPermission();
    } else if (status.isPermanentlyDenied) {
      // Permission permanently denied, handle accordingly
      appSettingDialogue();
    }
  }

// manage permission block ends here

  @override
  void initState() {
    checkPermissionStatusOnLoad();
    getUserId();
    getGreeting();
    getTrendinSongs();
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);

    // Call checkTheme() here in the build method
    checkTheme();

    return working
        ? Scaffold(
            body: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            decoration: BoxDecoration(
              image: DecorationImage(
                  fit: BoxFit.cover, image: AssetImage(imagepath)),
            ),
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                    image: DecorationImage(
                        fit: BoxFit.fill, image: FileImage(iimage!))),
                child: Container(
                    decoration: BoxDecoration(
                        image: iimage == null
                            ? DecorationImage(
                                image: AssetImage("assets/images/img6.jpg"))
                            : DecorationImage(
                                fit: BoxFit.fill, image: FileImage(iimage!))),
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image(
                            width: 190,
                            height: 190,
                            image: AssetImage(
                                "assets/images/image_processing.gif")),
                      ],
                    )),
              ),
            ),
          ))
        : WillPopScope(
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
              drawer: Drawer(
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                        fit: BoxFit.cover, image: AssetImage(imagepath)),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 30,
                            ),
                            Container(
                              child: Container(
                                width: MediaQuery.of(context).size.width,
                                height: 140,
                                padding: EdgeInsets.only(left: 10),
                                decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .dialogBackgroundColor
                                        .withOpacity(0.6),
                                    borderRadius: BorderRadius.only(
                                        bottomRight: Radius.circular(40))),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pop(context);
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                right: 14, top: 10),
                                            child: Icon(
                                              Icons.close,
                                              size: 28,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                              color: cont_colr,
                                              borderRadius:
                                                  BorderRadius.circular(40)),
                                          child: Center(
                                            child: Text(
                                              username == Null
                                                  ? "UN"
                                                  : username == ""
                                                      ? "UN"
                                                      : username.length > 3
                                                          ? username
                                                              .toString()
                                                              .substring(0, 2)
                                                              .toUpperCase()
                                                          : "UN",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(left: 10),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                greeting.toString(),
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 20,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              Text(
                                                username == ""
                                                    ? "Unknown ...."
                                                    : "${username + '' + lastname}",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight:
                                                        FontWeight.bold),
                                              )
                                            ],
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Center(
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.9,
                                margin:
                                    EdgeInsets.only(top: 20, left: 5, right: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Theme.of(context)
                                      .dialogBackgroundColor
                                      .withOpacity(0.6),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    Modify_profile()));

                                        // // int randomNumber = random.nextInt(90000);
                                        // int randomNumber =
                                        //     10000 + random.nextInt(90000);

                                        // print(
                                        //     'Random number between 0 and 9: $randomNumber');
                                      },
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.person_4,
                                          color: cont_colr,
                                        ),
                                        title: Text(
                                          "Profile Setting",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15),
                                        ),
                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    Navigator_file()));
                                      },
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.playlist_add,
                                          color: cont_colr,
                                        ),
                                        title: Text(
                                          "Modify playlist",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15),
                                        ),
                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        showDialog(
                                            context: context,
                                            builder: (_) => ThemeDialog(
                                                  title: Text(
                                                    "Select Theme",
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                )).then((value) {
                                          // Call checkTheme after dialog is dismissed
                                          checkTheme();
                                        });
                                      },
                                      child: ListTile(
                                        leading: Icon(Icons.color_lens,
                                            color: cont_colr),
                                        title: Text(
                                          "App Theme",
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15),
                                        ),
                                        trailing: Icon(
                                          Icons.arrow_forward_ios,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                    // ListTile(
                                    //   leading: Icon(
                                    //     Icons.info,
                                    //     color: Colors.white,
                                    //   ),
                                    //   title: Text(
                                    //     "About",
                                    //     style: TextStyle(
                                    //         color: Colors.white,
                                    //         fontWeight: FontWeight.bold,
                                    //         fontSize: 15),
                                    //   ),
                                    //   trailing: Icon(
                                    //     Icons.arrow_forward_ios,
                                    //     color: Colors.white,
                                    //     size: 18,
                                    //   ),
                                    // ),
                                  ],
                                ),
                              ),
                            ),

                            // AnimatedMusicIndicator(
                            //   animate: true,
                            //   numberOfBars: 8,
                            //   size: 0.50,
                            //   // backgroundColor: Colors.white,
                            //   barStyle: BarStyle.solid,
                            //   roundBars: false,
                            //   colors: const [
                            //     Colors.red,
                            //     Colors.blue,
                            //     Colors.green,
                            //     Colors.black,
                            //     Colors.greenAccent,
                            //     Colors.purpleAccent,
                            //     Colors.lightGreen,
                            //     Colors.lightBlue,
                            //   ],
                            // )
                          ],
                        ),
                        GestureDetector(
                          onTap: () {
                            removeId();
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => login_page()));
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12, top: 180),
                            decoration: BoxDecoration(
                                color: cont_colr,
                                borderRadius: BorderRadius.circular(10)),
                            width: 160,
                            height: 45,
                            child: Center(
                              child: Text(
                                "Logout",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20),
                              ),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              //floating action button
              floatingActionButtonLocation: ExpandableFab.location,
              floatingActionButton: Padding(
                padding: const EdgeInsets.only(bottom: 50, right: 10),
                child: ExpandableFab(
                  children: [
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      heroTag: null,
                      child: const Icon(
                        Icons.camera,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        imagpicker(true);
                      },
                    ),
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      heroTag: null,
                      child: const Icon(
                        Icons.image,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        imagpicker(false);
                      },
                    ),
                    FloatingActionButton.small(
                      backgroundColor: Colors.white,
                      heroTag: null,
                      child: const Icon(
                        Icons.text_fields,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        showPlatformDialog(
                          context: context,
                          builder: (context) => BasicDialogAlert(
                            content: Container(
                              height: 210,
                              width: 300,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Text(
                                      "Select the option",
                                      style: TextStyle(
                                          color: cont_colr,
                                          fontWeight: FontWeight.bold),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => BgAudio(
                                                    userEmotion: "Happy",
                                                    id: id.toString())));
                                      },
                                      child: Row(
                                        children: [
                                          Image(
                                              width: 40,
                                              height: 40,
                                              image: AssetImage(
                                                  "assets/images/emoji_happy.gif")),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 6),
                                            child: Text(
                                              "Happy",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => BgAudio(
                                                      userEmotion: "Sad",
                                                      id: id.toString(),
                                                    )));
                                      },
                                      child: Row(
                                        children: [
                                          Image(
                                              width: 40,
                                              height: 40,
                                              image: AssetImage(
                                                  "assets/images/emoji_sad.gif")),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 6),
                                            child: Text(
                                              "Sad",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 5,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.pop(context);
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) => BgAudio(
                                                      userEmotion: "Neutral",
                                                      id: id.toString(),
                                                    )));
                                      },
                                      child: Row(
                                        children: [
                                          Image(
                                              width: 40,
                                              height: 40,
                                              image: AssetImage(
                                                  "assets/images/emoji_neutral.gif")),
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(left: 6),
                                            child: Text(
                                              "Neutral",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                            },
                                            child: Text(
                                              "Cancel",
                                              style:
                                                  TextStyle(color: cont_colr),
                                            )),
                                      ],
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              body: Container(
                padding: EdgeInsets.only(top: 14, left: 10, right: 10),
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                //change the background color of the homepage here
                decoration: BoxDecoration(
                  image: DecorationImage(
                      fit: BoxFit.cover, image: AssetImage(imagepath)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //background stack here
                      Container(
                        width: MediaQuery.of(context).size.width,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Builder(
                              builder: (context) {
                                return GestureDetector(
                                  onTap: () {
                                    getUserData();
                                    Scaffold.of(context).openDrawer();
                                  },
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    child: Image.asset(
                                        "assets/images/DrawerIcon.png"),
                                  ),
                                );
                              },
                            ),
                            Image.asset(
                              "assets/images/homepage_logo_3.png",
                              width: 170,
                              height: 120,
                              color: Colors.white,
                            ),
                            Padding(
                                padding: const EdgeInsets.only(right: 20),
                                child: Container(
                                  width: 35,
                                  height: 35,
                                ))
                          ],
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width,
                        child: CarouselSlider(
                          disableGesture: false,
                          options: CarouselOptions(
                            autoPlayAnimationDuration:
                                const Duration(seconds: 1),
                            enlargeFactor: 0.8,
                            autoPlay: true,
                            pageSnapping: true,
                            aspectRatio: 20 / 12,
                            enlargeCenterPage: false,
                            viewportFraction: 3,
                            enableInfiniteScroll: true,
                          ),
                          items: List.generate(
                            fetching_trending_songs
                                ? 4
                                : trendig_songs_list.length,
                            (index) {
                              return fetching_trending_songs
                                  ? Container(
                                      width: MediaQuery.of(context).size.width *
                                          0.9,
                                      height: 310,
                                      decoration: BoxDecoration(
                                        image: DecorationImage(
                                          image: AssetImage(
                                              "assets/images/img2.jpg"),
                                          fit: BoxFit.cover,
                                        ),
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: Container(
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                  : GestureDetector(
                                      onTap: () {
                                        print("Tapped on item $index");
                                        Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  Treding_Song_MPlayer(
                                                name: trendig_songs_list[index]
                                                    ["file_name"],
                                                image: trendig_songs_list[index]
                                                    ["thumbnail"],
                                                singer:
                                                    trendig_songs_list[index]
                                                        ["singer"],
                                              ),
                                            ));
                                        // showPlatformDialog(
                                        //   context: context,
                                        //   builder: (context) =>
                                        //       BasicDialogAlert(
                                        //     actions: [
                                        //       GestureDetector(
                                        //         onTap: () {
                                        //           Navigator.pop(context);
                                        //         },
                                        //         child: Icon(
                                        //           Icons.close,
                                        //           size: 40,
                                        //         ),
                                        //       )
                                        //     ],
                                        //     content: Container(
                                        //       height: 210,
                                        //       width: 300,
                                        //       child: Column(
                                        //         mainAxisAlignment:
                                        //             MainAxisAlignment.center,
                                        //         crossAxisAlignment:
                                        //             CrossAxisAlignment.center,
                                        //         children: [
                                        //           Text("Not Available")
                                        //         ],
                                        //       ),
                                        //     ),
                                        //   ),
                                        // );
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          image: DecorationImage(
                                            image: AssetImage(
                                                "assets/images/img6.jpg"),
                                            fit: BoxFit.fill,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(30),
                                        ),
                                        child: Container(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.9,
                                          height: 310,
                                          decoration: BoxDecoration(
                                            image: DecorationImage(
                                              image: NetworkImage(
                                                  "https://codesuffer.com/Shahroz/moodsync/images/${trendig_songs_list[index]["thumbnail"]}"),
                                              fit: BoxFit.cover,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Padding(
                                                padding: EdgeInsets.only(
                                                    top: 18, left: 5),
                                                child: Row(
                                                  children: [
                                                    Text(
                                                      "Trending Now",
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                    bottom: 30),
                                                child: Container(
                                                  width: MediaQuery.of(context)
                                                      .size
                                                      .width,
                                                  height: 30,
                                                  color: const Color.fromARGB(
                                                      255, 83, 83, 83),
                                                  child: Column(
                                                    children: [
                                                      SingleChildScrollView(
                                                        scrollDirection:
                                                            Axis.horizontal,
                                                        child: Row(
                                                          children: [
                                                            Padding(
                                                              padding: EdgeInsets
                                                                  .only(
                                                                      left: 3),
                                                              child: Text(
                                                                trendig_songs_list[
                                                                        index]
                                                                    ["singer"],
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style:
                                                                    TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 17,
                                                                ),
                                                              ),
                                                            ),
                                                            Text(
                                                              "|",
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                                fontSize: 20,
                                                              ),
                                                            ),
                                                            AutoSizeText(
                                                              trendig_songs_list[
                                                                      index]
                                                                  ["title"],
                                                              style: TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500,
                                                                fontSize: 17,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                            },
                          ),
                        ),
                      ),

                      //songs playlist after the slider goes here
                      const Padding(
                        padding: EdgeInsets.only(top: 20, left: 10),
                        child: Row(
                          children: [
                            Text(
                              "Playlist",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 25),
                            ),
                          ],
                        ),
                      ),
                      permission_grandted == false
                          ? Container(
                              width: MediaQuery.of(context).size.width,
                              height: MediaQuery.of(context).size.height * 0.47,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Lottie.asset(
                                    'assets/images/empty_list.json',
                                    height: 180,
                                  ),
                                  Text("No results",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineLarge),
                                  TextButton(
                                      onPressed: () {
                                        checkPermissionStatus();
                                      },
                                      child: Text("Find Local Songs",
                                          style: TextStyle(
                                              color: Color.fromARGB(
                                                  255, 98, 177, 242))))
                                ],
                              ),
                            )
                          : Container(
                              height: MediaQuery.of(context).size.height * 0.47,
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: SingleChildScrollView(
                                  child: FutureBuilder<List<SongModel>>(
                                    future: audioQuery.querySongs(
                                        ignoreCase: true,
                                        orderType: OrderType.ASC_OR_SMALLER,
                                        sortType: null,
                                        uriType: UriType.EXTERNAL),
                                    // initialData: InitialData,
                                    builder: (BuildContext context, snapshot) {
                                      if (snapshot.data == null) {
                                        return Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      } else if (snapshot.data!.isEmpty) {
                                        return Center(
                                            child: Text("No song found"));
                                      } else {
                                        return Column(
                                          children: List.generate(
                                              snapshot.data!.length, (index) {
                                            return Column(
                                              children: [
                                                GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                            builder:
                                                                (context) =>
                                                                    OAQMPlayer(
                                                                      songModel:
                                                                          snapshot
                                                                              .data![index],
                                                                      songName: snapshot
                                                                          .data![
                                                                              index]
                                                                          .displayNameWOExt,
                                                                      songArtist: snapshot
                                                                          .data![
                                                                              index]
                                                                          .artist,
                                                                    )));
                                                  },
                                                  child: Container(
                                                    // margin: EdgeInsets.only(),
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.9,
                                                    height: 80,
                                                    child: ListTile(
                                                      trailing: Icon(
                                                        Icons.play_arrow,
                                                        color: Colors.white,
                                                      ),
                                                      leading: Icon(
                                                        Icons.music_note,
                                                        color: Colors.green,
                                                      ),
                                                      title: AutoSizeText(
                                                        snapshot.data![index]
                                                            .displayNameWOExt,
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                        maxLines: 2,
                                                        minFontSize: 14,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                      // subtitle: Column(
                                                      //   children: [
                                                      //     Text(snapshot.data![index]
                                                      //         .displayNameWOExt),
                                                      //   ],
                                                      // ),
                                                    ),
                                                  ),
                                                ),
                                                // Divider(
                                                //   color: const Color.fromRGBO(0, 0, 0, 1), // Color of the line
                                                //   // Thickness of the line
                                                //   // Indentation from the right
                                                // ),
                                              ],
                                            );
                                          }),
                                        );
                                      }
                                    },
                                  ),
                                ),
                              ),
                            )
                    ],
                  ),
                ),
              ),
            ),
          );
  }
}
