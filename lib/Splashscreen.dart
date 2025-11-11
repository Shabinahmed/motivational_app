import 'package:flutter/material.dart';
import 'package:motivatinal_app/main.dart';

class Splashscreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  Splashscreen({required this.toggleTheme});


  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 2), (){
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainPage(toggleTheme: widget.toggleTheme))
      );
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF151b24),
      body: Center(
        child: Image.asset(
          'asset/logo.png', // Make sure this path is correct
          width: 360,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
