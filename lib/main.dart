import 'package:animated_text_kit/animated_text_kit.dart';

import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:moodsync/Login_SighnUP/login.dart';
import 'package:moodsync/OTP_screens/verifyOTP.dart';
import 'package:moodsync/forgot_password/update_password.dart';
import 'package:moodsync/homepage.dart';
import 'package:moodsync/modify_profile.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:flutter_sequence_animation/flutter_sequence_animation.dart';
import 'package:flutter/services.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ThemeProvider(
      saveThemesOnChange: true,
      loadThemeOnInit: false,
      onInitCallback: (controller, previouslySavedThemeFuture) async {
        final view = View.of(context);
        String? savedTheme = await previouslySavedThemeFuture;
        if (savedTheme != null) {
          controller.setTheme(savedTheme);
        } else {
          Brightness platformBrightness =
              // ignore: use_build_context_synchronously
              view.platformDispatcher.platformBrightness;
          if (platformBrightness == Brightness.dark) {
            controller.setTheme('dark');
          } else {
            controller.setTheme('light');
          }
          controller.forgetSavedTheme();
        }
      },
      themes: <AppTheme>[
        AppTheme(
            id: 'light',
            description: "light theme",
            data: ThemeData(
              visualDensity: VisualDensity.adaptivePlatformDensity,
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                  foregroundColor: Colors.black, backgroundColor: Colors.white),
              dialogBackgroundColor: Color.fromARGB(255, 10, 84, 212),
              buttonTheme: ButtonThemeData(
                  buttonColor: Color.fromARGB(255, 10, 84, 212)),
              textTheme: TextTheme(
                  headlineLarge: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              brightness: Brightness.light,
              appBarTheme: AppBarTheme(color: Colors.amber),
              bottomAppBarTheme:
                  BottomAppBarTheme(color: Color.fromARGB(255, 10, 84, 212)),
            )),
        AppTheme(
            id: 'dark',
            description: "dark theme",
            data: ThemeData(
              visualDensity: VisualDensity.adaptivePlatformDensity,
              buttonTheme: ButtonThemeData(buttonColor: Colors.black),
              floatingActionButtonTheme: FloatingActionButtonThemeData(
                  foregroundColor: Colors.white,
                  backgroundColor: Color.fromARGB(255, 90, 86, 86)),
              textTheme: TextTheme(
                  headlineLarge: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              )),
              dialogBackgroundColor: Color.fromARGB(255, 74, 70, 70),
              brightness: Brightness.dark,
              appBarTheme: AppBarTheme(
                color: Colors.orange,
              ),
              bottomAppBarTheme: BottomAppBarTheme(color: Colors.black),
            )),
      ],
      child: ThemeConsumer(
        child: Builder(
          builder: (themeContext) {
            final currentTheme = ThemeProvider.themeOf(themeContext).id;
            SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
              statusBarIconBrightness: Brightness.light,
              systemNavigationBarColor: currentTheme == 'light'
                  ? Colors.transparent
                  : Colors.transparent,
            ));
            SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
            return MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: ThemeProvider.themeOf(themeContext).data,
                title: 'Material App',
                home: AnimatedSplashScreen());
          },
        ),
      ),
    );
  }
}

class AnimatedSplashScreen extends StatefulWidget {
  @override
  _AnimatedSplashScreenState createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late SequenceAnimation sequenceAnimation;
// check the theme of the app
  String imagepath = "assets/images/appBackground3.png";
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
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
  }

  late final GifController gifContronller;
  @override
  void initState() {
    super.initState();
    getUserId();
    gifContronller = GifController(vsync: this);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 5),
    );

    sequenceAnimation = SequenceAnimationBuilder()
        .addAnimatable(
          animatable: TextStyleTween(
            begin: TextStyle(fontSize: 20.0, color: Colors.black),
            end: TextStyle(fontSize: 30.0, color: Colors.blue),
          ),
          from: Duration.zero,
          to: Duration(seconds: 5),
          tag: 'textStyle',
        )
        .animate(_controller);

    _controller.forward();
    _controller.addListener(() {
      setState(() {});
    });

    // Once the animation completes, navigate to the desired screen
    _controller.addStatusListener((status) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => id == null || id == "null" || id == ""
                ? login_page()
                : Homepage()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    gifContronller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);
    // getUserId();
    // Call checkTheme() here in the build method
    checkTheme();
    return Scaffold(
      body: Center(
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
              margin: EdgeInsets.only(top: 50),
              decoration: BoxDecoration(
                  image: DecorationImage(
                      fit: BoxFit.fill,
                      image: AssetImage("assets/images/splashbg3.gif"))),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      child: Image(
                          width: 550,
                          height: 600,
                          image: AssetImage("assets/images/splashlogo3.gif")),
                    ),
                    // Padding(
                    //     padding: const EdgeInsets.only(top: 20),
                    //     child: Container(
                    //       width: MediaQuery.of(context).size.width * 0.9,
                    //       child: LinearProgressIndicator(
                    //         color: Colors.white,
                    //       ),
                    //     ))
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
