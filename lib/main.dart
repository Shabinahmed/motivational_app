import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:motivatinal_app/Splashscreen.dart';
import 'package:motivatinal_app/permission_helper.dart';
import 'package:motivatinal_app/quote_model.dart';
import 'package:motivatinal_app/reminder_screen.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'favourite_list_screen.dart';
import 'notification_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(QuoteAdapter());
  await Hive.openBox<Quote>('favorites');
  await NotificationService.init();
  await PermissionHelper.ensureExactAlarmPermission();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode =
      _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Motivation Quotes',
      theme: ThemeData.light().copyWith(
        iconTheme: IconThemeData(color: Colors.black),
      ),
      darkTheme: ThemeData.dark().copyWith(
        iconTheme: IconThemeData(color: Colors.white),
      ),
      themeMode: _themeMode,
      home: MainPage(toggleTheme: toggleTheme),
    );
  }
}

class MainPage extends StatefulWidget {
  final VoidCallback toggleTheme;

  MainPage({required this.toggleTheme});
  @override
  _MainState createState() => _MainState();
}

class _MainState extends State<MainPage> {
  String quote = "";
  String owner = "";
  String imglink = "";
  bool working = false;
  ScreenshotController screenshotController = ScreenshotController();

  int _selectedIndex = -1; // 👈 selected button track karega

  @override
  void initState() {
    super.initState();
    getQuote();
  }

  // 🔹 Get random Quote from API
  getQuote() async {
    try {
      setState(() {
        working = true;
        quote = "";
        imglink = "";
        owner = "";
      });
      var response = await http.post(
        Uri.parse('http://api.forismatic.com/api/1.0/'),
        body: {"method": "getQuote", "format": "json", "lang": "en"},
      );
      setState(() {
        try {
          var res = jsonDecode(response.body);
          owner = res["quoteAuthor"].toString().trim();
          quote = res["quoteText"].replaceAll("â", " ");
          getImg(owner);
        } catch (e) {
          getQuote();
        }
      });
    } catch (e) {
      offline();
    }
  }

  // 🔹 Offline fallback
  offline() {
    setState(() {
      owner = "Janet Fitch";
      quote = "The phoenix must burn to emerge";
      imglink = "";
      working = false;
    });
  }

  // 🔹 Copy Quote
  copyQuote() {
    Clipboard.setData(ClipboardData(text: "$quote\n- $owner"));
    Fluttertoast.showToast(
      msg: "Quote Copied",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.black87,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  // 🔹 Share Quote
  shareQuote() async {
    final image = await screenshotController.capture();
    if (image != null) {
      final directory = await getApplicationDocumentsDirectory();
      String path =
          '${directory.path}/screenshot_${DateTime.now().toIso8601String()}.png';
      File(path).writeAsBytesSync(image);
      Share.share("Check out this quote:\n$quote\n- $owner");
    }
  }

  // 🔹 Fetch Image
  getImg(String name) async {
    var image = await http.get(Uri.parse(
        "https://en.wikipedia.org/w/api.php?action=query&generator=search&gsrlimit=1&prop=pageimages%7Cextracts&pithumbsize=400&gsrsearch=$name&format=json"));

    setState(() {
      try {
        var res = json.decode(image.body)["query"]["pages"];
        res = res[res.keys.first];
        imglink = res["thumbnail"]["source"];
      } catch (e) {
        imglink = "";
      }
      working = false;
    });
  }

  // 🔹 Draw Image
  Widget drawImg() {
    if (imglink.isEmpty) {
      return Image.asset("asset/offline.jpg", fit: BoxFit.cover);
    } else {
      return Image.network(
        imglink,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child; // Image loaded
          return Image.asset("asset/offline.jpg", fit: BoxFit.cover); // Jab tak load ho rahi hai
        },
        errorBuilder: (context, error, stackTrace) {
          return Image.asset("asset/offline.jpg", fit: BoxFit.cover); // Agar load fail ho jaye
        },
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Screenshot(
        controller: screenshotController,
        child: Stack(
          alignment: Alignment.center,
          fit: StackFit.expand,
          children: <Widget>[
            drawImg(),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 20),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.format_quote,
                          size: 40, color: Colors.white70),
                      SizedBox(height: 10),
                      Text(
                        quote,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 15),
                      Text(
                        owner.isEmpty ? "" : "- $owner",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                IconButton(
                  icon: Icon(Icons.arrow_forward_ios,
                      size: 32, color: Colors.white),
                  onPressed: !working ? getQuote : null,
                ),
              ],
            ),
            Positioned(
              top: 40,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.brightness_6, color: Colors.white),
                    onPressed: widget.toggleTheme,
                  ),
                  Text(
                    "Motivational Quote",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 48),
                ],
              ),
            ),
          ],
        ),
      ),

      // 🚀 Fancy Bottom Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(3, (index) {
              IconData icon;
              VoidCallback? action;

              if (index == 0) {
                icon = Icons.favorite_border;
                action = () async {
                  if (quote.isNotEmpty) {
                    final favBox = Hive.box<Quote>('favorites');
                    final newQuote = Quote(text: quote, author: owner);
                    await favBox.add(newQuote);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => FavoritesScreen()),
                    );
                    Fluttertoast.showToast(
                      msg: "Added to Favorites ❤️",
                      gravity: ToastGravity.BOTTOM,
                    );
                  }
                };
              // } else if (index == 1) {
              //   icon = Icons.alarm;
              //   action = () {
              //     Navigator.push(
              //       context,
              //       MaterialPageRoute(builder: (_) => ReminderScreen()),
              //     );
              //   };
              } else if (index == 1) {
                icon = Icons.content_copy;
                action = quote.isNotEmpty ? copyQuote : null;
              } else {
                icon = Icons.share;
                action = quote.isNotEmpty ? shareQuote : null;
              }

              final isSelected = _selectedIndex == index;
              final disabled = (index == 1 || index == 2) && quote.isEmpty;

              return GestureDetector(
                onTap: disabled
                    ? null
                    : () {
                  setState(() => _selectedIndex = index);
                  if (action != null) action();
                },
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.all(isSelected ? 12 : 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.blue.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: AnimatedScale(
                    scale: isSelected ? 1.15 : 1.0,
                    duration: Duration(milliseconds: 250),
                    child: Icon(
                      icon,
                      size: isSelected ? 30 : 26,
                      color: disabled
                          ? Colors.grey[400]
                          : (isSelected
                          ? Colors.blue
                          : Theme.of(context).iconTheme.color),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
