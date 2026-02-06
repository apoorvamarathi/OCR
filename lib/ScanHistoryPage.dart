

// import 'package:chemi_d/ocr_result.dart';
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ScanHistoryPage extends StatelessWidget {
//   const ScanHistoryPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Scan History"),
//         backgroundColor: Colors.blueAccent,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection("scan_history")
//             .orderBy("timestamp", descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.history, size: 80, color: Colors.grey),
//                   SizedBox(height: 16),
//                   Text(
//                     "No Scan History",
//                     style: TextStyle(fontSize: 18, color: Colors.grey),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     "Your scanned products will appear here",
//                     style: TextStyle(color: Colors.grey),
//                   ),
//                 ],
//               ),
//             );
//           }

//           final scans = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: scans.length,
//             itemBuilder: (context, index) {
//               final scan = scans[index];
//               final data = scan.data() as Map<String, dynamic>;
              
//               final productName = data['productName'] ?? 'Unknown Product';
//               final brandName = data['brandName'] ?? '';
//               final score = data['score'] ?? 0.0;
//               final timestamp = data['timestamp'] != null 
//                   ? (data['timestamp'] as Timestamp).toDate() 
//                   : DateTime.now();
//               final harmfulCount = data['harmfulCount'] ?? 0;
//               final safeCount = data['safeCount'] ?? 0;

//               Color scoreColor = score >= 8 ? Colors.green : 
//                                score >= 6 ? Colors.orange : Colors.red;

//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 child: ListTile(
//                   leading: Container(
//                     width: 50,
//                     height: 50,
//                     decoration: BoxDecoration(
//                       color: scoreColor.withOpacity(0.2),
//                       shape: BoxShape.circle,
//                     ),
//                     child: Center(
//                       child: Text(
//                         "${score.toStringAsFixed(1)}",
//                         style: TextStyle(
//                           color: scoreColor,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                   title: Text(
//                     productName,
//                     style: const TextStyle(fontWeight: FontWeight.bold),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   subtitle: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       if (brandName.isNotEmpty) Text("Brand: $brandName"),
//                       Text("Scanned: ${_formatDate(timestamp)}"),
//                       Row(
//                         children: [
//                           _buildStatChip("$safeCount Safe", Colors.green),
//                           const SizedBox(width: 4),
//                           _buildStatChip("$harmfulCount Harmful", Colors.red),
//                         ],
//                       ),
//                     ],
//                   ),
//                   trailing: const Icon(Icons.chevron_right),
//                   onTap: () {
//                     // You can implement viewing past scan details here
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text("Viewing details for $productName")),
//                     );
//                   },
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildStatChip(String text, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withOpacity(0.3)),
//       ),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontSize: 10,
//           color: color,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }

//   String _formatDate(DateTime date) {
//     return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
//   }
// }



// ScanHistoryPage.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ScanItem {
  final String id;
  final String productName;
  final String brandName;
  final double score;
  final int totalIngredients;
  final int harmfulCount;
  final int safeCount;
  final int moderateCount;
  final DateTime scanDate;
  final List<Map<String, dynamic>> analyzedIngredients;
  final String? barcode;

  ScanItem({
    required this.id,
    required this.productName,
    required this.brandName,
    required this.score,
    required this.totalIngredients,
    required this.harmfulCount,
    required this.safeCount,
    required this.moderateCount,
    required this.scanDate,
    required this.analyzedIngredients,
    this.barcode,
  });

  String get formattedDate => DateFormat('MMM dd, yyyy - HH:mm').format(scanDate);
  
  String get scoreGrade {
    if (score >= 8) return 'A';
    if (score >= 6) return 'B';
    if (score >= 4) return 'C';
    if (score >= 2) return 'D';
    return 'F';
  }

  Color get scoreColor {
    if (score >= 7) return Colors.green;
    if (score >= 4) return Colors.orange;
    return Colors.red;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productName': productName,
      'brandName': brandName,
      'score': score,
      'totalIngredients': totalIngredients,
      'harmfulCount': harmfulCount,
      'safeCount': safeCount,
      'moderateCount': moderateCount,
      'scanDate': scanDate.toIso8601String(),
      'analyzedIngredients': analyzedIngredients,
      'barcode': barcode,
    };
  }

  factory ScanItem.fromJson(Map<String, dynamic> json) {
    return ScanItem(
      id: json['id'],
      productName: json['productName'],
      brandName: json['brandName'],
      score: json['score'] is int ? (json['score'] as int).toDouble() : json['score'],
      totalIngredients: json['totalIngredients'],
      harmfulCount: json['harmfulCount'],
      safeCount: json['safeCount'],
      moderateCount: json['moderateCount'],
      scanDate: DateTime.parse(json['scanDate']),
      analyzedIngredients: List<Map<String, dynamic>>.from(json['analyzedIngredients']),
      barcode: json['barcode'],
    );
  }
}

class HistoryManager {
  static const String _scanHistoryKey = 'scanHistory';

  static Future<void> saveScan(ScanItem scanItem) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_scanHistoryKey) ?? [];
    
    // Convert scan item to JSON
    final String scanJson = json.encode(scanItem.toJson());
    history.add(scanJson);
    
    await prefs.setStringList(_scanHistoryKey, history);
  }

  static Future<List<ScanItem>> getScans() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? history = prefs.getStringList(_scanHistoryKey);
    
    if (history == null) {
      return [];
    }
    
    return history.map((jsonString) {
      try {
        final Map<String, dynamic> jsonMap = json.decode(jsonString);
        return ScanItem.fromJson(jsonMap);
      } catch (e) {
        print('Error parsing scan item: $e');
        return null;
      }
    }).where((item) => item != null).cast<ScanItem>().toList();
  }

  static Future<void> clearAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_scanHistoryKey);
  }

  static Future<void> deleteScan(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_scanHistoryKey) ?? [];
    
    history.removeWhere((jsonString) {
      try {
        final Map<String, dynamic> jsonMap = json.decode(jsonString);
        return jsonMap['id'] == id;
      } catch (e) {
        return false;
      }
    });
    
    await prefs.setStringList(_scanHistoryKey, history);
  }
}

class ScanHistoryPage extends StatefulWidget {
  const ScanHistoryPage({super.key});

  @override
  _ScanHistoryPageState createState() => _ScanHistoryPageState();
}

class _ScanHistoryPageState extends State<ScanHistoryPage> {
  List<ScanItem> scanHistory = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadScanHistory();
  }

  void _loadScanHistory() async {
    setState(() {
      _isLoading = true;
    });
    
    final history = await HistoryManager.getScans();
    
    // Sort by date (newest first)
    history.sort((a, b) => b.scanDate.compareTo(a.scanDate));
    
    setState(() {
      scanHistory = history;
      _isLoading = false;
    });
  }

  void _clearAllHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear History"),
        content: const Text("Are you sure you want to clear all scan history? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              await HistoryManager.clearAllHistory();
              Navigator.pop(context);
              _loadScanHistory();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Scan history cleared")),
              );
            },
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteScanItem(String id) async {
    await HistoryManager.deleteScan(id);
    _loadScanHistory();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Scan removed from history")),
    );
  }

  void _showScanDetails(ScanItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _buildScanDetailsSheet(item),
    );
  }

  Widget _buildScanDetailsSheet(ScanItem item) {
    return Container(
      padding: const EdgeInsets.all(20),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: item.scoreColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    item.scoreGrade,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.brandName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        item.brandName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Scan Details",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailRow("Scan Date", item.formattedDate),
          _buildDetailRow("Safety Score", "${item.score.toStringAsFixed(1)}/10"),
          _buildDetailRow("Grade", item.scoreGrade),
          _buildDetailRow("Total Ingredients", item.totalIngredients.toString()),
          if (item.barcode != null && item.barcode!.isNotEmpty) 
            _buildDetailRow("Barcode", item.barcode!),
          const SizedBox(height: 16),
          Text(
            "Safety Breakdown",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildSafetyIndicator("Safe", item.safeCount, Colors.green),
              _buildSafetyIndicator("Moderate", item.moderateCount, Colors.orange),
              _buildSafetyIndicator("Harmful", item.harmfulCount, Colors.red),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Ingredients Analysis",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: item.analyzedIngredients.length,
              itemBuilder: (context, index) {
                final ingredient = item.analyzedIngredients[index];
                return _buildIngredientItem(ingredient);
              },
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Close"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientItem(Map<String, dynamic> ingredient) {
    Color categoryColor = _getCategoryColor(ingredient["category"]);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(
              color: categoryColor,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ingredient["name"],
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: categoryColor),
                      ),
                      child: Text(
                        ingredient["category"].toString().toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ingredient["description"],
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case "harmful":
        return Colors.red;
      case "moderate":
        return Colors.orange;
      case "safe":
      default:
        return Colors.green;
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyIndicator(String label, int count, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanItem(ScanItem item) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListTile(
        leading: Container(
          width: 45,
          height: 45,
          decoration: BoxDecoration(
            color: item.scoreColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              item.scoreGrade,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        title: Text(
          item.productName,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.brandName.isNotEmpty) 
              Text(
                item.brandName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            Text(
              item.formattedDate,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: item.scoreColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "Score: ${item.score.toStringAsFixed(1)}",
                    style: TextStyle(
                      fontSize: 12,
                      color: item.scoreColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  "${item.totalIngredients} ingredients",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              _deleteScanItem(item.id);
            } else if (value == 'details') {
              _showScanDetails(item);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'details',
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 20),
                  SizedBox(width: 8),
                  Text('View Details'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _showScanDetails(item),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "No Scan History",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Your scanned products will appear here",
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt),
            label: const Text("Start Scanning"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Scan History"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          if (scanHistory.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _clearAllHistory,
              tooltip: "Clear All History",
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.deepPurple),
                  SizedBox(height: 16),
                  Text("Loading scan history..."),
                ],
              ),
            )
          : scanHistory.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.history, color: Colors.deepPurple),
                          const SizedBox(width: 8),
                          Text(
                            "Recent Scans (${scanHistory.length})",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async {
                          _loadScanHistory();
                        },
                        child: ListView.builder(
                          itemCount: scanHistory.length,
                          itemBuilder: (context, index) {
                            return _buildScanItem(scanHistory[index]);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}

// Add this function to your OCRResultPage to save scans
Future<void> saveScanToHistory({
  required String productName,
  required String brandName,
  required double score,
  required int totalIngredients,
  required int harmfulCount,
  required int safeCount,
  required int moderateCount,
  required List<Map<String, dynamic>> analyzedIngredients,
  String? barcode,
}) async {
  final scanItem = ScanItem(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    productName: productName,
    brandName: brandName,
    score: score,
    totalIngredients: totalIngredients,
    harmfulCount: harmfulCount,
    safeCount: safeCount,
    moderateCount: moderateCount,
    scanDate: DateTime.now(),
    analyzedIngredients: analyzedIngredients,
    barcode: barcode,
  );
  
  await HistoryManager.saveScan(scanItem);
}