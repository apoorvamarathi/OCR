
// // import 'dart:io';
// // import 'package:chemi_d/barcode_scanner_page.dart';
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// // import 'package:fl_chart/fl_chart.dart';
// // import 'dart:convert';
// // import 'package:http/http.dart' as http;

// // class OCRIngredientsPage extends StatefulWidget {
// //   @override
// //   _OCRIngredientsPageState createState() => _OCRIngredientsPageState();
// // }

// // class _OCRIngredientsPageState extends State<OCRIngredientsPage> {
// //   File? _imageFile;
// //   String _ocrText = "";
// //   List<Map<String, String>> _analysis = [];

// //   final List<Map<String, String>> harmfulList = [
// //     {"name": "MSG", "impact": "May cause headaches, obesity, allergies"},
// //     {"name": "Sodium Nitrite", "impact": "Linked to cancer risk"},
// //     {"name": "BHA", "impact": "Carcinogenic in high doses"},
// //     {"name": "BHT", "impact": "Hormone disruption"},
// //     {"name": "Potassium Bromate", "impact": "Possible carcinogen"},
// //     {"name": "Artificial Color", "impact": "May cause hyperactivity"},
// //     {"name": "Palm Oil", "impact": "Increases cholesterol"},
// //     {"name": "Carrageenan ", " impact": "May cause gut inflammation, digestive issues"},
// //     {"name": "Propyl Gallate", "impact": "May cause skin irritation, possible hormone disruption"},
// //     {"name": "Sulphites (E220-E228)", "impact": "Asthma attacks, allergies, breathing problems"},
// //     {"name": "Trans fats","impact": "Heart disease, obesity, diabetes"},
// //     {"name": "Sodium Benzoate", "impact": "Can form benzene (a carcinogen) when mixed with vitamin C; linked to hyperactivity in kids"},
// //     {"name": "High Fructose Corn Syrup", "impact": "Obesity, diabetes, fatty liver disease"},
// //     {"name": "Acesulfame K (Ace-K)", "impact": "May affect thyroid, cancer risk (in animals)"},
// //     {"name": "Polysorbate 80", "impact": "Can damage gut lining, linked to infertility (in studies)"},
// //     {"name": "Sodium Phosphate", "impact": "Kidney damage, weak bones if consumed in excess"},
// //     {"name": "TBHQ (Tertiary Butylhydroquinone)", "impact": "Nausea, hyperactivity, possible cancer risk"},
// //     {"name": "Aluminum Additives (e.g., Sodium Aluminum Sulfate)", "impact": "Linked to Alzheimer's, bone problems"},
// //     {"name": "Aspartame / Sucralose", "impact": "Headaches, gut issues"},
// //     {"name": "Parabens (Methylparaben, Propylparaben)", "impact": "Hormone disruption, possible carcinogen"},
// //     {"name": "Olestra", "impact": "Causes digestive issues, nutrient loss"},
// //     {"name": "EDTA (Ethylenediaminetetraacetic acid)","impact":"Can reduce mineral absorption"},
// //   ];
// //    int redCount = 4; // Harmful
// //   int yellowCount = 2; // Moderate
// //   int greenCount = 1; // Safe

// //   double get redPercent => (redCount / totalCount) * 100;
// //   double get yellowPercent => (yellowCount / totalCount) * 100;
// //   double get greenPercent => (greenCount / totalCount) * 100;
// //   int get totalCount => redCount + yellowCount + greenCount;

// //   Future<void> _pickImage(ImageSource source) async {
// //     final pickedFile = await ImagePicker().pickImage(source: source);

// //     if (pickedFile != null) {
// //       setState(() {
// //         _imageFile = File(pickedFile.path);
// //         _ocrText = "";
// //         _analysis.clear();
// //       });
// //     }
// //   }

// //   Future<void> _runOCR() async {
// //     if (_imageFile == null) {
// //       setState(() => _ocrText = "No image selected!");
// //       return;
// //     }

// //     final inputImage = InputImage.fromFile(_imageFile!);
// //     final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
// //     final RecognizedText recognizedText =
// //         await textRecognizer.processImage(inputImage);

// //     setState(() {
// //       _ocrText = recognizedText.text;
// //       _analysis = _analyzeIngredients(_ocrText);
// //     });

// //     textRecognizer.close();
// //     await _searchOnOpenFoodFacts();
// //   }
// //   Future<void> _searchOnOpenFoodFacts() async {
// //   // Example barcode: Coca-Cola 737628064502
// //   String barcode = "737628064502";

// //   final url = Uri.parse("https://world.openfoodfacts.org/api/v0/product/$barcode.json");
// //   final response = await http.get(url);

// //   if (response.statusCode == 200) {
// //     final data = jsonDecode(response.body);
// //     final product = data["product"];

// //     if (product != null) {
// //       setState(() {
// //         _ocrText += "\n\n🔎 API Result:\n"
// //             "Name: ${product["product_name"] ?? "Unknown"}\n"
// //             "Nutriscore: ${(product["nutriscore_grade"] ?? "N/A").toString().toUpperCase()}\n"
// //             "Nova Group: ${product["nova_group"] ?? "N/A"}\n"
// //             "Additives: ${(product["additives_tags"] as List?)?.join(", ") ?? "None"}\n";
// //       });
// //     } else {
// //       setState(() {
// //         _ocrText += "\n\n(No product found in OpenFoodFacts)";
// //       });
// //     }
// //   } else {
// //     setState(() {
// //       _ocrText += "\n\n(API request failed: ${response.statusCode})";
// //     });
// //   }
// // }
 
// //   List<Map<String, String>> _analyzeIngredients(String text) {
// //     List<Map<String, String>> results = [];
// //     String upperText = text.toUpperCase();

// //     for (var item in harmfulList) {
// //       if (upperText.contains(item["name"]!.toUpperCase())) {
// //         results.add({"name": item["name"]!, "impact": item["impact"]!});
// //       }
// //     }
// //     return results;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     int harmfulCount = _analysis.length;
// //     int safeCount = _ocrText.isEmpty
// //         ? 0
// //         : _ocrText.split(",").length - harmfulCount;

// //     return Scaffold(
// //       appBar: AppBar(title: Text("Food Safety Scanner")),
// //       body: SingleChildScrollView(
// //         padding: EdgeInsets.all(16),
// //         child: Column(
// //           children: [
// //             if (_imageFile != null)
// //               Image.file(_imageFile!, height: 200, fit: BoxFit.contain),
// //             SizedBox(height: 20),

// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.center,
// //               children: [
// //                 ElevatedButton.icon(
// //                   onPressed: () => _pickImage(ImageSource.camera),
// //                   icon: Icon(Icons.camera_alt),
// //                   label: Text("Camera"),
// //                 ),
// //                 SizedBox(width: 20),
// //                 ElevatedButton.icon(
// //                   onPressed: () => _pickImage(ImageSource.gallery),
// //                   icon: Icon(Icons.photo),
// //                   label: Text("Gallery"),
// //                 ),
// //                  SizedBox(width: 20),
// //                 ElevatedButton.icon(
// //                        onPressed: () {
// //                        Navigator.push(
// //                         context,
// //                         MaterialPageRoute(builder: (context) => BarcodeScannerPage()),
// //                       );
// //                     },
// //                  icon: Icon(Icons.qr_code_scanner),
// //                  label: Text("Scan Barcode"),
// //               ),

// //               ],
// //             ),

// //             SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: _runOCR,
// //               child: Text("Run OCR"),
// //             ),

// //             SizedBox(height: 20),
// //             if (_ocrText.isNotEmpty) ...[
// //               Text("Detected Ingredients:",
// //                   style: TextStyle(fontWeight: FontWeight.bold)),
// //               SizedBox(height: 10),
// //               Text(_ocrText),
// //               Divider(),

// //               Text("⚠ Analysis:",
// //                   style: TextStyle(fontWeight: FontWeight.bold)),

// //               ..._analysis.map((item) => ListTile(
// //                     leading: Icon(Icons.warning, color: Colors.red),
// //                     title: Text(item["name"]!),
// //                     subtitle: Text(item["impact"]!),
// //                   )),

// //               SizedBox(height: 20),
// //               if (_ocrText.isNotEmpty)
// //                 SizedBox(
// //                   height: 200,
// //                      child: PieChart(
// //                 PieChartData(
// //                   sections: [
// //                     PieChartSectionData(
// //                       color: Colors.red,
// //                       value: redPercent,
// //                       title: "${redPercent.toStringAsFixed(1)}%",
// //                       radius: 50,
// //                       titleStyle: const TextStyle(
// //                           color: Colors.white,
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 14),
// //                     ),
// //                     PieChartSectionData(
// //                       color: Colors.yellow,
// //                       value: yellowPercent,
// //                       title: "${yellowPercent.toStringAsFixed(1)}%",
// //                       radius: 50,
// //                       titleStyle: const TextStyle(
// //                           color: Colors.black,
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 14),
// //                     ),
// //                     PieChartSectionData(
// //                       color: Colors.green,
// //                       value: greenPercent,
// //                       title: greenPercent > 0
// //                           ? "${greenPercent.toStringAsFixed(1)}%"
// //                           : "",
// //                       radius: 50,
// //                       titleStyle: const TextStyle(
// //                           color: Colors.white,
// //                           fontWeight: FontWeight.bold,
// //                           fontSize: 14),
// //                     ),
// //                   ],
// //                   sectionsSpace: 2,
// //                   centerSpaceRadius: 50,
// //                 ),
// //               ),

// //                 ),
// //             ],
// //           ],
// //         ),
// //      ),
// //    );
// //   }
// // }


// // import 'dart:io';
// // import 'package:chemi_d/ocr_result.dart';
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';

// // class OCRIngredientsPage extends StatefulWidget {
// //   @override
// //   _OCRIngredientsPageState createState() => _OCRIngredientsPageState();
// // }

// // class _OCRIngredientsPageState extends State<OCRIngredientsPage> {
// //   File? _imageFile;

// //   Future<void> _pickImage(ImageSource source) async {
// //     final pickedFile = await ImagePicker().pickImage(source: source);
// //     if (pickedFile != null) {
// //       setState(() {
// //         _imageFile = File(pickedFile.path);
// //       });
// //     }
// //   }

// //   void _runOCR() {
// //     if (_imageFile == null) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("Please select an image first")));
// //       return;
// //     }

// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(
// //         builder: (_) => OCRResultPage(imageFile: _imageFile!),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: Text("Food Safety Scanner")),
// //       body: Padding(
// //         padding: EdgeInsets.all(16),
// //         child: Column(
// //           children: [
// //             if (_imageFile != null)
// //               Container(
// //                 height: 250,
// //                 child: Image.file(_imageFile!, fit: BoxFit.contain),
// //               ),
// //             SizedBox(height: 16),
// //             Row(
// //               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
// //               children: [
// //                 ElevatedButton.icon(
// //                   onPressed: () => _pickImage(ImageSource.camera),
// //                   icon: Icon(Icons.camera_alt),
// //                   label: Text("Camera"),
// //                 ),
// //                 ElevatedButton.icon(
// //                   onPressed: () => _pickImage(ImageSource.gallery),
// //                   icon: Icon(Icons.photo),
// //                   label: Text("Gallery"),
// //                 ),
// //               ],
// //             ),
// //             SizedBox(height: 16),
// //             ElevatedButton.icon(
// //               onPressed: _runOCR,
// //               icon: Icon(Icons.text_snippet),
// //               label: Text("Run OCR"),
// //               style: ElevatedButton.styleFrom(
// //                 minimumSize: Size(double.infinity, 45),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }



// import 'dart:io';
// import 'package:chemi_d/ocr_result.dart';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// //import 'package:chemi_d/barcode_scanner_page.dart';


// class OCRIngredientsPage extends StatefulWidget {
//   @override
//   _OCRIngredientsPageState createState() => _OCRIngredientsPageState();
// }

// class _OCRIngredientsPageState extends State<OCRIngredientsPage>
//     with SingleTickerProviderStateMixin {
//   File? _imageFile;
//   late AnimationController _controller;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _controller =
//         AnimationController(vsync: this, duration: Duration(milliseconds: 800));
//     _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
//         CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
//     _scaleAnimation = Tween<double>(begin: 0.9, end: 1).animate(
//         CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

//     _controller.forward();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _pickImage(ImageSource source) async {
//     final pickedFile = await ImagePicker().pickImage(source: source);
//     if (pickedFile != null) {
//       setState(() {
//         _imageFile = File(pickedFile.path);
//       });
//     }
//   }

//   void _runOCR() {
//     if (_imageFile == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Please select an image first")));
//       return;
//     }

// // Removed misplaced ElevatedButton widgets from the class body.
// // You should add these buttons inside your build method's widget tree if needed,
// // and ensure BarcodeScannerPage and ScanHistoryPage are imported and defined as classes.
// // Navigator.push(context, MaterialPageRoute(builder: (_) => const BarcodeScannerPage()));
// // Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanHistoryPage()));
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => OCRResultPage(imageFile: _imageFile!),
//       ),
//     );
//   }

// // Removed misplaced ElevatedButton widgets from the class body.
// // You should add these buttons inside your build method's widget tree if needed,
// // and ensure BarcodeScannerPage and ScanHistoryPage are imported and defined as classes.


//   @override
//   Widget build(BuildContext context) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: ScaleTransition(
//         scale: _scaleAnimation,
//         child: Scaffold(
//           appBar: AppBar(
//             title: Text("Food Safety Scanner"),
//             backgroundColor: Colors.deepPurple,
//             elevation: 4,
//           ),
//           body: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 // Animated Image Preview
//                 AnimatedContainer(
//                   duration: Duration(milliseconds: 500),
//                   curve: Curves.easeInOut,
//                   height: _imageFile != null ? 250 : 150,
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     color: Colors.deepPurple.shade50,
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(
//                         color: Colors.deepPurple.shade100, width: 2),
//                   ),
//                   child: _imageFile != null
//                       ? ClipRRect(
//                           borderRadius: BorderRadius.circular(20),
//                           child: Image.file(_imageFile!, fit: BoxFit.cover),
//                         )
//                       : Center(
//                           child: Text(
//                             "No Image Selected",
//                             style: TextStyle(
//                                 color: Colors.deepPurple,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                         ),
//                 ),
//                 SizedBox(height: 30),

//                 // Camera & Gallery buttons
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: [
//                     _buildActionButton(
//                         icon: Icons.camera_alt,
//                         label: "Camera",
//                         color: Colors.deepPurple,
//                         onTap: () => _pickImage(ImageSource.camera)),
//                     _buildActionButton(
//                         icon: Icons.photo,
//                         label: "Gallery",
//                         color: Colors.deepPurple,
//                         onTap: () => _pickImage(ImageSource.gallery)),
//                   ],
//                 ),
//                 SizedBox(height: 30),

//                 // Run OCR Button
//                 ElevatedButton.icon(
//                   onPressed: _runOCR,
//                   icon: Icon(Icons.text_snippet, color: const Color.fromARGB(255, 237, 232, 232)),
//                   label: Text(
//                     "Run OCR",
//                     style: TextStyle(fontWeight: FontWeight.bold,color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.deepPurple,
//                     minimumSize: Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(25),
//                     ),
//                     elevation: 5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Reusable Action Button
//   Widget _buildActionButton(
//       {required IconData icon,
//       required String label,
//       required Color color,
//       required VoidCallback onTap}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
//         decoration: BoxDecoration(
//           color: color,
//           borderRadius: BorderRadius.circular(20),
//           boxShadow: [
//             BoxShadow(
//                 color: color.withOpacity(0.5),
//                 blurRadius: 10,
//                 offset: Offset(0, 5)),
//           ],
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: Colors.white),
//             SizedBox(width: 8),
//             Text(
//               label,
//               style:
//                   TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:io';
import 'package:chemi_d/ScanHistoryPage.dart';
import 'package:chemi_d/barcode_scanner_page.dart';
import 'package:chemi_d/ocr_result.dart';
// import 'package:chemi_d/scan_history_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class OCRIngredientsPage extends StatefulWidget {
  const OCRIngredientsPage({super.key});

  @override
  _OCRIngredientsPageState createState() => _OCRIngredientsPageState();
}

class _OCRIngredientsPageState extends State<OCRIngredientsPage>
    with SingleTickerProviderStateMixin {
  File? _imageFile;
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 800)
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut)
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack)
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _runOCR() {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an image first"))
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OCRResultPage(imageFile: _imageFile!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Safety Scanner"),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanHistoryPage()),
              );
            },
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // App Description
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Icon(Icons.health_and_safety, 
                            size: 40, color: Colors.deepPurple),
                        const SizedBox(height: 8),
                        Text(
                          "Scan Food Ingredients",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple[800],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Detect harmful chemicals and get safety analysis",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Quick Actions Row
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickActionButton(
                        icon: Icons.qr_code_scanner,
                        label: "Barcode Scan",
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BarcodeScannerPage(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildQuickActionButton(
                        icon: Icons.history,
                        label: "Scan History",
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ScanHistoryPage(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Image Preview Section
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.deepPurple.shade50,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: _imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(_imageFile!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.photo_library, 
                                  size: 50, color: Colors.deepPurple.shade300),
                              const SizedBox(height: 10),
                              Text(
                                "No Image Selected",
                                style: TextStyle(
                                  color: Colors.deepPurple,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "Capture or select an image to analyze",
                                style: TextStyle(
                                  color: Colors.deepPurple.shade400,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // Capture Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      icon: Icons.camera_alt,
                      label: "Camera",
                      color: Colors.deepPurple,
                      onTap: () => _pickImage(ImageSource.camera),
                    ),
                    _buildActionButton(
                      icon: Icons.photo,
                      label: "Gallery",
                      color: Colors.deepPurple,
                      onTap: () => _pickImage(ImageSource.gallery),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Analyze Button
                ElevatedButton.icon(
                  onPressed: _runOCR,
                  icon: const Icon(Icons.analytics, color: Colors.white),
                  label: const Text(
                    "Analyze Ingredients",
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                    elevation: 5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 30),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white, 
                fontWeight: FontWeight.bold
              ),
            ),
          ],
        ),
      ),
    );
  }
}