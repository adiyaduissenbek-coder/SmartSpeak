import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'dart:convert';
void main() {
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RecorderScreen(),
    );
  }
}
class RecorderScreen extends StatefulWidget {
  const RecorderScreen({super.key});
  @override
  State<RecorderScreen> createState() => _RecorderScreenState();
}
class _RecorderScreenState extends State<RecorderScreen> {
  final AudioRecorder recorder = AudioRecorder();
  bool isRecording = false;
  String resultText = "";
  Future<String> getFilePath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/recording.m4a';
  }
  Future<void> startRecording() async {
    if (await recorder.hasPermission()) {
      final path = await getFilePath();
      await recorder.start(
        const RecordConfig(),
        path: path,
      );
      setState(() {
        isRecording = true;
      });
    }
  }
  Future<void> stopRecording() async {
    final path = await recorder.stop();
    setState(() {
      isRecording = false;
    });
    if (path != null) {
      await sendToServer(path);
    }
  }
  Future<void> sendToServer(String path) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://10.0.2.2:8000/analyze'),
    );
    request.files.add(await http.MultipartFile.fromPath('file', path));
    var response = await request.send();
    var responseData = await response.stream.bytesToString();
    var jsonData = jsonDecode(responseData);
    setState(() {
      resultText =
          "Original:\n${jsonData["original"]}\n\nCorrected:\n${jsonData["corrected"]}";
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Speak English")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: isRecording ? stopRecording : startRecording,
              child: Text(isRecording ? "Stop Recording" : "Start Recording"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(resultText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
