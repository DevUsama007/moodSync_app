import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:entry/entry.dart';
import 'package:file_picker/file_picker.dart';
import 'package:gif/gif.dart';
import 'package:image_picker/image_picker.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

import 'package:shared_preferences/shared_preferences.dart';

class OAQMPlayer extends StatefulWidget {
  final SongModel songModel;
  String? songName;
  String? songArtist;
  OAQMPlayer(
      {super.key,
      required this.songModel,
      required this.songName,
      required this.songArtist});

  @override
  State<OAQMPlayer> createState() => _OAQMPlayerState();
}

class _OAQMPlayerState extends State<OAQMPlayer> with TickerProviderStateMixin {
  late final GifController controller1;
  int _fps = 30;
  bool _isproces = true;
  bool _duration = true;

  final audioPlayer = AudioPlayer();
  String imag = "";
  late PickedFile _image = PickedFile("");
  bool _visible = true;
  Uint8List? StringToImage;
//audioPicker function related variable diclaration
  File? FileToSave;
  String? filename;
  bool _isButtonEnabled = true;
  late PlatformFile file;

  String SongPlaying = "";
  String SongPlaying_singer = "";
  bool SongsRepeat = true;
  bool isPlaying = false;

  Duration duration = Duration.zero;
  Duration position = Duration.zero;

  String formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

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
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? imgString = prefs.getString("image_Strings");

    if (imgString != null) {
      setState(() {
        imag = imgString;
      });
      convert();
    } else {
      setState(() {
        imag = "imageNotFound"; // Set a default value
      });
    }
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
  Future setAudio() async {
    print("player");
    SongsRepeat
        ? await audioPlayer.setLoopMode(LoopMode.one)
        : await audioPlayer.setLoopMode(LoopMode.off);
    // repeat the song when completed
    audioPlayer
        .setAudioSource(AudioSource.uri(Uri.parse(widget.songModel.uri!)));
    await audioPlayer.play();
    // audioPlayer
    //     .setAudioSource(AudioSource.uri(Uri.parse(widget.songModel.uri!)));
  }

  inialize_player() {
    //listen to the states : playing, paused,stopped
    // Subscribe to player state changes
    audioPlayer.playerStateStream.listen((playerState) {
      // Handle player state changes here
      if (mounted) {
        setState(() {
          isPlaying =
              audioPlayer.playing; // Update based on actual player state
          print("playing state ${isPlaying}");
        });
      }
    });

    //listen to audio duration
    audioPlayer.durationStream.listen((newDuration) {
      // Handle duration changes here
      if (mounted) {
        setState(() {
          duration = newDuration!;
        });
      }
    });

    //listen to audio position
    audioPlayer.positionStream.listen((newPosition) {
      // Handle position changes here
      if (mounted) {
        setState(() {
          position = newPosition;
        });
      }
    });
  }

  @override
  void initState() {
    // setState(() {
    //   _isproces = true;
    // });
    controller1 = GifController(vsync: this);
    // getStoredImage();
    //set the audio url
    print("AUDIO PLAYER");
    setAudio().then((value) => inialize_player());
    getStoredImage();
    // TODO: implement initState
    super.initState();
  }

  @override
  dispose() {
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
      decoration: StringToImage == null
          ? BoxDecoration(color: Color.fromARGB(255, 30, 29, 29))
          : BoxDecoration(
              image: DecorationImage(
                  fit: BoxFit.cover,
                  image: Image.memory(StringToImage!).image)),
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
                          widget.songName.toString(),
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
                              widget.songArtist.toString(),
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
                      StringToImage == null
                          ? Container(
                              width: MediaQuery.of(context).size.width * 0.75,
                              height: 260,
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                      blurStyle: BlurStyle.normal,
                                      spreadRadius: 0.7, // spread radius
                                      blurRadius: 10, // blur radius

                                      offset: Offset(0.0,
                                          10), // changes position of shadow
                                      color: Color.fromARGB(255, 20, 20, 20)),
                                  BoxShadow(
                                      spreadRadius: 0,
                                      blurRadius: 0,
                                      color: Color.fromARGB(255, 25, 25, 25)
                                          .withOpacity(0.7),
                                      offset: Offset(-5, 0)),
                                  BoxShadow(
                                      spreadRadius: 0,
                                      blurRadius: 0,
                                      color: Color.fromARGB(255, 25, 25, 25)
                                          .withOpacity(0.7),
                                      offset: Offset(5, 0))
                                ],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Image.asset(
                                  "assets/images/audioPlayerBg.png"))
                          : GestureDetector(
                              onDoubleTap: () {
                                print("double tap");
                                removeImage();
                                setState(() {
                                  StringToImage = null;
                                });
                                getStoredImage();
                              },
                              child: Container(
                                width: MediaQuery.of(context).size.width * 0.75,
                                height: 270,
                                decoration: BoxDecoration(),
                                child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      StringToImage!,
                                      fit: BoxFit.cover,
                                    )),
                              ),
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
                        GestureDetector(
                          onTap: () {
                            imagpicker();
                          },
                          child: Icon(
                            color: Colors.white,
                            Icons.image,
                            size: 30,
                          ),
                        ),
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
                  Slider(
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
                            print("click");
                            if (isPlaying) {
                              audioPlayer.pause();
                              controller1.stop();
                              setState(() {
                                _visible = false;
                              });
                            } else {
                              audioPlayer.play();
                              controller1.repeat();
                              setState(() {
                                _visible = true;
                              });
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
