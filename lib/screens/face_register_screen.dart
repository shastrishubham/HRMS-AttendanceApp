import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:process_run/shell.dart';

class FaceRegisterPage extends StatefulWidget {
  const FaceRegisterPage({super.key});

  @override
  State<FaceRegisterPage> createState() => _FaceRegisterPageState();
}

class _FaceRegisterPageState extends State<FaceRegisterPage> {
  final ImagePicker _picker = ImagePicker();
  String? _embeddingResult;
  bool _isProcessing = false;
  bool _isSuccess = false;

  Future<void> _captureAndEmbed() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null) return;

    final imagePath = picked.path;
    final shell = Shell();

    setState(() {
      _isProcessing = true;
      _isSuccess = false;
      _embeddingResult = null;
    });

    try {
      // 🔹 Call local Python script
      final result = await shell.run('python face_embed.py "$imagePath"');

      setState(() {
        _embeddingResult = result.outText.trim();
        _isSuccess = _embeddingResult != null &&
            _embeddingResult!.isNotEmpty &&
            !_embeddingResult!.toLowerCase().contains("error");
      });

      print("✅ Embedding: $_embeddingResult");
    } catch (e) {
      setState(() {
        _embeddingResult = "Error: $e";
        _isSuccess = false;
      });
      print("❌ $e");
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _captureAndEmbed,
              icon: const Icon(Icons.camera_alt),
              label: Text(
                _isProcessing ? 'Processing...' : 'Capture & Generate Embedding',
              ),
            ),
            const SizedBox(height: 30),

            // 🔹 Status Message
            if (_isProcessing)
              const CircularProgressIndicator()
            else if (_embeddingResult != null)
              _isSuccess
                  ? Column(
                      children: [
                        const Text(
                          "✅ Embeddings generated successfully!",
                          style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _embeddingResult!.length > 200
                              ? "${_embeddingResult!.substring(0, 200)}..."
                              : _embeddingResult!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        const Text(
                          "❌ Error generating embeddings!",
                          style: TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _embeddingResult ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    )
            else
              const Text(
                "📸 Tap the button above to capture a face and generate embeddings.",
                style: TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}
