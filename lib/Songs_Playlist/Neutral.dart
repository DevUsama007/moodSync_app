import 'package:flutter/material.dart';
import 'dart:io';
import 'package:floating_draggable_widget/floating_draggable_widget.dart';
import 'package:flutter_dialogs/flutter_dialogs.dart';
import 'package:file_picker/file_picker.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
import 'package:moodsync/Songs_Playlist/PlaylistModification.dart';
import 'package:moodsync/audio_players/ModifyPlaylistAudioPlayer.dart';
import 'package:theme_provider/theme_provider.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NeutralSongs extends StatefulWidget {
  const NeutralSongs({super.key});

  @override
  State<NeutralSongs> createState() => _NeutralSongsState();
}

class _NeutralSongsState extends State<NeutralSongs> {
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

  String imagepath = "assets/images/appBackground3.png";
  String gener = "Neutral";
  PlayListModification modifier = PlayListModification();

  bool processing = false;
  bool inserting = false;
  bool songsList = true;
  var get;
  bool list_empty = false;
  File? FileToSave;
  String? filename;
  bool _isButtonEnabled = true;
  TextEditingController singer = TextEditingController();
  late PlatformFile file;
  var list = [];

  // get the list of audio from database
  Future getSongsList() async {
    try {
      await getUserId();
      list.clear();
      setState(() {
        processing = true;
      });
      var res = await http
          .post(Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/get_songs.php"), body: {
        "user_id": id.toString(),
        "gener": gener.toString(),
      });
      var result = jsonDecode(res.body);

      if (result.toString() == '[]') {
        setState(() {
          processing = false;
          list_empty = true;
        });
        print("list is empty");
      } else {
        setState(() {
          processing = false;
          list_empty = false;
        });
        setState(() {
          list.addAll(result);
        });
        print("customer id" + result[0]['song_title']);
      }
    } catch (e) {
      print("check your internet connection");
      showTheError("Failed to get the data");
      setState(() {
        processing = false;
        list_empty = true;
      });
      print(e);
      print(HttpStatus.notFound);
    }
  }

  // getSongsList ends here
  // audio file picker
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
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: Text(
                          gener.toString(),
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  AutoSizeText(
                    style: TextStyle(color: Colors.white),
                    filename == null || filename == ""
                        ? "select file"
                        : file.name.toString(),
                    maxLines: 2,
                    minFontSize: 14,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Text(
                    "Singer Name",
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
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
                          prefixIcon: Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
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
                                style: TextStyle(color: Colors.white))),
                        TextButton(
                            onPressed: _isButtonEnabled
                                ? () {
                                    addSong();
                                    Navigator.pop(context);
                                    print("poped successfuly");
                                    getSongsList();
                                  }
                                : null,
                            child: Text("Add",
                                style: TextStyle(color: Colors.white))),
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

  //  song adds to database start here
  Future addSong() async {
    try {
      setState(() {
        inserting = true;
      });
      var res = await http
          .post(Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/add_songs.php"), body: {
        "user_id": id.toString(),
        "song_gener": gener.toString(),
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
        setState(() {
          inserting = false;
        });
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
      showTheError("Error Occured");
    }
  }
// songs add in the database ends here

// Delete the songs
  Future deleteSongs(String song_title) async {
    try {
      print(id);
      var res = await http.post(
          Uri.parse("https://codesuffer.com/Shahroz/moodsync/api_files/delete_songs.php"),
          body: {
            "user_id": id.toString(),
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

  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      imagepath = brightness == Brightness.light
          ? "assets/images/appBackground3.png"
          : "assets/images/appBackground5.png";
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getSongsList();
  }

  @override
  dispose() {
    list.clear();

    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var controller = ThemeProvider.controllerOf(context);

    // Call checkTheme() here in the build method
    checkTheme();

    return processing
        ? Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                  fit: BoxFit.cover, image: AssetImage(imagepath)),
            ),
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 180,
                  height: 180,
                  child: Image(
                      image: AssetImage("assets/images/image_processing.gif")),
                ),
              ],
            ),
          )
        : FloatingDraggableWidget(
            floatingWidget: FloatingActionButton(
              backgroundColor: Theme.of(context).bottomAppBarTheme.color,
              foregroundColor: Colors.white,
              onPressed: () {
                pickAudioFile();
              },
              child: Icon(Icons.add, size: 35),
            ),
            floatingWidgetHeight: 50,
            floatingWidgetWidth: 50,
            dx: 160,
            dy: 390,
            mainScreenWidget: Scaffold(
                body: list_empty
                    ? Container(
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              fit: BoxFit.cover, image: AssetImage(imagepath)),
                        ),
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                                onPressed: () {
                                  getSongsList();
                                },
                                child: Text("retry")),
                            Lottie.asset(
                              'assets/images/empty_list.json',
                              height: 180,
                            ),
                            Container(
                              child: Center(
                                  child: Text(
                                "List Empty",
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 20),
                              )),
                            ),
                          ],
                        ),
                      )
                    : Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                              fit: BoxFit.cover, image: AssetImage(imagepath)),
                        ),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  "Playlist",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 25),
                                ),
                              ),
                              Column(
                                children: List.generate(list.length, (index) {
                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => MPAPlayer(
                                              name: list[index]["song_title"]
                                                  .toString(),
                                            ),
                                          ));
                                    },
                                    child: Container(
                                      margin: EdgeInsets.only(bottom: 10),
                                      decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .dialogBackgroundColor
                                              .withOpacity(0.6),
                                          borderRadius:
                                              BorderRadius.circular(7)),
                                      child: ListTile(
                                        leading: Icon(
                                          Icons.music_note,
                                          color: Colors.green,
                                          size: 35,
                                        ),
                                        title: AutoSizeText(
                                          style: TextStyle(color: Colors.white),
                                          list[index]["song_title"].toString(),
                                          minFontSize: 16,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Row(
                                          children: [
                                            Text(
                                                style: TextStyle(
                                                    color: const Color.fromARGB(
                                                        255, 220, 214, 214)),
                                                "Singer : ${list[index]['song_singer']}"),
                                          ],
                                        ),
                                        trailing: GestureDetector(
                                            onTap: () {
                                              print(id);
                                              showPlatformDialog(
                                                context: context,
                                                builder: (context) =>
                                                    BasicDialogAlert(
                                                  title: Text(
                                                    "Delete",
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                  content: Text(
                                                    list[index]["song_title"],
                                                    style: TextStyle(
                                                        color: Colors.white),
                                                  ),
                                                  actions: <Widget>[
                                                    BasicDialogAction(
                                                      title: Text(
                                                        "Cancel",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      onPressed: () {
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                    BasicDialogAction(
                                                      title: Text(
                                                        "Delete",
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      onPressed: () {
                                                        deleteSongs(list[index]
                                                                ["song_title"]
                                                            .toString());
                                                        Navigator.pop(context);
                                                      },
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                            child: Icon(
                                              Icons.delete,
                                              color: Colors.white,
                                            )),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              SizedBox(
                                height: 90,
                              )
                            ],
                          ),
                        ),
                      )));
  }

  // / check the file is already in the folder or not And Store the file according to result
  Future<void> saveFileToAppFolderCheck(File file) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    File filetoCopy = File(filePath);
    if (await filetoCopy.exists()) {
      showTheResult("file already exists");
      setState(() {
        inserting = false;
      });
      print("store in storage");
      print("file already exists");
    } else {
      String newPath = '${appDirectory.path}/${file.path.split('/').last}';
      await file.copy(newPath);

      showTheResult("File Added Successfully");
      setState(() {
        inserting = false;
      });
      getSongsList();

      print("store in storage2");
    }
  }

  Future<void> deleteFileFromAppFolder(String filename) async {
    Directory appDirectory = await getApplicationDocumentsDirectory();
    String filePath = '${appDirectory.path}/$filename';
    File fileToDelete = File(filePath);

    if (await fileToDelete.exists()) {
      await fileToDelete.delete();
      showTheResult("Song deleted");
      print('File deleted successfully');
    } else {
      showTheResult("File Deleted");
      print('File does not exist');
    }
  }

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
