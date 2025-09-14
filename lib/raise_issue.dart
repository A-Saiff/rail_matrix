import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rail_matrix/scanner.dart';

class RaiseIssue extends StatefulWidget {
  final uid;
  const RaiseIssue({super.key, this.uid});

  @override
  State<RaiseIssue> createState() => _RaiseIssueState();
}

class _RaiseIssueState extends State<RaiseIssue> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final storage = FlutterSecureStorage();
  final ImagePicker _imagePicker = ImagePicker();
  final List<XFile> _images = [];
  bool _sending = false;
  bool isDisabled = true;

  Future<void> _pickImage() async {
    final XFile? img = await _imagePicker.pickImage(source: ImageSource.camera);
    if (img != null) {
      setState(() {
        _images.add(img);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    try {
      final token = await storage.read(key: 'jwt');
      final uri = Uri.parse('http://192.168.0.103:5000/defect');
      final request = MultipartRequest('POST', uri);
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      request.fields['uid'] = widget.uid;
      request.fields['title'] = _titleCtrl.text;
      request.fields['description'] = _descCtrl.text;

      for (var i = 0; i < _images.length; i++) {
        final file = File(_images[i].path);
        final stream = ByteStream(file.openRead());
        final length = await file.length();
        final multipartFile = MultipartFile(
          'images',
          stream,
          length,
          filename: 'img_$i.jpg',
        );
        request.files.add(multipartFile);
      }

      final streamed = await request.send();
      final resp = await Response.fromStream(streamed);
      if (resp.statusCode == 200 || resp.statusCode == 201) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Issue raised')));
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Scanner()),
          (route) => false, // removes all previous pages
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${jsonDecode(resp.body)["error"]}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _titleCtrl.addListener(_updateState);
    _descCtrl.addListener(_updateState);
  }

  void _updateState() {
    setState(() {
      isDisabled = _titleCtrl.text.isEmpty || _descCtrl.text.isEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Raise Issue"),
        centerTitle: true,
        backgroundColor: Colors.grey[100],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      hintText: "Title",
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  SizedBox(height: 8),
                  TextFormField(
                    controller: _descCtrl,
                    decoration: InputDecoration(
                      hintText: "Description",
                      filled: true,
                      fillColor: Colors.white,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.black12),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    minLines: 3,
                    maxLines: 6,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Required" : null,
                  ),
                ],
              ),
            ),
            SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ..._images.map(
                  (x) => ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(8),
                    child: SizedBox(
                      width: 100,
                      height: 100,
                      child: Image.file(File(x.path), fit: BoxFit.cover),
                    ),
                  ),
                ),
                InkWell(
                  onTap: _pickImage,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.camera_alt, size: 35),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _sending || isDisabled ? null : _submit,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 14),
                ),

                child: _sending
                    ? CircularProgressIndicator.adaptive()
                    : Text(
                        "Submit Issue",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
