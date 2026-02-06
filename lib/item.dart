// scan_item.dart
import 'package:flutter/material.dart';
// ignore: depend_on_referenced_packages
import 'package:intl/intl.dart';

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
  final String? imagePath;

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
    this.imagePath,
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
      'imagePath': imagePath,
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
      imagePath: json['imagePath'],
    );
  }
}