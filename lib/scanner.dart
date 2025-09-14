import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:rail_matrix/login_page.dart';
import 'package:rail_matrix/qr_details.dart';
import 'package:rail_matrix/splash_screen.dart';

class Scanner extends StatefulWidget {
  const Scanner({super.key});

  @override
  State<Scanner> createState() => _ScannerState();
}

class _ScannerState extends State<Scanner> {
  late MobileScannerController controller;
  final storage = FlutterSecureStorage();
  bool _isprocessing = false;
  bool torchOn = false;

  void _handleCode(String barcode) async {
    setState(() {
      _isprocessing = true;
    });
    if (torchOn) {
      setState(() {
        torchOn = false;
      });
      controller.toggleTorch();
    }
    final qrData = barcode.split(".");
    if (qrData.length == 2) {
      final token = await storage.read(key: "jwt");
      try {
        final response = await post(
          Uri.parse("http://192.168.0.103:5000/details"),
          headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          },
          body: jsonEncode({"uid": qrData[0], "hmac": qrData[1]}),
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => QrDetails(itemData: data)),
          );
        } else if (response.statusCode == 403) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(jsonDecode(response.body)["error"]),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Login to continue"),
              backgroundColor: Colors.red,
            ),
          );
          await storage.delete(key: "jwt");
          Navigator.pushReplacementNamed(context, "/login");
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Server unreachable OR No internet"),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() {
          _isprocessing = false;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid QR"), backgroundColor: Colors.red),
      );
    }
    setState(() {
      _isprocessing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    // TODO: implement dispose
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Scan QR"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await storage.delete(key: "jwt");
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => SplashScreen()),
              );
            },
            icon: Icon(Icons.logout),
            color: Colors.red,
          ),
        ],
        leading: Icon(Icons.qr_code),
        backgroundColor: Colors.grey[100],
      ),
      body: _isprocessing
          ? Center(child: CircularProgressIndicator.adaptive())
          : Stack(
              children: [
                // Fullscreen camera scanner
                MobileScanner(
                  controller: controller,
                  onDetect: (capture) {
                    final barcode = capture.barcodes.first.rawValue;
                    if (barcode != null) {
                      _handleCode(barcode);
                    }
                  },
                ),
                // Top bar with torch button
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(100, 0, 0, 0),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        torchOn ? Icons.flash_on : Icons.flash_off,
                        color: Colors.white,
                        size: 35,
                      ),
                      onPressed: () {
                        controller.toggleTorch();
                        setState(() {
                          torchOn = !torchOn;
                        });
                      },
                      padding: EdgeInsets.all(10),
                    ),
                  ),
                ),

                // Center overlay box
                Center(
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.green, width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
