import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../models/login_response.dart';
import 'package:http/http.dart' as http;

class FaceVerificationPage extends StatefulWidget {
  final LoginResponse user; 

  const FaceVerificationPage({Key? key, required this.user}) : super(key: key);

  @override
  State<FaceVerificationPage> createState() => _FaceVerificationPageState();
}

class _FaceVerificationPageState extends State<FaceVerificationPage> {
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isProcessing = false;
  String _resultMessage = '';
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  // Initialize camera (front camera preferred)
  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.front,
      );

      _controller = CameraController(frontCamera, ResolutionPreset.medium);
      _initializeControllerFuture = _controller!.initialize();

      await _initializeControllerFuture;
      setState(() => _isInitialized = true);
    } catch (e) {
      print('Camera initialization error: $e');
      setState(() => _resultMessage = 'Camera initialization failed.');
    }
  }

  // Capture and send to Flask API
  Future<void> _verifyFace() async {
    if (!_isInitialized || _controller == null) return;

    setState(() {
      _isProcessing = true;
      _resultMessage = 'Verifying...';
    });

    try {
      // Capture image from camera
      final XFile picture = await _controller!.takePicture();
      final bytes = await picture.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Send to Flask API
      //const String apiUrl = 'http://127.0.0.1:5000/liveness'; // Flask endpoint
      const String apiUrl = 'https://flask-api-450897469223.asia-south1.run.app/liveness';
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'image_base64': base64Image,
          'compId': widget.user.compId,
          }),
      );

      print('📤 Sent image to Flask. Status: ${response.statusCode}');
      print('📥 Flask response: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        final bool isLive = jsonResponse['is_live'] ?? false;
        final bool isMatched = jsonResponse['is_matched'] ?? false;
        final String? employeeName = jsonResponse['employee_name'];

        setState(() {
          if (isLive && isMatched) {
            _resultMessage =
                "✅ Face Verified - ${employeeName ?? 'Unknown'}";
          } else if (isLive && !isMatched) {
            _resultMessage = "⚠️ Live Face Detected but Not Matched";
          } else {
            _resultMessage = "❌ Fake or Non-Live Face";
          }
        });
      } else {
        setState(() {
          _resultMessage = '❌ Server Error: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error during verification: $e');
      setState(() {
        _resultMessage = 'Error during verification: $e';
      });
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  // UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Verification')),
      body: _isInitialized
          ? Column(
              children: [
                Expanded(child: CameraPreview(_controller!)),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _isProcessing ? null : _verifyFace,
                  icon: const Icon(Icons.verified_user),
                  label: const Text('Verify Face'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 24,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _resultMessage,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _resultMessage.contains('✅')
                        ? Colors.green
                        : _resultMessage.contains('⚠️')
                        ? Colors.orange
                        : Colors.red,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
