import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

class ResultScreen extends StatefulWidget {
  final String presentationUrl;

  const ResultScreen({super.key, required this.presentationUrl});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _isLoading = true;
  String? _localFilePath;
  String? _error;
  bool _isPDF = false;

  @override
  void initState() {
    super.initState();
    _downloadFile();
  }

  Future<void> _downloadFile() async {
    try {
      setState(() => _isLoading = true);

      _isPDF = widget.presentationUrl.toLowerCase().endsWith('.pdf');

      final response = await http.get(Uri.parse(widget.presentationUrl));

      if (response.statusCode == 200) {
        final dir = await getApplicationDocumentsDirectory();
        final extension = _isPDF ? 'pdf' : 'pptx';
        final file = File('${dir.path}/presentation_${DateTime.now().millisecondsSinceEpoch}.$extension');
        await file.writeAsBytes(response.bodyBytes);

        setState(() {
          _localFilePath = file.path;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to download file: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveToDevice() async {
    if (_localFilePath == null) return;

    try {
      var status = await Permission.storage.request();
      if (status.isDenied) {
        status = await Permission.manageExternalStorage.request();
      }

      if (status.isGranted || status.isLimited) {
        final directory = Platform.isAndroid
            ? Directory('/storage/emulated/0/Download')
            : await getApplicationDocumentsDirectory();

        final extension = _isPDF ? 'pdf' : 'pptx';
        final fileName = 'MagicSlides_${DateTime.now().millisecondsSinceEpoch}.$extension';
        final newPath = '${directory.path}/$fileName';

        await File(_localFilePath!).copy(newPath);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Saved to: $newPath')),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Storage permission denied')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving file: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Presentation'),
        actions: [
          if (_localFilePath != null)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: _saveToDevice,
              tooltip: 'Save to Device',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Downloading presentation...'),
          ],
        ),
      )
          : _error != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _downloadFile,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      )
          : _localFilePath != null
          ? _isPDF
          ? PDFView(
        filePath: _localFilePath!,
        enableSwipe: true,
        swipeHorizontal: true,
        autoSpacing: false,
        pageFling: true,
        onError: (error) {
          setState(() => _error = 'Error loading PDF: $error');
        },
      )
          : Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.slideshow, size: 80, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                'Presentation Ready!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Your PowerPoint presentation has been generated.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saveToDevice,
                icon: const Icon(Icons.download),
                label: const Text('Download to Device'),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Create Another'),
              ),
            ],
          ),
        ),
      )
          : const Center(child: Text('Something went wrong')),
    );
  }
}