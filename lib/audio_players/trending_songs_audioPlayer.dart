import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:gif/gif.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:entry/entry.dart';
import 'package:path_provider/path_provider.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Treding_Song_MPlayer extends StatefulWidget {
  String? name;
  String? image;
  String? singer;
  Treding_Song_MPlayer(
      {super.key,
      required this.name,
      required this.image,
      required this.singer});

  @override
  State<Treding_Song_MPlayer> createState() => _Treding_Song_MPlayerState();
}

class _Treding_Song_MPlayerState extends State<Treding_Song_MPlayer>
    with TickerProviderStateMixin {
  String imag = "";
  Uint8List? StringToImage;
//audioPicker function related variable diclaration

//audioPicker function related variable diclaration ends here

// Audio player initialization and all releated data goes here
  bool _duration = true;

  bool SongsRepeat = true;

  final audioPlayer = AudioPlayer();
  bool isPlaying = false;
  Duration duration = Duration.zero;
  Duration position = Duration.zero;
  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Future<File?> getAudioFileFromAppFolder(String filename) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    return File(filePath);
  }

  Future<void> setAudio() async {
    SongsRepeat
        ? await audioPlayer.setReleaseMode(ReleaseMode.loop)
        : await audioPlayer.setReleaseMode(ReleaseMode.stop);
    // print(widget.path.toString());

    // repeat the song when completed
    await audioPlayer.setReleaseMode(ReleaseMode.loop);
    await audioPlayer
        .play(UrlSource(
            "https://codesuffer.com/Shahroz/moodsync/audio/${widget.name}"))
        .then(
          (value) {},
        );
    if (mounted) {
      audioPlayer.resume();
      setState(() {
        fetching = false;
      });
      print("fsdkjak-----------------------------------------");
    }
  }

  bool fetching = true;
  initializeAudioplayer() {
    //listen to the states : playing, paused,stopped
    audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state == PlayerState.playing;
        });
      }
    });
    //listen to audio duration
    audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          duration = newDuration;
        });
      }
    });
    //listen to audio position
    audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          position = newPosition;
        });
      }
    });
  }

// audio player initializations ends here

  late final GifController controller1;
  int _fps = 30;
  late PickedFile _image = PickedFile("");
  bool _visible = true;
  //list to get the songs list from the database

  //function to pick the image and convert it to string
  Future imagpicker() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {
      setState(() {
        _image = PickedFile(image.path);
      });
      // Convert the picked file to base64 string
      String? imgge = await readFileAsBase64(File(_image.path));
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString("image_Strings", imgge.toString());
      getStoredImage();
    }
  }

//function to convet the image to String
  Future<String?> readFileAsBase64(File file) async {
    try {
      List<int> bytes = await file.readAsBytes();
      String base64String = base64Encode(bytes);
      return base64String;
    } catch (e) {
      print("Error reading file: $e");
      return null;
    }
  }
  //image to strings function ends here

  // set,remove and retrive the image from the SharedPreference

  getStoredImage() async {
    setState(() {});
    // SharedPreferences prefs = await SharedPreferences.getInstance();
    // String? imgString = prefs.getString("image_Strings");

    // if (imgString != null) {
    //   setState(() {
    //     imag = imgString;
    //   });
    //   convert();
    // } else {
    //   setState(() {
    //     imag = "imageNotFound"; // Set a default value
    //   });
    // }
  }

//Function to covet the image back to image from Strings
  Future convert() async {
    setState(() {
      StringToImage = base64Decode(imag.toString());
    });
  }

//Function to remove the image from sharedPreference

  removeImage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove("image_Strings");
  }

  // set,remove and retrive the image from the SharedPreference functions ends here

  @override
  void initState() {
    // TODO: implement initState
    setAudio();
    initializeAudioplayer();
    controller1 = GifController(vsync: this);

    super.initState();
  }

  @override
  dispose() {
    // Dispose of the GifController
    controller1.dispose();
    // Dispose of the audioPlayer
    audioPlayer.dispose();

    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Container(
      height: MediaQuery.of(context).size.height,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
          image: DecorationImage(
              fit: BoxFit.cover,
              image: NetworkImage(
                  "https://codesuffer.com/Shahroz/moodsync/images/${widget.image}"))),
      child: ClipRRect(
        // make sure we apply clip it properly
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 10),
          child: Container(
            padding: EdgeInsets.only(top: 60),
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            // alignment: Alignment.center,
            color: Color.fromARGB(255, 25, 25, 25).withOpacity(0.7),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                            bottom: 5, left: 10, right: 10),
                        child: AutoSizeText(
                          widget.name.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white),
                          maxLines: 1,
                          minFontSize: 16,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 30),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Singer: ",
                              style: TextStyle(
                                  color:
                                      const Color.fromARGB(255, 204, 202, 202)),
                            ),
                            Text(
                              widget.singer.toString(),
                              style: TextStyle(
                                  color:
                                      const Color.fromARGB(255, 204, 202, 202)),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Entry.offset(
                        yOffset: 120,
                        delay: Duration.zero,
                        visible: _visible,
                        duration: const Duration(seconds: 1),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Gif(
                              fit: BoxFit.fitWidth,
                              height: 85,
                              width: MediaQuery.of(context).size.width * 0.70,
                              image: AssetImage(
                                "assets/images/music_indicator7.gif",
                              ),

                              controller:
                                  controller1, // if duration and fps is null, original gif fps will be used.
                              fps: 8,

                              // duration: const Duration(seconds: 50),
                              autostart: Autostart.loop,
                              placeholder: (context) =>
                                  Center(child: const Text('Loading...')),
                              onFetchCompleted: () {
                                controller1.reset();
                                controller1.forward();
                              },
                            )),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.75,
                        height: 270,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            image: DecorationImage(
                                fit: BoxFit.fill,
                                image: AssetImage(
                                    "assets/images/audioPlayerBg.png"))),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                                fit: BoxFit.fill,
                                "https://codesuffer.com/Shahroz/moodsync/images//${widget.image}")),
                      ),
                      SizedBox(
                        height: 20,
                      )
                    ],
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.only(top: 29, bottom: 10, right: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SizedBox(
                          width: 30,
                        ),
                        GestureDetector(
                          onTap: () {
                            print(SongsRepeat);
                            SongsRepeat
                                ? setState(() {
                                    SongsRepeat = false;
                                  })
                                : setState(() {
                                    SongsRepeat = true;
                                  });
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                                color: SongsRepeat
                                    ? Color.fromARGB(255, 189, 183, 183)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(20)),
                            child: Icon(
                              Icons.repeat,
                              color: Colors.white,
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          formatTime(position),
                          style: TextStyle(color: Colors.white),
                        ),
                        GestureDetector(
                            onTap: () {
                              if (_duration) {
                                setState(() {
                                  _duration = false;
                                });
                              } else {
                                setState(() {
                                  _duration = true;
                                });
                              }
                            },
                            child: _duration
                                ? Text(
                                    formatTime(duration),
                                    style: TextStyle(color: Colors.white),
                                  )
                                : Text(
                                    formatTime(duration - position),
                                    style: TextStyle(color: Colors.white),
                                  ))
                      ],
                    ),
                  ),
                  fetching
                      ? Container(
                          padding:
                              EdgeInsets.only(top: 20, left: 20, right: 20),
                          child: LinearProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.black),
                          ))
                      : Slider(
                          //
                          activeColor: Color.fromARGB(255, 134, 129, 129),
                          inactiveColor: Colors.white,
                          thumbColor: Colors.blue,

                          min: 0,
                          max: duration.inSeconds.toDouble(),
                          value: position.inSeconds.toDouble(),
                          onChanged: (value) async {
                            final position = Duration(seconds: value.toInt());
                            await audioPlayer.seek(position);
                            //optional: play audio if was paused
                            // await audioPlayer.resume();
                          },
                        ),
                  Container(
                    padding: EdgeInsets.only(top: 30),
                    // color: Colors.red,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (isPlaying) {
                              audioPlayer.pause();
                              controller1.stop();
                              _visible = false;
                            } else {
                              audioPlayer.resume();
                              controller1.repeat();
                              _visible = true;
                            }
                          },
                          child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    width: 2,
                                    color: Colors.white,
                                  )),
                              child: isPlaying
                                  ? Icon(
                                      Icons.pause,
                                      size: 35,
                                      color: Colors.white,
                                    )
                                  : Icon(
                                      Icons.play_arrow,
                                      size: 35,
                                      color: Colors.white,
                                    )),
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
    ));
  }
}
