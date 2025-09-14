import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _AuthCheckState();
}

class _AuthCheckState extends State<SplashScreen> {
  final storage = FlutterSecureStorage();
  bool isError = false;
  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    String? token = await storage.read(key: "jwt");
    setState(() {
      isError = false;
    });

    await Future.delayed(Duration(seconds: 1));
    if (token != null) {
      try {
        Response response = await get(
          Uri.parse("http://192.168.0.103:5000/verify-token"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
        ).timeout(Duration(seconds: 10));
        if (response.statusCode == 200) {
          Navigator.pushReplacementNamed(context, "/scanner");
        } else {
          await storage.delete(key: "jwt");
          Navigator.pushReplacementNamed(context, "/login");
        }
      } catch (e) {
        setState(() {
          isError = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Server unreachable OR Internet is not working"),
          ),
        );
      }
    } else {
      Navigator.pushReplacementNamed(context, "/login");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2, size: 50),
            SizedBox(height: 5),
            Text(
              "RailMatrix",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 30),
            isError
                ? ElevatedButton(
                    onPressed: _checkToken,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                    ),
                    child: Text("Retry"),
                  )
                : CircularProgressIndicator.adaptive(),
          ],
        ),
      ),
    );
  }
}
