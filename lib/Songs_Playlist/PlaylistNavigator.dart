// import 'package:awesome_dialog/awesome_dialog.dart';

import 'package:flutter/material.dart';
import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:moodsync/Songs_Playlist/Happy.dart';
import 'package:moodsync/Songs_Playlist/Neutral.dart';
import 'package:moodsync/Songs_Playlist/Sad.dart';

class Navigator_file extends StatefulWidget {
  Navigator_file({Key? key}) : super(key: key);

  @override
  State<Navigator_file> createState() => _Navigator_fileState();
}

class _Navigator_fileState extends State<Navigator_file> {
  /// Controller to handle PageView and also handles initial page
  final _pageController = PageController(initialPage: 0);

  /// Controller to handle bottom nav bar and also handles initial page
  final _controller = NotchBottomBarController(index: 0);

  int maxCount = 3;
  var colr = Colors.black;
  void checkTheme() {
    final Brightness brightness = Theme.of(context).brightness;
    setState(() {
      colr = brightness == Brightness.light
          ? const Color.fromARGB(255, 40, 119, 255)
          : const Color.fromARGB(255, 24, 24, 23);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// widget list
  final List<Widget> bottomBarPages = [
    HappySongs(),
    SadSongs(),
    NeutralSongs()
  ];

  @override
  Widget build(BuildContext context) {
    checkTheme();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colr,
        automaticallyImplyLeading: false,
        title: Text(
          "Modify Playlist",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: List.generate(
            bottomBarPages.length, (index) => bottomBarPages[index]),
      ),
      extendBody: true,
      bottomNavigationBar: (bottomBarPages.length <= maxCount)
          ? Padding(
              padding: const EdgeInsets.only(bottom: 33),
              child: AnimatedNotchBottomBar(
                /// Provide NotchBottomBarController
                notchBottomBarController: _controller,
                color: colr,
                showLabel: true,
                itemLabelStyle:
                    TextStyle(fontWeight: FontWeight.bold, color: Colors.white),

                // notchShader: const SweepGradient(
                //   startAngle: 0,
                //   endAngle: pi / 2,
                //   colors: [Colors.red, Colors.green, Colors.orange],
                //   tileMode: TileMode.mirror,
                // ).createShader(Rect.fromCircle(center: Offset.zero, radius: 8.0)),
                notchColor: colr,

                /// restart app if you change removeMargins
                removeMargins: false,
                bottomBarWidth: 500,
                durationInMilliSeconds: 300,
                bottomBarItems: [
                  BottomBarItem(
                    inActiveItem: Image(
                        width: 40,
                        height: 40,
                        image: AssetImage("assets/images/emoji_happy.gif")),
                    activeItem: Image(
                        width: 80,
                        height: 80,
                        image: AssetImage("assets/images/emoji_happy.gif")),
                    itemLabel: 'Happy',
                  ),
                  BottomBarItem(
                    inActiveItem: Image(
                        width: 40,
                        height: 40,
                        image: AssetImage("assets/images/emoji_sad.gif")),
                    activeItem: Image(
                        width: 40,
                        height: 40,
                        image: AssetImage("assets/images/emoji_sad.gif")),
                    itemLabel: 'Sad',
                  ),
                  const BottomBarItem(
                    inActiveItem: Image(
                        width: 40,
                        height: 40,
                        image: AssetImage("assets/images/emoji_neutral.gif")),
                    activeItem: Image(
                        width: 40,
                        height: 40,
                        image: AssetImage("assets/images/emoji_neutral.gif")),
                    itemLabel: "Neutral",
                  ),
                ],
                onTap: (index) {
                  /// perform action on tab change and to update pages you can update pages without pages
                  // log('current selected index $index');
                  _pageController.jumpToPage(index);
                },
                kIconSize: 24.0, // Provide the required kIconSize parameter
                kBottomRadius: 12.0,
              ),
            )
          : null,
    );
  }
}
