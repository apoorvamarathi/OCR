// import 'dart:io';
// import 'package:chemi_d/ocr_result.dart';
// import 'package:flutter/material.dart';
// import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
// import 'package:image_picker/image_picker.dart';
// //import 'ocr_result_page.dart';

// class BarcodeScannerPage extends StatefulWidget {
//   const BarcodeScannerPage({super.key});

//   @override
//   _BarcodeScannerPageState createState() => _BarcodeScannerPageState();
// }

// class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
//   final BarcodeScanner _barcodeScanner = BarcodeScanner();
//   bool _isProcessing = false;

//   Future<void> _pickImageAndScan() async {
//     final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
//     if (pickedFile == null) return;

//     setState(() { _isProcessing = true; });

//     final inputImage = InputImage.fromFilePath(pickedFile.path);
//     final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

//     setState(() { _isProcessing = false; });

//     String? barcodeValue;
//     if (barcodes.isNotEmpty) {
//       barcodeValue = barcodes.first.rawValue;
//     }

//     if (barcodeValue != null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Barcode detected: $barcodeValue")),
//       );
//       // Navigate to OCRResultPage (can pass image and barcode for OpenFoodFacts)
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => OCRResultPage(imageFile: File(pickedFile.path)),
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("No barcode detected. Using OCR fallback.")),
//       );
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => OCRResultPage(imageFile: File(pickedFile.path)),
//         ),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _barcodeScanner.close();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Barcode Scanner")),
//       body: Center(
//         child: _isProcessing
//             ? const CircularProgressIndicator()
//             : ElevatedButton(
//                 onPressed: _pickImageAndScan,
//                 child: const Text("Scan Barcode / Capture Image"),
//               ),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:chemi_d/ocr_result.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_barcode_scanning/google_mlkit_barcode_scanning.dart';
import 'package:image_picker/image_picker.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  _BarcodeScannerPageState createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final BarcodeScanner _barcodeScanner = BarcodeScanner();
  bool _isProcessing = false;

  Future<void> _pickImageAndScan() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    setState(() { _isProcessing = true; });

    try {
      final inputImage = InputImage.fromFilePath(pickedFile.path);
      final List<Barcode> barcodes = await _barcodeScanner.processImage(inputImage);

      setState(() { _isProcessing = false; });

      String? barcodeValue;
      if (barcodes.isNotEmpty) {
        barcodeValue = barcodes.first.rawValue;
      }

      if (barcodeValue != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Barcode detected: $barcodeValue"),
            backgroundColor: Colors.green,
          ),
        );
        // Navigate to OCRResultPage with barcode info
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OCRResultPage(
              imageFile: File(pickedFile.path),
              barcode: barcodeValue,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No barcode detected. Using OCR fallback."),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OCRResultPage(imageFile: File(pickedFile.path)),
          ),
        );
      }
    } catch (e) {
      setState(() { _isProcessing = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  void dispose() {
    _barcodeScanner.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Barcode Scanner"),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.qr_code_scanner, size: 80, color: Colors.blue.shade300),
            const SizedBox(height: 20),
            const Text(
              "Barcode Scanner",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                "Scan product barcodes to quickly analyze ingredients",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
            const SizedBox(height: 40),
            _isProcessing
                ? const Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 20),
                      Text("Processing barcode..."),
                    ],
                  )
                : ElevatedButton.icon(
                    onPressed: _pickImageAndScan,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text("Scan Barcode"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30, vertical: 15
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}