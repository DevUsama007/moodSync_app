import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:gif/gif.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:entry/entry.dart';
import 'package:lottie/lottie.dart';
import 'package:path_provider/path_provider.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BgAudio extends StatefulWidget {
  String? userEmotion;
  String? id;
  BgAudio({super.key, required this.userEmotion, required this.id});

  @override
  State<BgAudio> createState() => _BgAudioState();
}

class _BgAudioState extends State<BgAudio> with TickerProviderStateMixin {
  String imag = "";
  Uint8List? StringToImage;
//audioPicker function related variable diclaration
  File? FileToSave;
  String? filename;
  bool _isButtonEnabled = true;
  TextEditingController singer = TextEditingController();
  late PlatformFile file;
//audioPicker function related variable diclaration ends here
  String gener = "Sad";
  bool get_data = false;
  bool list_is_empty = true;
  bool add_new_song = false;
// Audio player initialization and all releated data goes here
  bool _duration = true;
  String SongPlaying = "";
  String SongPlaying_singer = "";
  bool SongsRepeat = true;
  var song_playing_colr = Colors.grey;
  int CurrentIndex = 0;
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

  Future<void> setAudio(File audioFile) async {
    print(audioFile);
    // repeat the song when completed
    SongsRepeat
        ? await audioPlayer.setReleaseMode(ReleaseMode.loop)
        : await audioPlayer.setReleaseMode(ReleaseMode.stop);
    await audioPlayer.setSourceDeviceFile(audioFile!.path);
    audioPlayer.resume();
    initializeAudioplayer();
  }

  initializeAudioplayer() {
    //listen to the states : playing, paused,stopped
    audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state == PlayerState.playing;
        });
        // audioPlayer.onPlayerComplete.listen((event) async {
        //   print("checking");
        //   SongsRepeat == false
        //       ? CurrentIndex + 1 != list.length
        //           ? nextSong()
        //           : null
        //       : await audioPlayer.setReleaseMode(ReleaseMode.loop);
        // });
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

  nextSong() {
    print("next");
    CurrentIndex = CurrentIndex + 1;
    getAudioFileFromAppFolder(list[CurrentIndex]["song_title"]);
    initializeAudioplayer();
    setState(() {
      SongPlaying = list[CurrentIndex]["song_title"];
      SongPlaying_singer = list[CurrentIndex]['song_singer'];
      SongPlaying == list[CurrentIndex]["song_title"];
    });
  }
// audio player initializations ends here

  late final GifController controller1;
  int _fps = 30;
  late PickedFile _image = PickedFile("");
  bool _visible = true;
  //list to get the songs list from the database
  var list = [];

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
  var cont_colr = Colors.amber;
  // check the theme of the app
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;

    setState(() {
      cont_colr = brightness == Brightness.light ? Colors.amber : Colors.orange;
    });
  }

  @override
  void initState() {
    // TODO: implement initState

    controller1 = GifController(vsync: this);
    getStoredImage();
    getSongsList();

    super.initState();
  }

  @override
  dispose() {
    // Dispose of the GifController
    controller1.dispose();
    // Dispose of the audioPlayer
    audioPlayer.dispose();
    print("dispose");
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    checkTheme();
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
                          SongPlaying,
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
                        padding: const EdgeInsets.only(bottom: 3),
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
                              SongPlaying_singer,
                              style: TextStyle(
                                  color:
                                      const Color.fromARGB(255, 204, 202, 202)),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Gener: ",
                              style: TextStyle(
                                  color:
                                      const Color.fromARGB(255, 204, 202, 202)),
                            ),
                            Text(
                              widget.userEmotion.toString(),
                              style: TextStyle(
                                  color:
                                      const Color.fromARGB(255, 204, 202, 202)),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  get_data
                      ? Container(
                          width: MediaQuery.of(context).size.width * 0.75,
                          height: 380,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 180,
                                height: 180,
                                child: Image(
                                    image: AssetImage(
                                        "assets/images/image_processing.gif")),
                              ),
                            ],
                          ),
                        )
                      : Column(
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
                                    width: MediaQuery.of(context).size.width *
                                        0.70,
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
                                    width: MediaQuery.of(context).size.width *
                                        0.75,
                                    height: 260,
                                    decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                            blurStyle: BlurStyle.normal,
                                            spreadRadius: 0.7, // spread radius
                                            blurRadius: 10, // blur radius

                                            offset: Offset(0.0,
                                                10), // changes position of shadow
                                            color: Color.fromARGB(
                                                255, 20, 20, 20)),
                                        BoxShadow(
                                            spreadRadius: 0,
                                            blurRadius: 0,
                                            color:
                                                Color.fromARGB(255, 25, 25, 25)
                                                    .withOpacity(0.7),
                                            offset: Offset(-5, 0)),
                                        BoxShadow(
                                            spreadRadius: 0,
                                            blurRadius: 0,
                                            color:
                                                Color.fromARGB(255, 25, 25, 25)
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
                                      width: MediaQuery.of(context).size.width *
                                          0.75,
                                      height: 270,
                                      decoration: BoxDecoration(),
                                      child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10),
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
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          width: 40,
                        ),
                        GestureDetector(
                          onTap: CurrentIndex - 1 < 0
                              ? null
                              : () {
                                  CurrentIndex = CurrentIndex - 1;
                                  getAudioFileFromAppFolder(
                                      list[CurrentIndex]["song_title"]);
                                  initializeAudioplayer();
                                  setState(() {
                                    SongPlaying =
                                        list[CurrentIndex]["song_title"];
                                    SongPlaying_singer =
                                        list[CurrentIndex]['song_singer'];
                                    SongPlaying ==
                                        list[CurrentIndex]["song_title"];
                                  });
                                },
                          child: Icon(
                            Icons.skip_previous_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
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
                        GestureDetector(
                          onTap: CurrentIndex + 1 != list.length
                              ? () {
                                  CurrentIndex = CurrentIndex + 1;
                                  getAudioFileFromAppFolder(
                                      list[CurrentIndex]["song_title"]);
                                  initializeAudioplayer();
                                  setState(() {
                                    SongPlaying =
                                        list[CurrentIndex]["song_title"];
                                    SongPlaying_singer =
                                        list[CurrentIndex]['song_singer'];
                                    SongPlaying ==
                                        list[CurrentIndex]["song_title"];
                                  });
                                }
                              : null,
                          child: Icon(
                            Icons.skip_next_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              shape: ContinuousRectangleBorder(
                                  borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(80),
                                      topRight: Radius.circular(80))),
                              enableDrag: true,
                              backgroundColor: Color.fromARGB(255, 37, 37, 37),
                              context: context,
                              builder: (context) {
                                return Container(
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: Icon(
                                          Icons.drag_handle_sharp,
                                          size: 35,
                                          color:
                                              Color.fromARGB(255, 84, 82, 82),
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 15),
                                        width:
                                            MediaQuery.of(context).size.width,
                                        height: 60,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Playlist: ${widget.userEmotion}",
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                print("click");
                                                setState(() {
                                                  add_new_song = true;
                                                });
                                                Navigator.pop(context);
                                                pickAudioFile();
                                              },
                                              child: Icon(
                                                Icons.add,
                                                size: 35,
                                                color: Colors.white,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.4,
                                        width:
                                            MediaQuery.of(context).size.width,
                                        child: list.isEmpty
                                            ? Center(
                                                child: Container(
                                                  width: 250,
                                                  height: 250,
                                                  child: Lottie.asset(
                                                    'assets/images/empty_list.json',
                                                    height: 120,
                                                  ),
                                                ),
                                              )
                                            : SingleChildScrollView(
                                                child: Column(
                                                  children: List.generate(
                                                      list.length, (index) {
                                                    SongPlaying ==
                                                            list[index]
                                                                ["song_title"]
                                                        ? song_playing_colr =
                                                            Colors.red
                                                        : song_playing_colr =
                                                            Colors.grey;
                                                    return Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 10,
                                                              vertical: 10),
                                                      // height: 50,

                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Column(
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .music_note,
                                                                color: Colors
                                                                    .green,
                                                                size: 35,
                                                              ),
                                                            ],
                                                          ),
                                                          GestureDetector(
                                                            onTap: () {
                                                              setState(() {
                                                                CurrentIndex =
                                                                    index;
                                                              });
                                                              SongPlaying ==
                                                                      list[index]
                                                                          [
                                                                          'song_title']
                                                                  ? print(
                                                                      "already playing")
                                                                  : getAudioFileFromAppFolder(
                                                                      list[index]
                                                                          [
                                                                          "song_title"]);
                                                              initializeAudioplayer();
                                                              setState(() {
                                                                SongPlaying = list[
                                                                        index][
                                                                    "song_title"];
                                                                SongPlaying_singer =
                                                                    list[index][
                                                                        'song_singer'];
                                                                SongPlaying ==
                                                                        list[index]
                                                                            [
                                                                            "song_title"]
                                                                    ? setState(
                                                                        () {
                                                                        song_playing_colr =
                                                                            Colors.red;
                                                                      })
                                                                    : setState(
                                                                        () {
                                                                        song_playing_colr =
                                                                            Colors.grey;
                                                                      });
                                                              });
                                                              Navigator.pop(
                                                                  context);
                                                            },
                                                            child: Container(
                                                              margin: EdgeInsets
                                                                  .symmetric(
                                                                      horizontal:
                                                                          15),
                                                              width: MediaQuery.of(
                                                                          context)
                                                                      .size
                                                                      .width *
                                                                  0.66,
                                                              child: Column(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  AutoSizeText(
                                                                    list[index][
                                                                            "song_title"]
                                                                        .toString(),
                                                                    style: TextStyle(
                                                                        color:
                                                                            song_playing_colr),
                                                                    minFontSize:
                                                                        16,
                                                                    maxLines: 1,
                                                                    overflow:
                                                                        TextOverflow
                                                                            .ellipsis,
                                                                  ),
                                                                  Text(
                                                                    "Singer : ${list[index]['song_singer']}",
                                                                    style: TextStyle(
                                                                        color: Color.fromARGB(
                                                                            194,
                                                                            203,
                                                                            189,
                                                                            189)),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                          Column(
                                                            children: [
                                                              GestureDetector(
                                                                  onTap: () {
                                                                    print(index
                                                                        .toString());
                                                                    Navigator.pop(
                                                                        context);
                                                                    showPlatformDialog(
                                                                      context:
                                                                          context,
                                                                      builder:
                                                                          (context) =>
                                                                              BasicDialogAlert(
                                                                        title: Text(
                                                                            "Delete"),
                                                                        content:
                                                                            Text(list[index]["song_title"].toString()),
                                                                        actions: <Widget>[
                                                                          BasicDialogAction(
                                                                            title:
                                                                                Text("Cancel"),
                                                                            onPressed:
                                                                                () {
                                                                              Navigator.pop(context);
                                                                            },
                                                                          ),
                                                                          BasicDialogAction(
                                                                            title:
                                                                                Text("Delete"),
                                                                            onPressed:
                                                                                () {
                                                                              if (SongPlaying == list[index]["song_title"].toString()) {
                                                                                showTheResult("Song is Playing");
                                                                              } else {
                                                                                deleteSongs(list[index]["song_title"].toString());
                                                                                Navigator.pop(context);
                                                                              }
                                                                            },
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    );
                                                                  },
                                                                  child: Icon(
                                                                    Icons
                                                                        .delete,
                                                                    color: Colors
                                                                        .white,
                                                                  ))
                                                            ],
                                                          )
                                                        ],
                                                      ),
                                                    );
                                                  }),
                                                ),
                                              ),
                                      )
                                    ],
                                  ),
                                );
                              },
                            );
                          },
                          child: Icon(
                            Icons.playlist_play,
                            size: 40,
                            color: Colors.white,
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
    ));
  }

  // get the list of audio from database
  Future getSongsList() async {
    print("userid ");
    print(widget.id.toString());
    print(widget.userEmotion.toString());
    try {
      list.clear();
      setState(() {
        get_data = true;
      });
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/get_songs.php"),
          body: {
            "user_id": widget.id.toString(),
            "gener": widget.userEmotion.toString(),
          });
      var result = jsonDecode(res.body);

      if (result.toString() == '[]') {
        //means lis of the songs is empty
        setState(() {
          list_is_empty = true;
          get_data = false;
        });
        print("list is empty");
        showAddSongDialogue();
        //  show the dialogue that list is empty
        //need to add new songs
      } else {
        setState(() {
          list.addAll(result);
          list_is_empty = false;
          get_data = false;
        });

        //means list have songs
        //check the list is loaded after adding the new song
        if (add_new_song) {
          null;
        } else {
          setState(() {
            SongPlaying = result[CurrentIndex]['song_title'];
            SongPlaying_singer = list[CurrentIndex]['song_singer'];
            add_new_song = false;
          });
          getAudioFileFromAppFolder(SongPlaying.toString());
          /*
          get the song from the storage
          set the path to audioplayer
          initialize audio player

          
           */
        }

        // show the list in bottom dialogue box
        print(list.length);
        print("customer id" + result[0]['song_title']);
      }
    } catch (e) {
      setState(() {
        get_data = false;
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
                  getSongsList();
                  Navigator.pop(context);
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Failed to Fetch data",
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

      print("check your internet connection");
      // showTheResult("Failed to get the data");

      print(e);
      print(HttpStatus.notFound);
    }
  }

// getSongsList ends here
  // get the Song from phone storage
  getAudioFileFromAppFolder(String filename) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    File fileToGet = File(filePath);
    if (await fileToGet.exists()) {
      setAudio(fileToGet);
      //  if exist then inialize the audio player
    } else {
      if (CurrentIndex < list.length) {
        setState(() {
          CurrentIndex = CurrentIndex + 1;
          SongPlaying = list[CurrentIndex]["song_title"];
          SongPlaying_singer = list[CurrentIndex]['song_singer'];
        });
        getAudioFileFromAppFolder(SongPlaying.toString());
      } else {
        print("Reset your playlist");
      }
      //  file does not exist show the dialogue box
    }
  }

  // get the Song from phone storage ends here
//filePicker function start here
  Future<File?> pickAudioFile() async {
    setState(() {
      singer.text = "";
      filename = "";
    });
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: false,
    );

    if (result != null) {
      file = result.files.first;
      print("name of the file is : ");

      print(file.name);
      print(file.path);
      // set the name and path to the filename and file to save in the datbase and storage
      setState(() {
        FileToSave = File(file.path!);

        filename = file.name;
      });
      print(FileToSave);
      showPlatformDialog(
        context: context,
        builder: (context) => BasicDialogAlert(
          content: Container(
            // color: Colors.amber,
            // height: 200,
            // width: MediaQuery.of(context).size.width,
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Gener:",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: Text(
                          widget.userEmotion.toString(),
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width * 0.6,
                        padding:
                            EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: Colors.black)),
                        child: Center(
                          child: AutoSizeText(
                            filename == null || filename == ""
                                ? "select file"
                                : file.name.toString(),
                            maxLines: 2,
                            minFontSize: 14,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Text(
                    "Singer Name",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width * 0.6,
                    child: TextFormField(
                      controller: singer,
                      onTap: () {
                        setState(() {
                          singer.text == ""
                              ? setState(() {
                                  _isButtonEnabled = true;
                                })
                              : setState(() {
                                  _isButtonEnabled = false;
                                });
                          ;
                        });
                      },
                      style: TextStyle(color: Colors.white),
                      cursorColor: Colors.white,
                      decoration: InputDecoration(
                          // style: TextStyle(color: Colors.pinkAccent),

                          fillColor: Colors.white,
                          labelText: "Singer Name",
                          labelStyle: TextStyle(color: Colors.white),
                          prefixIcon: Icon(Icons.person),
                          hintText: "Enter Singer Name",

                          // focusColor: Colors.white,
                          hintStyle: TextStyle(color: Colors.white)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text("Cancel",
                                style: TextStyle(color: cont_colr))),
                        TextButton(
                          onPressed: _isButtonEnabled
                              ? () async {
                                  await addSong();

                                  getSongsList();
                                  Navigator.pop(context);
                                  print("poped successfuly");
                                }
                              : null,
                          child:
                              Text("Add", style: TextStyle(color: cont_colr)),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      );
    } else {
      print("file not picked");
    }
  }

//filePicker function ends here

//platediagolue to add new song
  showAddSongDialogue() {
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
                pickAudioFile();
                Navigator.pop(context);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Your list is empty",
                    style: TextStyle(color: Colors.white),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  Text("Add Song"),
                ],
              )),
        );
      },
    );
  }

//ends here
//Add the songs to the database
  Future addSong() async {
    try {
      // setState(() {
      //   inserting = true;
      // });
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/add_songs.php"),
          body: {
            "user_id": widget.id.toString(),
            "song_gener": widget.userEmotion.toString(),
            "song_title": filename.toString(),
            "song_singer": singer.text,
          });
      print(res.body);
      var result = jsonDecode(res.body);

      if (result["Success"] == true) {
        // already saved in database

        saveFileToAppFolderCheck(FileToSave!);
      } else if (result["Success"] == false) {
        // due to some issue cannnot store in database
        // setState(() {
        //   inserting = false;
        // });
        showTopSnackBar(
          Overlay.of(context),
          CustomSnackBar.error(
            message: "insertion failed",
          ),
        );
        print("file insertion failed");
      } else {
        saveFileToAppFolderCheck(FileToSave!);
      }
    } catch (e) {
      print("eror in adding");
      showTheError("Error Occured");
    }
  }
//function AddSongs ends here
//Add the songs to the mobile storage

//function AddSongsToTheMobileStorage ends here
  Future<void> saveFileToAppFolderCheck(File file) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    File filetoCopy = File(filePath);
    if (await filetoCopy.exists()) {
      showTheResult("file already exists");
      // setState(() {
      //   inserting = false;
      // });
      print("store in storage");
      print("file already exists");
    } else {
      String newPath = '${appDirectory.path}/${file.path.split('/').last}';
      await file.copy(newPath);

      showTheResult("File Added Successfully");
      // setState(() {
      //   inserting = false;
      // });
      // getSongsList();

      print("store in storage2");
    }
  }

  //delete the song from the database

// Delete the songs
  Future deleteSongs(String song_title) async {
    try {
      var res = await http.post(
          Uri.parse(
              "https://codesuffer.com/Shahroz/moodsync/api_files/delete_songs.php"),
          body: {
            "user_id": "1",
            "songName": song_title.toString(),
          });
      print(res.body);
      var result = jsonDecode(res.body);

      if (result["Success"] == true) {
        deleteFileFromAppFolder(song_title.toString());
        getSongsList();
      } else {
        showTheError("Deletion Failed");
      }
    } catch (e) {
      showTheError("Error Occured");
    }
  }

  //delete the song form the database function ends here
  //delete the song from the mobile storage function starts here
  Future<void> deleteFileFromAppFolder(String filename) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    File fileToDelete = File(filePath);

    if (await fileToDelete.exists()) {
      if (SongPlaying == filename.toString()) {
        showTheResult("Song is Playing");
      } else {
        await fileToDelete.delete();
        showTheResult("Song deleted");
      }
      print('File deleted successfully');
    } else {
      showTheResult("File Deleted");
      print('File does not exist');
    }
  }

  //detete the song from the mobile storage function ends here
  void showTheResult(String message) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.info(
        message: message,
      ),
    );
  }

  void showTheError(String message) {
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.error(
        messagePadding: EdgeInsets.only(top: 10),
        icon: Icon(Icons.error_outline),
        iconPositionTop: -30,
        iconPositionLeft: 140,
        iconRotationAngle: 0,
        message: "Error Occured!",
      ),
    );
  }
}
