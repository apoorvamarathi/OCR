
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:pie_chart/pie_chart.dart' as pie_chart;

// class OCRResultPage extends StatefulWidget {
//   final File imageFile;
//   final String? barcode;
//   const OCRResultPage({super.key, required this.imageFile, this.barcode});

//   @override
//   _OCRResultPageState createState() => _OCRResultPageState();
// }

// class _OCRResultPageState extends State<OCRResultPage> {
//   String _ocrText = "Extracting and analyzing ingredients...";
//   String _rawOcrText = "";
//   bool _isLoading = true;

//   // Product information
//   String productName = "";
//   String brandName = "";
  
//   int totalIngredients = 0;
//   int harmfulCount = 0;
//   int safeCount = 0;
//   int moderateCount = 0;
//   double score = 0.0;

//   List<Map<String, dynamic>> analyzedIngredients = [];
//   List<String> extractedIngredients = [];
//   List<String> filteredIngredients = [];
  
//   Map<String, double> dataMap = {
//     "Safe": 0,
//     "Moderate": 0,
//     "Harmful": 0,
//   };

//   final List<Color> colorList = [
//     Colors.green,
//     Colors.orange,
//     Colors.red,
//   ];

//   // Enhanced unnecessary ingredients filter
//   final Set<String> unnecessaryIngredients = {
//     'water', 'carbonated water', 'purified water', 'filtered water',
//     'natural flavor', 'natural flavors', 'natural flavoring',
//     'artificial flavor', 'artificial flavors', 'artificial flavoring',
//     'natural and artificial flavors', 'flavor', 'flavoring',
//     'spices', 'spice', 'herbs', 'natural spices',
//     'color', 'colors', 'colour', 'colours', 'coloring', 'colouring',
//     'natural color', 'natural colors', 'artificial colors',
//     'caramel color', 'caramel coloring',
//     'vitamins and minerals', 'vitamins', 'minerals',
//     'added vitamins', 'fortified with vitamins',
//     'less than 2%', 'contains 2% or less',
//     'and other natural flavors', 'natural and artificial',
//   };

//   @override
//   void initState() {
//     super.initState();
//     _runOCR();
//   }

//   Future<void> _runOCR() async {
//     setState(() => _isLoading = true);

//     try {
//       final inputImage = InputImage.fromFile(widget.imageFile);
//       final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
//       final recognizedText = await textRecognizer.processImage(inputImage);
//       textRecognizer.close();

//       String rawText = recognizedText.text;
//       _rawOcrText = rawText;
      
//       print("=== RAW OCR TEXT ===");
//       print(rawText);
//       print("==================");

//       // Extract product name first
//       String detectedProductName = _extractProductName(rawText);
//       String detectedBrandName = _extractBrandName(rawText);
      
//       // Enhanced ingredient extraction
//       List<String> ingredients = _extractIngredientsEnhanced(rawText);
      
//       // Filter unnecessary ingredients
//       List<String> filtered = _filterUnnecessaryIngredients(ingredients);
      
//       print("=== PRODUCT INFO ===");
//       print("Product: $detectedProductName");
//       print("Brand: $detectedBrandName");
//       print("===================");
      
//       print("=== EXTRACTED INGREDIENTS ===");
//       print("Raw ingredients (${ingredients.length}): $ingredients");
//       print("Filtered ingredients (${filtered.length}): $filtered");
//       print("=============================");

//       if (filtered.isEmpty) {
//         setState(() {
//           _ocrText = "No relevant ingredients found. The image may be unclear or not contain an ingredients list.";
//           _isLoading = false;
//         });
//         return;
//       }

//       setState(() {
//         productName = detectedProductName;
//         brandName = detectedBrandName;
//         extractedIngredients = ingredients;
//         filteredIngredients = filtered;
//         totalIngredients = filtered.length;
//       });

//       await _analyzeIngredients(filtered);

//     } catch (e) {
//       print("OCR Error: $e");
//       setState(() {
//         _ocrText = "Error extracting text: $e";
//         _isLoading = false;
//       });
//     }
//   }

//   String _extractProductName(String rawText) {
//     List<String> lines = rawText.split('\n');
    
//     // Strategy 1: Look for largest text (usually product name)
//     String largestText = "";
//     for (String line in lines.take(5)) { // Check first 5 lines
//       String cleanLine = line.trim();
//       if (cleanLine.length > largestText.length && 
//           cleanLine.length > 3 && 
//           cleanLine.length < 50 &&
//           !_isIngredientKeyword(cleanLine) &&
//           !_isNutritionalInfo(cleanLine) &&
//           !_isManufacturerInfo(cleanLine)) {
//         largestText = cleanLine;
//       }
//     }
    
//     // Strategy 2: Look for common product name patterns
//     for (String line in lines.take(8)) {
//       String lowerLine = line.toLowerCase().trim();
      
//       // Skip obvious non-product names
//       if (_isIngredientKeyword(lowerLine) || 
//           _isNutritionalInfo(lowerLine) ||
//           _isManufacturerInfo(lowerLine) ||
//           lowerLine.length < 3) continue;
      
//       // Look for product patterns
//       if (_isLikelyProductName(line.trim())) {
//         return _cleanProductName(line.trim());
//       }
//     }
    
//     return largestText.isNotEmpty ? _cleanProductName(largestText) : "Unknown Product";
//   }

//   String _extractBrandName(String rawText) {
//     List<String> lines = rawText.split('\n');
    
//     // Look for brand patterns in first few lines
//     for (String line in lines.take(6)) {
//       String cleanLine = line.trim();
//       if (cleanLine.length > 2 && 
//           cleanLine.length < 25 &&
//           _isLikelyBrandName(cleanLine)) {
//         return _cleanProductName(cleanLine);
//       }
//     }
    
//     return "";
//   }

//   bool _isLikelyProductName(String text) {
//     String lower = text.toLowerCase();
    
//     // Contains product keywords
//     List<String> productKeywords = [
//       'drink', 'juice', 'soda', 'cola', 'water', 'tea', 'coffee',
//       'chips', 'crackers', 'cookies', 'biscuits', 'candy', 'chocolate',
//       'cereal', 'bar', 'snack', 'mix', 'sauce', 'dressing',
//       'energy', 'protein', 'vitamin', 'original', 'classic', 'premium'
//     ];
    
//     return productKeywords.any((keyword) => lower.contains(keyword)) ||
//            (text.length >= 4 && text.length <= 35 && 
//             RegExp(r'^[A-Za-z0-9\s\-&\.]+$').hasMatch(text));
//   }

//   bool _isLikelyBrandName(String text) {
//     String upper = text.toUpperCase();
//     // All caps text in first lines is often brand name
//     return text == upper && text.length >= 3 && text.length <= 20;
//   }

//   bool _isIngredientKeyword(String text) {
//     String lower = text.toLowerCase();
//     return lower.contains('ingredient') || 
//            lower.contains('contains') ||
//            lower.contains('may contain') ||
//            lower.contains('allergen');
//   }

//   bool _isNutritionalInfo(String text) {
//     String lower = text.toLowerCase();
//     return lower.contains('nutrition') ||
//            lower.contains('calories') ||
//            lower.contains('serving') ||
//            lower.contains('per 100g') ||
//            lower.contains('energy') && lower.contains('kj');
//   }

//   bool _isManufacturerInfo(String text) {
//     String lower = text.toLowerCase();
//     return lower.contains('manufactured') ||
//            lower.contains('distributed') ||
//            lower.contains('made by') ||
//            lower.contains('address') ||
//            lower.contains('tel:') ||
//            lower.contains('best before');
//   }

//   String _cleanProductName(String name) {
//     return name
//         .replaceAll(RegExp(r'[^\w\s\-&\.]'), '')
//         .replaceAll(RegExp(r'\s+'), ' ')
//         .trim();
//   }

//   List<String> _filterUnnecessaryIngredients(List<String> ingredients) {
//     List<String> filtered = [];
    
//     for (String ingredient in ingredients) {
//       String lowerIngredient = ingredient.toLowerCase().trim();
      
//       // Skip if it's in unnecessary list
//       bool isUnnecessary = false;
//       for (String unnecessary in unnecessaryIngredients) {
//         if (lowerIngredient == unnecessary || 
//             lowerIngredient.contains(unnecessary) ||
//             unnecessary.contains(lowerIngredient)) {
//           isUnnecessary = true;
//           break;
//         }
//       }
      
//       // Skip very short ingredients or obvious non-ingredients
//       if (isUnnecessary || 
//           ingredient.length < 3 ||
//           _isQuantityOnly(ingredient) ||
//           _isENumber(ingredient) && ingredient.length < 6) {
//         print("Filtered out: $ingredient");
//         continue;
//       }
      
//       filtered.add(ingredient);
//     }
    
//     return filtered;
//   }

//   bool _isQuantityOnly(String text) {
//     // Check if it's just numbers, percentages, or measurements
//     return RegExp(r'^\d+\.?\d*\s*(mg|g|ml|l|%|oz|lb)?\s*$', caseSensitive: false)
//         .hasMatch(text.trim());
//   }

//   bool _isENumber(String text) {
//     return RegExp(r'^E\d+$', caseSensitive: false).hasMatch(text.trim());
//   }

//   List<String> _extractIngredientsEnhanced(String rawText) {
//     String text = rawText.toLowerCase();
//     Set<String> allIngredients = {};

//     // Method 1: Standard ingredient patterns
//     List<RegExp> patterns = [
//       RegExp(r'ingredients?\s*:?\s*([^.]*?)(?=contains|allergen|manufactured|distributed|nutrition|net\s*wt|best|exp|storage|$)', multiLine: true),
//       RegExp(r'contains?\s*:?\s*([^.]*?)(?=allergen|manufactured|distributed|nutrition|net\s*wt|best|exp|$)', multiLine: true),
//     ];

//     for (RegExp pattern in patterns) {
//       Iterable<RegExpMatch> matches = pattern.allMatches(text);
//       for (RegExpMatch match in matches) {
//         String ingredientText = match.group(1) ?? "";
//         if (ingredientText.trim().isNotEmpty) {
//           List<String> parsed = _parseIngredientText(ingredientText);
//           allIngredients.addAll(parsed);
//         }
//       }
//     }

//     // Method 2: Line-by-line analysis with better context detection
//     List<String> lines = rawText.split('\n');
//     bool inIngredientSection = false;
//     String currentSection = "";
    
//     for (int i = 0; i < lines.length; i++) {
//       String line = lines[i];
//       String lowerLine = line.toLowerCase().trim();
      
//       // Detect start of ingredients section
//       if (lowerLine.contains('ingredient') || 
//           (lowerLine.contains('contains:') && !lowerLine.contains('may contain'))) {
//         inIngredientSection = true;
//         String afterKeyword = "";
//         if (lowerLine.contains(':')) {
//           afterKeyword = line.substring(line.indexOf(':') + 1).trim();
//         }
//         if (afterKeyword.isNotEmpty) {
//           currentSection += " " + afterKeyword;
//         }
//         continue;
//       }
      
//       // Detect end of ingredients section
//       if (inIngredientSection && (
//         lowerLine.contains('allergen') || 
//         lowerLine.contains('may contain') ||
//         lowerLine.contains('manufactured') ||
//         lowerLine.contains('nutrition') ||
//         lowerLine.contains('net wt') ||
//         lowerLine.contains('storage') ||
//         lowerLine.contains('best before') ||
//         (lowerLine.isEmpty && i < lines.length - 1 && 
//          lines[i + 1].toLowerCase().contains('nutrition'))
//       )) {
//         break;
//       }
      
//       if (inIngredientSection) {
//         currentSection += " " + line.trim();
//       }
//     }
    
//     if (currentSection.isNotEmpty) {
//       allIngredients.addAll(_parseIngredientText(currentSection));
//     }

//     // Clean and return results
//     return allIngredients
//         .map((ing) => _cleanIngredientName(ing))
//         .where((ing) => ing.isNotEmpty && ing.length > 2)
//         .toList();
//   }

//   List<String> _parseIngredientText(String text) {
//     // Enhanced parsing with better separator detection
//     text = text
//         .replaceAll(RegExp(r'[(){}[\]]'), ' ')
//         .replaceAll(RegExp(r'\b(?:and|or)\b', caseSensitive: false), ',')
//         .replaceAll(RegExp(r'[;:]'), ',')
//         .replaceAll('.', ',')
//         .replaceAll(RegExp(r'\s+'), ' ')
//         .trim();

//     List<String> ingredients = [];
    
//     // Split by commas and process each part
//     for (String part in text.split(',')) {
//       String cleaned = part.trim();
//       if (cleaned.isEmpty || cleaned.length < 3) continue;
      
//       // Handle "ingredient (details)" format
//       if (cleaned.contains('(') && cleaned.contains(')')) {
//         String mainIngredient = cleaned.substring(0, cleaned.indexOf('(')).trim();
//         if (mainIngredient.isNotEmpty && mainIngredient.length > 2) {
//           ingredients.add(mainIngredient);
//         }
//       } else {
//         ingredients.add(cleaned);
//       }
//     }

//     return ingredients
//         .map((e) => _cleanIngredientName(e))
//         .where((e) => e.isNotEmpty)
//         .toList();
//   }

//   String _cleanIngredientName(String ingredient) {
//     ingredient = ingredient
//         .replaceAll(RegExp(r'^\d+\.?\s*'), '') // Remove leading numbers
//         .replaceAll(RegExp(r'^[-•*]\s*'), '') // Remove bullet points
//         .replaceAll(RegExp(r'\s*\([^)]*\)\s*'), ' ') // Remove parentheses content
//         .replaceAll(RegExp(r'[<>""''`]'), '') // Remove quotes
//         .replaceAll(RegExp(r'\d+\s*(mg|g|ml|%|oz)\b', caseSensitive: false), '') // Remove quantities
//         .replaceAll(RegExp(r'\s+'), ' ') // Normalize spaces
//         .replaceAll(RegExp(r',$'), '') // Remove trailing comma
//         .trim();

//     return _capitalizeWords(ingredient);
//   }

//   String _capitalizeWords(String text) {
//     if (text.isEmpty) return text;
//     return text.split(' ')
//         .map((word) => word.isNotEmpty 
//             ? word[0].toUpperCase() + word.substring(1).toLowerCase()
//             : word)
//         .join(' ');
//   }

//   Future<void> _analyzeIngredients(List<String> ingredients) async {
//     int safe = 0, moderate = 0, harmful = 0;
//     List<Map<String, dynamic>> results = [];

//     for (String ingredient in ingredients) {
//       try {
//         Map<String, dynamic> analysis = await _analyzeIngredient(ingredient);
//         results.add(analysis);
        
//         String category = analysis['category'];
//         switch (category.toLowerCase()) {
//           case 'harmful':
//             harmful++;
//             break;
//           case 'moderate':
//             moderate++;
//             break;
//           case 'safe':
//           default:
//             safe++;
//             break;
//         }
//       } catch (e) {
//         print("Error analyzing ingredient '$ingredient': $e");
//         // Default to moderate instead of safe for unknown ingredients
//         moderate++;
//         results.add({
//           "name": ingredient,
//           "category": "Moderate",
//           "description": "Analysis error - treated with caution",
//         });
//       }
//     }

//     // STRICTER SCORING SYSTEM
//     double totalWeight = totalIngredients.toDouble();
    
//     if (totalWeight > 0) {
//       // Base score calculation with heavy penalties for harmful ingredients
//       double baseScore = ((safe * 8 + moderate * 5 + harmful * 1) / totalWeight);
      
//       // Additional penalty if harmful ingredients exceed safe ones
//       if (harmful > safe) {
//         baseScore = baseScore * 0.5; // Cut score in half
//       }
      
//       // Penalty for high sugar content
//       bool hasHighSugar = ingredients.any((ing) => _containsSugarKeyword(ing.toLowerCase()));
//       if (hasHighSugar) {
//         baseScore = baseScore * 0.7; // 30% penalty for high sugar
//       }

//       // Penalty for processed foods
//       bool hasProcessedIngredients = ingredients.any((ing) => _containsProcessedKeyword(ing.toLowerCase()));
//       if (hasProcessedIngredients) {
//         baseScore = baseScore * 0.8; // 20% penalty for processed ingredients
//       }
      
//       score = baseScore.clamp(0.0, 10.0);
//     } else {
//       score = 0.0;
//     }

//     setState(() {
//       analyzedIngredients = results;
//       dataMap = {
//         "Safe": safe.toDouble(),
//         "Moderate": moderate.toDouble(),
//         "Harmful": harmful.toDouble(),
//       };
//       harmfulCount = harmful;
//       safeCount = safe;
//       moderateCount = moderate;
//       _isLoading = false;
//       _ocrText = "Analysis complete! Found $totalIngredients relevant ingredients. "
//                 "${harmful > 0 ? '⚠️ Contains $harmful harmful ingredients!' : ''}";
//     });
//   }

//   Future<Map<String, dynamic>> _analyzeIngredient(String ingredient) async {
//     String lowerIngredient = ingredient.toLowerCase().trim();
    
//     try {
//       print("Analyzing ingredient: $ingredient");
      
//       // Enhanced Firebase querying with better matching strategies
//       QuerySnapshot snapshot = await _performFirebaseQuery(lowerIngredient);
      
//       if (snapshot.docs.isNotEmpty) {
//         final doc = snapshot.docs.first.data() as Map<String, dynamic>;
//         String category = (doc['category'] as String? ?? 'Unknown').trim();
//         String description = (doc['description'] as String? ?? 'No description available').trim();
//         String riskLevel = (doc['risk_level'] as String? ?? category).trim();
//         List<dynamic> healthEffects = doc['health_effects'] as List<dynamic>? ?? [];
        
//         print("Found in Firebase: $ingredient -> $category");
        
//         return {
//           "name": ingredient,
//           "category": _normalizeCategory(category),
//           "description": description.isNotEmpty ? description : _buildDescriptionFromHealthEffects(healthEffects),
//           "risk_level": riskLevel,
//           "health_effects": healthEffects,
//           "source": "Firebase Database"
//         };
//       }
      
//     } catch (e) {
//       print("Firebase error for ingredient '$ingredient': $e");
//     }
    
//     // Enhanced local analysis with comprehensive chemical database
//     return _getEnhancedLocalAnalysis(lowerIngredient, ingredient);
//   }

//   Future<QuerySnapshot> _performFirebaseQuery(String ingredient) async {
//     // Strategy 1: Exact match
//     QuerySnapshot snapshot = await FirebaseFirestore.instance
//         .collection('chemicals')
//         .where('name', isEqualTo: ingredient)
//         .limit(1)
//         .get();
    
//     if (snapshot.docs.isNotEmpty) return snapshot;
    
//     // Strategy 2: Aliases array contains
//     snapshot = await FirebaseFirestore.instance
//         .collection('chemicals')
//         .where('aliases', arrayContains: ingredient)
//         .limit(1)
//         .get();
    
//     if (snapshot.docs.isNotEmpty) return snapshot;
    
//     // Strategy 3: Clean ingredient name variations
//     String cleanIngredient = ingredient
//         .replaceAll(RegExp(r'\s+(powder|extract|oil|acid|salt)$'), '')
//         .trim();
    
//     if (cleanIngredient != ingredient) {
//       snapshot = await FirebaseFirestore.instance
//           .collection('chemicals')
//           .where('aliases', arrayContains: cleanIngredient)
//           .limit(1)
//           .get();
      
//       if (snapshot.docs.isNotEmpty) return snapshot;
//     }
    
//     // Strategy 4: Word-by-word search for compound ingredients
//     if (ingredient.contains(' ')) {
//       List<String> words = ingredient.split(' ');
//       for (String word in words.where((w) => w.length > 3)) {
//         snapshot = await FirebaseFirestore.instance
//             .collection('chemicals')
//             .where('aliases', arrayContains: word)
//             .limit(1)
//             .get();
        
//         if (snapshot.docs.isNotEmpty) {
//           print("Found match for word: $word in compound: $ingredient");
//           return snapshot;
//         }
//       }
//     }
    
//     return snapshot; // Empty snapshot
//   }

//   String _normalizeCategory(String category) {
//     String lower = category.toLowerCase();
//     if (lower.contains('safe') || lower.contains('good') || lower.contains('beneficial')) return 'Safe';
//     if (lower.contains('moderate') || lower.contains('caution') || lower.contains('medium')) return 'Moderate';
//     if (lower.contains('harmful') || lower.contains('dangerous') || lower.contains('bad') || lower.contains('toxic')) return 'Harmful';
//     return 'Safe'; // Default to safe for unknown categories
//   }

//   String _buildDescriptionFromHealthEffects(List<dynamic> healthEffects) {
//     if (healthEffects.isEmpty) return 'No specific health effects documented';
//     return healthEffects.take(2).join(', ');
//   }

//   Map<String, dynamic> _getEnhancedLocalAnalysis(String lowerIngredient, String originalName) {
//     // COMPREHENSIVE DATABASE FOR ALL FOOD TYPES
//     Map<String, Map<String, String>> knownIngredients = {
//       // HARMFUL CHEMICALS - RED
//       // Sugars and Sweeteners
//       'high fructose corn syrup': {'category': 'Harmful', 'description': 'Linked to obesity, diabetes, fatty liver disease'},
//       'hfcs': {'category': 'Harmful', 'description': 'Linked to obesity, diabetes, fatty liver disease'},
//       'corn syrup': {'category': 'Harmful', 'description': 'High in empty calories, promotes weight gain'},
//       'fructose': {'category': 'Harmful', 'description': 'Excess consumption linked to liver damage'},
//       'sucrose': {'category': 'Harmful', 'description': 'Added sugar contributes to obesity and diabetes'},
//       'glucose': {'category': 'Harmful', 'description': 'Added sugar spikes blood sugar'},
//       'dextrose': {'category': 'Harmful', 'description': 'Rapidly absorbed sugar'},
//       'maltodextrin': {'category': 'Harmful', 'description': 'High glycemic index, spikes blood sugar'},
//       'sugar': {'category': 'Harmful', 'description': 'Added sugar contributes to inflammation'},
//       'cane sugar': {'category': 'Harmful', 'description': 'Added sugar linked to metabolic diseases'},
//       'brown sugar': {'category': 'Harmful', 'description': 'Added sugar with minimal nutritional benefit'},
//       'fruit juice concentrate': {'category': 'Harmful', 'description': 'Concentrated sugar without fiber'},

//       // Artificial Sweeteners
//       'aspartame': {'category': 'Harmful', 'description': 'Neurotoxin linked to headaches and neurological damage'},
//       'acesulfame potassium': {'category': 'Harmful', 'description': 'Potential carcinogen'},
//       'sucralose': {'category': 'Harmful', 'description': 'Damages gut microbiome'},
//       'saccharin': {'category': 'Harmful', 'description': 'Known carcinogen in animal studies'},

//       // Preservatives
//       'sodium benzoate': {'category': 'Harmful', 'description': 'Forms benzene (carcinogen)'},
//       'potassium benzoate': {'category': 'Harmful', 'description': 'Can form carcinogenic benzene'},
//       'potassium sorbate': {'category': 'Harmful', 'description': 'DNA damage potential'},
//       'sodium nitrate': {'category': 'Harmful', 'description': 'Linked to cancer risk'},
//       'sodium nitrite': {'category': 'Harmful', 'description': 'Carcinogenic, associated with cancer'},

//       // Artificial Colors
//       'red 40': {'category': 'Harmful', 'description': 'Carcinogenic, linked to ADHD'},
//       'yellow 5': {'category': 'Harmful', 'description': 'Allergic reactions, potential carcinogen'},
//       'yellow 6': {'category': 'Harmful', 'description': 'Adrenal and kidney tumors'},
//       'blue 1': {'category': 'Harmful', 'description': 'Chromosome damage risk'},
//       'blue 2': {'category': 'Harmful', 'description': 'Brain tumors in studies'},
//       'caramel color': {'category': 'Harmful', 'description': 'May contain carcinogenic contaminant'},

//       // Flavor Enhancers
//       'monosodium glutamate': {'category': 'Harmful', 'description': 'Neurotoxin, can cause headaches'},
//       'msg': {'category': 'Harmful', 'description': 'Neurotoxin, can cause headaches'},
//       'disodium guanylate': {'category': 'Harmful', 'description': 'Flavor enhancer with health concerns'},

//       // Stabilizers and Thickeners
//       'carrageenan': {'category': 'Harmful', 'description': 'Inflammatory, digestive issues'},
//       'polysorbate 80': {'category': 'Harmful', 'description': 'Causes intestinal inflammation'},
      
//       // Antioxidants
//       'bht': {'category': 'Harmful', 'description': 'Butylated hydroxytoluene, potential carcinogen'},
//       'bha': {'category': 'Harmful', 'description': 'Butylated hydroxyanisole, possible carcinogen'},
//       'tbhq': {'category': 'Harmful', 'description': 'Tertiary butylhydroquinone, toxic'},

//       // Emulsifiers
//       'propylene glycol': {'category': 'Harmful', 'description': 'Industrial chemical, organ toxicity'},
//       'sodium stearoyl lactylate': {'category': 'Harmful', 'description': 'Allergic reactions, toxic'},

//       // MODERATE CHEMICALS - ORANGE
//       'xanthan gum': {'category': 'Moderate', 'description': 'Generally safe but digestive issues possible'},
//       'gellan gum': {'category': 'Moderate', 'description': 'Generally safe but limited studies'},
//       'cellulose gum': {'category': 'Moderate', 'description': 'Generally safe but can cause bloating'},
//       'citric acid': {'category': 'Moderate', 'description': 'Can erode tooth enamel'},
//       'malic acid': {'category': 'Moderate', 'description': 'Can contribute to tooth erosion'},
//       'fumaric acid': {'category': 'Moderate', 'description': 'Generally safe in small amounts'},
//       'lecithin': {'category': 'Moderate', 'description': 'Generally safe, often from GMO sources'},

//       // SAFE CHEMICALS - GREEN
//       'fruit juice': {'category': 'Safe', 'description': 'Natural fruit content with vitamins'},
//       'vegetable juice': {'category': 'Safe', 'description': 'Natural vegetable content'},
//       'pure juice': {'category': 'Safe', 'description': '100% juice without additives'},
//       'water': {'category': 'Safe', 'description': 'Essential hydration'},
//       'stevia': {'category': 'Safe', 'description': 'Natural zero-calorie sweetener'},
//       'monk fruit': {'category': 'Safe', 'description': 'Natural zero-calorie sweetener'},
//       'ascorbic acid': {'category': 'Safe', 'description': 'Vitamin C, generally beneficial'},
//       'vitamin c': {'category': 'Safe', 'description': 'Essential antioxidant vitamin'},
//       'vitamin a': {'category': 'Safe', 'description': 'Essential for vision and immune function'},
//       'vitamin d': {'category': 'Safe', 'description': 'Essential for bone health'},
//       'calcium': {'category': 'Safe', 'description': 'Essential for bone health'},
//       'potassium': {'category': 'Safe', 'description': 'Essential mineral for heart function'},
//     };

//     // ENHANCED MATCHING LOGIC
//     for (String key in knownIngredients.keys) {
//       // Exact match
//       if (lowerIngredient == key) {
//         return {
//           "name": originalName,
//           "category": knownIngredients[key]!['category']!,
//           "description": knownIngredients[key]!['description']!,
//           "source": "Local Database"
//         };
//       }
      
//       // Partial match (ingredient contains keyword)
//       if (lowerIngredient.contains(key) && key.length > 3) {
//         return {
//           "name": originalName,
//           "category": knownIngredients[key]!['category']!,
//           "description": knownIngredients[key]!['description']!,
//           "source": "Local Database (Partial Match)"
//         };
//       }
      
//       // Keyword match (keyword contains ingredient)
//       if (key.contains(lowerIngredient) && lowerIngredient.length > 3) {
//         return {
//           "name": originalName,
//           "category": knownIngredients[key]!['category']!,
//           "description": knownIngredients[key]!['description']!,
//           "source": "Local Database (Keyword Match)"
//         };
//       }
//     }
    
//     // Enhanced pattern matching for all food types
//     if (_containsSugarKeyword(lowerIngredient)) {
//       return {
//         "name": originalName,
//         "category": "Harmful",
//         "description": "Added sugar contributes to obesity, diabetes, heart disease",
//         "source": "Sugar Detection Algorithm"
//       };
//     }
    
//     if (_containsArtificialSweetenerKeyword(lowerIngredient)) {
//       return {
//         "name": originalName,
//         "category": "Harmful",
//         "description": "Artificial sweetener with potential health risks",
//         "source": "Sweetener Detection Algorithm"
//       };
//     }
    
//     if (_containsPreservativeKeyword(lowerIngredient)) {
//       return {
//         "name": originalName,
//         "category": "Harmful",
//         "description": "Chemical preservative with health concerns",
//         "source": "Preservative Detection Algorithm"
//       };
//     }
    
//     if (_containsArtificialColorKeyword(lowerIngredient)) {
//       return {
//         "name": originalName,
//         "category": "Harmful",
//         "description": "Artificial color linked to health issues",
//         "source": "Color Detection Algorithm"
//       };
//     }

//     if (_containsProcessedKeyword(lowerIngredient)) {
//       return {
//         "name": originalName,
//         "category": "Moderate",
//         "description": "Processed ingredient commonly found in packaged foods",
//         "source": "Processed Food Detection"
//       };
//     }

//     // Default classification
//     return _classifyByDefaultFoodRules(lowerIngredient, originalName);
//   }

//   bool _containsSugarKeyword(String ingredient) {
//     List<String> sugarKeywords = [
//       'sugar', 'syrup', 'sweetener', 'sweetened', 'nectar',
//       'concentrate', 'fructose', 'glucose', 'sucrose', 'dextrose',
//       'maltose', 'lactose', 'maltodextrin', 'corn sweetener', 'honey'
//     ];
    
//     return sugarKeywords.any((keyword) => ingredient.contains(keyword));
//   }

//   bool _containsArtificialSweetenerKeyword(String ingredient) {
//     List<String> sweetenerKeywords = [
//       'aspartame', 'acesulfame', 'sucralose', 'saccharin', 'neotame',
//       'advantame', 'sweetener', 'sugar-free', 'diet'
//     ];
    
//     return sweetenerKeywords.any((keyword) => ingredient.contains(keyword));
//   }

//   bool _containsPreservativeKeyword(String ingredient) {
//     List<String> preservativeKeywords = [
//       'benzoate', 'sorbate', 'sulfite', 'nitrate', 'nitrite',
//       'preservative', 'preserved', 'bht', 'bha', 'tbhq'
//     ];
    
//     return preservativeKeywords.any((keyword) => ingredient.contains(keyword));
//   }

//   bool _containsArtificialColorKeyword(String ingredient) {
//     List<String> colorKeywords = [
//       'red', 'yellow', 'blue', 'green', 'color', 'colour',
//       'dye', 'caramel', 'fd&c', 'e-number'
//     ];
    
//     return colorKeywords.any((keyword) => ingredient.contains(keyword));
//   }

//   bool _containsProcessedKeyword(String ingredient) {
//     List<String> processedKeywords = [
//       'modified', 'hydrogenated', 'processed', 'enriched', 'fortified',
//       'artificial', 'natural flavor', 'flavoring', 'emulsifier', 'stabilizer'
//     ];
    
//     return processedKeywords.any((keyword) => ingredient.contains(keyword));
//   }

//   Map<String, dynamic> _classifyByDefaultFoodRules(String lowerIngredient, String originalName) {
//     // Common harmful food ingredients
//     List<String> typicalHarmfulIngredients = [
//       'concentrate', 'syrup', 'added', 'artificial', 'modified',
//       'hydrogenated', 'processed', 'enriched', 'fortified'
//     ];
    
//     // Common safe food ingredients
//     List<String> typicalSafeIngredients = [
//       'juice', 'puree', 'pulp', 'fruit', 'vegetable', 'grain',
//       'water', 'stevia', 'monk fruit', 'vitamin', 'mineral'
//     ];
    
//     if (typicalHarmfulIngredients.any((keyword) => lowerIngredient.contains(keyword))) {
//       return {
//         "name": originalName,
//         "category": "Moderate",
//         "description": "Processed ingredient with potential health concerns",
//         "source": "Food Ingredient Analysis"
//       };
//     }
    
//     if (typicalSafeIngredients.any((keyword) => lowerIngredient.contains(keyword))) {
//       return {
//         "name": originalName,
//         "category": "Safe",
//         "description": "Natural ingredient with nutritional benefits",
//         "source": "Food Ingredient Analysis"
//       };
//     }
    
//     // Default to moderate for unknown ingredients
//     return {
//       "name": originalName,
//       "category": "Moderate",
//       "description": "Unknown ingredient - caution advised",
//       "source": "Default Classification"
//     };
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Food Safety Analysis"),
//         backgroundColor: _getAppBarColor(),
//         foregroundColor: Colors.white,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.info_outline),
//             onPressed: _showDebugInfo,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: Colors.green[600]),
//                   const SizedBox(height: 16),
//                   Text("Analyzing food ingredients...", style: TextStyle(fontSize: 16)),
//                   const SizedBox(height: 8),
//                   Text("Detecting harmful chemicals and additives", 
//                        style: TextStyle(fontSize: 12, color: Colors.grey)),
//                 ],
//               ),
//             )
//           : totalIngredients == 0
//               ? _buildNoIngredientsFound()
//               : _buildResults(),
//     );
//   }

//   Color _getAppBarColor() {
//     if (score >= 7) return Colors.green[600]!;
//     if (score >= 4) return Colors.orange[600]!;
//     return Colors.red[600]!;
//   }

//   Widget _buildNoIngredientsFound() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.search_off, size: 80, color: Colors.orange),
//             const SizedBox(height: 16),
//             Text(
//               "No Ingredients Detected",
//               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               "The image may not contain a clear ingredients list.",
//               textAlign: TextAlign.center,
//               style: TextStyle(color: Colors.grey[600]),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () => Navigator.pop(context),
//               icon: Icon(Icons.camera_alt),
//               label: Text("Try Again"),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green[600],
//                 foregroundColor: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildResults() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (productName.isNotEmpty || brandName.isNotEmpty) _buildProductCard(),
//           if (productName.isNotEmpty || brandName.isNotEmpty) const SizedBox(height: 16),
//           _buildScoreCard(),
//           const SizedBox(height: 20),
//           _buildFilterSummary(),
//           const SizedBox(height: 20),
//           _buildIngredientsCard(),
//           const SizedBox(height: 20),
//           if (dataMap.values.any((v) => v > 0)) _buildPieChart(),
//           const SizedBox(height: 20),
//           _buildActionButtons(),
//         ],
//       ),
//     );
//   }

//   Widget _buildProductCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.local_grocery_store, color: Colors.blue[600], size: 24),
//                 const SizedBox(width: 8),
//                 Text(
//                   "Product Information",
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 12),
//             if (brandName.isNotEmpty) ...[
//               Text(
//                 "Brand: $brandName",
//                 style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//               ),
//               const SizedBox(height: 4),
//             ],
//             Text(
//               "Product: $productName",
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFilterSummary() {
//     int originalCount = extractedIngredients.length;
//     int filteredCount = filteredIngredients.length;
//     int removedCount = originalCount - filteredCount;
    
//     return Card(
//       elevation: 2,
//       color: Colors.blue[50],
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Icon(Icons.filter_alt, color: Colors.blue[700], size: 20),
//                 const SizedBox(width: 8),
//                 Text(
//                   "Ingredient Filtering Summary",
//                   style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[800]),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               "Found $originalCount total ingredients, filtered out $removedCount unnecessary ones",
//               style: TextStyle(color: Colors.blue[700]),
//             ),
//             Text(
//               "Analyzing $filteredCount relevant ingredients for safety",
//               style: TextStyle(color: Colors.blue[700]),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildScoreCard() {
//     Color scoreColor = score >= 7 ? Colors.green : score >= 4 ? Colors.orange : Colors.red;
//     String scoreGrade = score >= 8 ? 'A' : 
//                        score >= 6 ? 'B' : 
//                        score >= 4 ? 'C' : 
//                        score >= 2 ? 'D' : 'F';
    
//     String healthMessage = _getHealthMessage();

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Row(
//               children: [
//                 Container(
//                   width: 70,
//                   height: 70,
//                   decoration: BoxDecoration(
//                     color: scoreColor,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Center(
//                     child: Text(
//                       scoreGrade,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "Safety Score: ${score.toStringAsFixed(1)}/10",
//                         style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         _getScoreMessage(),
//                         style: TextStyle(fontSize: 16, color: scoreColor, fontWeight: FontWeight.bold),
//                       ),
//                       if (healthMessage.isNotEmpty) ...[
//                         const SizedBox(height: 4),
//                         Text(
//                           healthMessage,
//                           style: TextStyle(fontSize: 12, color: Colors.grey[700]),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceAround,
//               children: [
//                 _buildStatColumn("$totalIngredients", "Total", Colors.blue),
//                 _buildStatColumn("$harmfulCount", "Harmful", Colors.red),
//                 _buildStatColumn("$moderateCount", "Moderate", Colors.orange),
//                 _buildStatColumn("$safeCount", "Safe", Colors.green),
//               ],
//             ),
//             if (harmfulCount > 0) ...[
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.red[50],
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.red[200]!),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.warning, color: Colors.red[600]),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         "Contains $harmfulCount harmful ingredient${harmfulCount > 1 ? 's' : ''}",
//                         style: TextStyle(
//                           color: Colors.red[800],
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildIngredientsCard() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Ingredients Analysis ($totalIngredients found)",
//               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 12),
//             ...analyzedIngredients.map((ingredient) => _buildIngredientItem(ingredient)),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildIngredientItem(Map<String, dynamic> ingredient) {
//     Color categoryColor = _getCategoryColor(ingredient["category"]);
    
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 12,
//             height: 12,
//             margin: const EdgeInsets.only(top: 4, right: 12),
//             decoration: BoxDecoration(
//               color: categoryColor,
//               shape: BoxShape.circle,
//             ),
//           ),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         ingredient["name"],
//                         style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                       decoration: BoxDecoration(
//                         color: categoryColor.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: categoryColor),
//                       ),
//                       child: Text(
//                         ingredient["category"].toUpperCase(),
//                         style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.bold,
//                           color: categoryColor,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   ingredient["description"],
//                   style: TextStyle(fontSize: 14, color: Colors.grey[700]),
//                 ),
//                 if (ingredient["source"] != null) ...[
//                   const SizedBox(height: 2),
//                   Text(
//                     "Source: ${ingredient["source"]}",
//                     style: TextStyle(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPieChart() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             const Text(
//               "Safety Distribution",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 16),
//             SizedBox(
//               height: 200,
//               child: pie_chart.PieChart(
//                 dataMap: dataMap,
//                 animationDuration: const Duration(milliseconds: 800),
//                 chartLegendSpacing: 32,
//                 chartRadius: MediaQuery.of(context).size.width / 2.5,
//                 colorList: colorList,
//                 chartType: pie_chart.ChartType.disc,
//                 legendOptions: const pie_chart.LegendOptions(
//                   legendPosition: pie_chart.LegendPosition.right,
//                   showLegends: true,
//                   legendShape: BoxShape.circle,
//                   legendTextStyle: TextStyle(fontSize: 14),
//                 ),
//                 chartValuesOptions: const pie_chart.ChartValuesOptions(
//                   showChartValueBackground: true,
//                   showChartValues: true,
//                   showChartValuesInPercentage: true,
//                   decimalPlaces: 1,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildActionButtons() {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton.icon(
//             onPressed: () => Navigator.pop(context),
//             icon: const Icon(Icons.camera_alt),
//             label: const Text("Scan Another"),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green[600],
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(vertical: 12),
//             ),
//           ),
//         ),
//         const SizedBox(width: 16),
//         Expanded(
//           child: OutlinedButton.icon(
//             onPressed: () {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Share feature coming soon!")),
//               );
//             },
//             icon: const Icon(Icons.share),
//             label: const Text("Share"),
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(vertical: 12),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStatColumn(String value, String label, Color color) {
//     return Column(
//       children: [
//         Text(
//           value,
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//             color: color,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//         ),
//       ],
//     );
//   }

//   Color _getCategoryColor(String category) {
//     switch (category.toLowerCase()) {
//       case "harmful":
//         return Colors.red;
//       case "moderate":
//         return Colors.orange;
//       case "safe":
//       default:
//         return Colors.green;
//     }
//   }

//   String _getHealthMessage() {
//     if (harmfulCount >= 3) {
//       return "High in harmful chemicals - avoid regular consumption";
//     } else if (harmfulCount >= 1) {
//       return "Contains harmful additives - consume occasionally";
//     } else if (moderateCount >= 3) {
//       return "Multiple processed ingredients - moderate consumption advised";
//     }
//     return "";
//   }

//   String _getScoreMessage() {
//     if (score >= 8) return "Excellent - Mostly Natural";
//     if (score >= 6) return "Good - Minimal Processing";
//     if (score >= 4) return "Fair - Some Additives";
//     if (score >= 2) return "Poor - Multiple Issues";
//     return "Very Poor - Avoid Regular Use";
//   }

//   void _showDebugInfo() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Debug Information"),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text("Raw OCR Text:", style: TextStyle(fontWeight: FontWeight.bold)),
//               SizedBox(height: 8),
//               Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[100],
//                   border: Border.all(color: Colors.grey[300]!),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(_rawOcrText.isEmpty ? "No text extracted" : _rawOcrText),
//               ),
//               SizedBox(height: 16),
//               Text("Product Information:", style: TextStyle(fontWeight: FontWeight.bold)),
//               SizedBox(height: 8),
//               Text("Brand: ${brandName.isEmpty ? 'Not detected' : brandName}"),
//               Text("Product: ${productName.isEmpty ? 'Not detected' : productName}"),
//               SizedBox(height: 16),
//               Text("Original Ingredients (${extractedIngredients.length}):", 
//                    style: TextStyle(fontWeight: FontWeight.bold)),
//               SizedBox(height: 8),
//               Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.orange[50],
//                   border: Border.all(color: Colors.orange[200]!),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(extractedIngredients.isEmpty 
//                     ? "None found" 
//                     : extractedIngredients.map((ing) => "• $ing").join("\n")),
//               ),
//               SizedBox(height: 16),
//               Text("Filtered Ingredients (${filteredIngredients.length}):", 
//                    style: TextStyle(fontWeight: FontWeight.bold)),
//               SizedBox(height: 8),
//               Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.blue[50],
//                   border: Border.all(color: Colors.blue[200]!),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//                 child: Text(filteredIngredients.isEmpty 
//                     ? "None found" 
//                     : filteredIngredients.map((ing) => "• $ing").join("\n")),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text("Close"),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<bool> _testFirebaseConnection() async {
//     try {
//       await FirebaseFirestore.instance
//           .collection('chemicals')
//           .limit(1)
//           .get()
//           .timeout(Duration(seconds: 5));
//       return true;
//     } catch (e) {
//       print("Firebase connection test failed: $e");
//       return false;
//     }
//   }
// }


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pie_chart/pie_chart.dart' as pie_chart;
import 'package:share_plus/share_plus.dart';

class OCRResultPage extends StatefulWidget {
  final File imageFile;
  final String? barcode;
  const OCRResultPage({super.key, required this.imageFile, this.barcode});

  @override
  _OCRResultPageState createState() => _OCRResultPageState();
}

class _OCRResultPageState extends State<OCRResultPage> {
  String _ocrText = "Extracting and analyzing ingredients...";
  String _rawOcrText = "";
  bool _isLoading = true;

  // Product information
  String productName = "";
  String brandName = "";
  
  int totalIngredients = 0;
  int harmfulCount = 0;
  int safeCount = 0;
  int moderateCount = 0;
  double score = 0.0;

  List<Map<String, dynamic>> analyzedIngredients = [];
  List<String> extractedIngredients = [];
  List<String> filteredIngredients = [];
  
  Map<String, double> dataMap = {
    "Safe": 0,
    "Moderate": 0,
    "Harmful": 0,
  };

  final List<Color> colorList = [
    Colors.green,
    Colors.orange,
    Colors.red,
  ];

  // Enhanced unnecessary ingredients filter
  final Set<String> unnecessaryIngredients = {
    'water', 'carbonated water', 'purified water', 'filtered water',
    'natural flavor', 'natural flavors', 'natural flavoring',
    'artificial flavor', 'artificial flavors', 'artificial flavoring',
    'natural and artificial flavors', 'flavor', 'flavoring',
    'spices', 'spice', 'herbs', 'natural spices',
    'color', 'colors', 'colour', 'colours', 'coloring', 'colouring',
    'natural color', 'natural colors', 'artificial colors',
    'caramel color', 'caramel coloring',
    'vitamins and minerals', 'vitamins', 'minerals',
    'added vitamins', 'fortified with vitamins',
    'less than 2%', 'contains 2% or less',
    'and other natural flavors', 'natural and artificial',
  };

  @override
  void initState() {
    super.initState();
    _runOCR();
  }

  Future<void> _runOCR() async {
    setState(() => _isLoading = true);

    try {
      final inputImage = InputImage.fromFile(widget.imageFile);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognizedText = await textRecognizer.processImage(inputImage);
      textRecognizer.close();

      String rawText = recognizedText.text;
      _rawOcrText = rawText;
      
      print("=== RAW OCR TEXT ===");
      print(rawText);
      print("==================");

      // Extract product name first
      String detectedProductName = _extractProductName(rawText);
      String detectedBrandName = _extractBrandName(rawText);
      
      // Enhanced ingredient extraction
      List<String> ingredients = _extractIngredientsEnhanced(rawText);
      
      // Filter unnecessary ingredients
      List<String> filtered = _filterUnnecessaryIngredients(ingredients);
      
      print("=== PRODUCT INFO ===");
      print("Product: $detectedProductName");
      print("Brand: $detectedBrandName");
      print("===================");
      
      print("=== EXTRACTED INGREDIENTS ===");
      print("Raw ingredients (${ingredients.length}): $ingredients");
      print("Filtered ingredients (${filtered.length}): $filtered");
      print("=============================");

      if (filtered.isEmpty) {
        setState(() {
          _ocrText = "No relevant ingredients found. The image may be unclear or not contain an ingredients list.";
          _isLoading = false;
        });
        return;
      }

      setState(() {
        productName = detectedProductName;
        brandName = detectedBrandName;
        extractedIngredients = ingredients;
        filteredIngredients = filtered;
        totalIngredients = filtered.length;
      });

      await _analyzeIngredients(filtered);

    } catch (e) {
      print("OCR Error: $e");
      setState(() {
        _ocrText = "Error extracting text: $e";
        _isLoading = false;
      });
    }
  }

  String _extractProductName(String rawText) {
    List<String> lines = rawText.split('\n');
    
    // Strategy 1: Look for largest text (usually product name)
    String largestText = "";
    for (String line in lines.take(5)) { // Check first 5 lines
      String cleanLine = line.trim();
      if (cleanLine.length > largestText.length && 
          cleanLine.length > 3 && 
          cleanLine.length < 50 &&
          !_isIngredientKeyword(cleanLine) &&
          !_isNutritionalInfo(cleanLine) &&
          !_isManufacturerInfo(cleanLine)) {
        largestText = cleanLine;
      }
    }
    
    // Strategy 2: Look for common product name patterns
    for (String line in lines.take(8)) {
      String lowerLine = line.toLowerCase().trim();
      
      // Skip obvious non-product names
      if (_isIngredientKeyword(lowerLine) || 
          _isNutritionalInfo(lowerLine) ||
          _isManufacturerInfo(lowerLine) ||
          lowerLine.length < 3) continue;
      
      // Look for product patterns
      if (_isLikelyProductName(line.trim())) {
        return _cleanProductName(line.trim());
      }
    }
    
    return largestText.isNotEmpty ? _cleanProductName(largestText) : "Unknown Product";
  }

  String _extractBrandName(String rawText) {
    List<String> lines = rawText.split('\n');
    
    // Look for brand patterns in first few lines
    for (String line in lines.take(6)) {
      String cleanLine = line.trim();
      if (cleanLine.length > 2 && 
          cleanLine.length < 25 &&
          _isLikelyBrandName(cleanLine)) {
        return _cleanProductName(cleanLine);
      }
    }
    
    return "";
  }

  bool _isLikelyProductName(String text) {
    String lower = text.toLowerCase();
    
    // Contains product keywords
    List<String> productKeywords = [
      'drink', 'juice', 'soda', 'cola', 'water', 'tea', 'coffee',
      'chips', 'crackers', 'cookies', 'biscuits', 'candy', 'chocolate',
      'cereal', 'bar', 'snack', 'mix', 'sauce', 'dressing',
      'energy', 'protein', 'vitamin', 'original', 'classic', 'premium'
    ];
    
    return productKeywords.any((keyword) => lower.contains(keyword)) ||
           (text.length >= 4 && text.length <= 35 && 
            RegExp(r'^[A-Za-z0-9\s\-&\.]+$').hasMatch(text));
  }

  bool _isLikelyBrandName(String text) {
    String upper = text.toUpperCase();
    // All caps text in first lines is often brand name
    return text == upper && text.length >= 3 && text.length <= 20;
  }

  bool _isIngredientKeyword(String text) {
    String lower = text.toLowerCase();
    return lower.contains('ingredient') || 
           lower.contains('contains') ||
           lower.contains('may contain') ||
           lower.contains('allergen');
  }

  bool _isNutritionalInfo(String text) {
    String lower = text.toLowerCase();
    return lower.contains('nutrition') ||
           lower.contains('calories') ||
           lower.contains('serving') ||
           lower.contains('per 100g') ||
           lower.contains('energy') && lower.contains('kj');
  }

  bool _isManufacturerInfo(String text) {
    String lower = text.toLowerCase();
    return lower.contains('manufactured') ||
           lower.contains('distributed') ||
           lower.contains('made by') ||
           lower.contains('address') ||
           lower.contains('tel:') ||
           lower.contains('best before');
  }

  String _cleanProductName(String name) {
    return name
        .replaceAll(RegExp(r'[^\w\s\-&\.]'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  List<String> _filterUnnecessaryIngredients(List<String> ingredients) {
    List<String> filtered = [];
    
    for (String ingredient in ingredients) {
      String lowerIngredient = ingredient.toLowerCase().trim();
      
      // Skip if it's in unnecessary list
      bool isUnnecessary = false;
      for (String unnecessary in unnecessaryIngredients) {
        if (lowerIngredient == unnecessary || 
            lowerIngredient.contains(unnecessary) ||
            unnecessary.contains(lowerIngredient)) {
          isUnnecessary = true;
          break;
        }
      }
      
      // Skip very short ingredients or obvious non-ingredients
      if (isUnnecessary || 
          ingredient.length < 3 ||
          _isQuantityOnly(ingredient) ||
          _isENumber(ingredient) && ingredient.length < 6) {
        print("Filtered out: $ingredient");
        continue;
      }
      
      filtered.add(ingredient);
    }
    
    return filtered;
  }

  bool _isQuantityOnly(String text) {
    // Check if it's just numbers, percentages, or measurements
    return RegExp(r'^\d+\.?\d*\s*(mg|g|ml|l|%|oz|lb)?\s*$', caseSensitive: false)
        .hasMatch(text.trim());
  }

  bool _isENumber(String text) {
    return RegExp(r'^E\d+$', caseSensitive: false).hasMatch(text.trim());
  }

  List<String> _extractIngredientsEnhanced(String rawText) {
    String text = rawText.toLowerCase();
    Set<String> allIngredients = {};

    // Method 1: Standard ingredient patterns
    List<RegExp> patterns = [
      RegExp(r'ingredients?\s*:?\s*([^.]*?)(?=contains|allergen|manufactured|distributed|nutrition|net\s*wt|best|exp|storage|$)', multiLine: true),
      RegExp(r'contains?\s*:?\s*([^.]*?)(?=allergen|manufactured|distributed|nutrition|net\s*wt|best|exp|$)', multiLine: true),
    ];

    for (RegExp pattern in patterns) {
      Iterable<RegExpMatch> matches = pattern.allMatches(text);
      for (RegExpMatch match in matches) {
        String ingredientText = match.group(1) ?? "";
        if (ingredientText.trim().isNotEmpty) {
          List<String> parsed = _parseIngredientText(ingredientText);
          allIngredients.addAll(parsed);
        }
      }
    }

    // Method 2: Line-by-line analysis with better context detection
    List<String> lines = rawText.split('\n');
    bool inIngredientSection = false;
    String currentSection = "";
    
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i];
      String lowerLine = line.toLowerCase().trim();
      
      // Detect start of ingredients section
      if (lowerLine.contains('ingredient') || 
          (lowerLine.contains('contains:') && !lowerLine.contains('may contain'))) {
        inIngredientSection = true;
        String afterKeyword = "";
        if (lowerLine.contains(':')) {
          afterKeyword = line.substring(line.indexOf(':') + 1).trim();
        }
        if (afterKeyword.isNotEmpty) {
          currentSection += " " + afterKeyword;
        }
        continue;
      }
      
      // Detect end of ingredients section
      if (inIngredientSection && (
        lowerLine.contains('allergen') || 
        lowerLine.contains('may contain') ||
        lowerLine.contains('manufactured') ||
        lowerLine.contains('nutrition') ||
        lowerLine.contains('net wt') ||
        lowerLine.contains('storage') ||
        lowerLine.contains('best before') ||
        (lowerLine.isEmpty && i < lines.length - 1 && 
         lines[i + 1].toLowerCase().contains('nutrition'))
      )) {
        break;
      }
      
      if (inIngredientSection) {
        currentSection += " " + line.trim();
      }
    }
    
    if (currentSection.isNotEmpty) {
      allIngredients.addAll(_parseIngredientText(currentSection));
    }

    // Clean and return results
    return allIngredients
        .map((ing) => _cleanIngredientName(ing))
        .where((ing) => ing.isNotEmpty && ing.length > 2)
        .toList();
  }

  List<String> _parseIngredientText(String text) {
    // Enhanced parsing with better separator detection
    text = text
        .replaceAll(RegExp(r'[(){}[\]]'), ' ')
        .replaceAll(RegExp(r'\b(?:and|or)\b', caseSensitive: false), ',')
        .replaceAll(RegExp(r'[;:]'), ',')
        .replaceAll('.', ',')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    List<String> ingredients = [];
    
    // Split by commas and process each part
    for (String part in text.split(',')) {
      String cleaned = part.trim();
      if (cleaned.isEmpty || cleaned.length < 3) continue;
      
      // Handle "ingredient (details)" format
      if (cleaned.contains('(') && cleaned.contains(')')) {
        String mainIngredient = cleaned.substring(0, cleaned.indexOf('(')).trim();
        if (mainIngredient.isNotEmpty && mainIngredient.length > 2) {
          ingredients.add(mainIngredient);
        }
      } else {
        ingredients.add(cleaned);
      }
    }

    return ingredients
        .map((e) => _cleanIngredientName(e))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  String _cleanIngredientName(String ingredient) {
    ingredient = ingredient
        .replaceAll(RegExp(r'^\d+\.?\s*'), '') // Remove leading numbers
        .replaceAll(RegExp(r'^[-•*]\s*'), '') // Remove bullet points
        .replaceAll(RegExp(r'\s*\([^)]*\)\s*'), ' ') // Remove parentheses content
        .replaceAll(RegExp(r'[<>""''`]'), '') // Remove quotes
        .replaceAll(RegExp(r'\d+\s*(mg|g|ml|%|oz)\b', caseSensitive: false), '') // Remove quantities
        .replaceAll(RegExp(r'\s+'), ' ') // Normalize spaces
        .replaceAll(RegExp(r',$'), '') // Remove trailing comma
        .trim();

    return _capitalizeWords(ingredient);
  }

  String _capitalizeWords(String text) {
    if (text.isEmpty) return text;
    return text.split(' ')
        .map((word) => word.isNotEmpty 
            ? word[0].toUpperCase() + word.substring(1).toLowerCase()
            : word)
        .join(' ');
  }

  Future<void> _analyzeIngredients(List<String> ingredients) async {
    int safe = 0, moderate = 0, harmful = 0;
    List<Map<String, dynamic>> results = [];

    for (String ingredient in ingredients) {
      try {
        Map<String, dynamic> analysis = await _analyzeIngredient(ingredient);
        results.add(analysis);
        
        String category = analysis['category'];
        switch (category.toLowerCase()) {
          case 'harmful':
            harmful++;
            break;
          case 'moderate':
            moderate++;
            break;
          case 'safe':
          default:
            safe++;
            break;
        }
      } catch (e) {
        print("Error analyzing ingredient '$ingredient': $e");
        // Default to moderate instead of safe for unknown ingredients
        moderate++;
        results.add({
          "name": ingredient,
          "category": "Moderate",
          "description": "Analysis error - treated with caution",
        });
      }
    }

    // STRICTER SCORING SYSTEM
    double totalWeight = totalIngredients.toDouble();
    
    if (totalWeight > 0) {
      // Base score calculation with heavy penalties for harmful ingredients
      double baseScore = ((safe * 8 + moderate * 5 + harmful * 1) / totalWeight);
      
      // Additional penalty if harmful ingredients exceed safe ones
      if (harmful > safe) {
        baseScore = baseScore * 0.5; // Cut score in half
      }
      
      // Penalty for high sugar content
      bool hasHighSugar = ingredients.any((ing) => _containsSugarKeyword(ing.toLowerCase()));
      if (hasHighSugar) {
        baseScore = baseScore * 0.7; // 30% penalty for high sugar
      }

      // Penalty for processed foods
      bool hasProcessedIngredients = ingredients.any((ing) => _containsProcessedKeyword(ing.toLowerCase()));
      if (hasProcessedIngredients) {
        baseScore = baseScore * 0.8; // 20% penalty for processed ingredients
      }
      
      score = baseScore.clamp(0.0, 10.0);
    } else {
      score = 0.0;
    }

    setState(() {
      analyzedIngredients = results;
      dataMap = {
        "Safe": safe.toDouble(),
        "Moderate": moderate.toDouble(),
        "Harmful": harmful.toDouble(),
      };
      harmfulCount = harmful;
      safeCount = safe;
      moderateCount = moderate;
      _isLoading = false;
      _ocrText = "Analysis complete! Found $totalIngredients relevant ingredients. "
                "${harmful > 0 ? '⚠️ Contains $harmful harmful ingredients!' : ''}";
    });
  }

  Future<Map<String, dynamic>> _analyzeIngredient(String ingredient) async {
    String lowerIngredient = ingredient.toLowerCase().trim();
    
    try {
      print("Analyzing ingredient: $ingredient");
      
      // Enhanced Firebase querying with better matching strategies
      QuerySnapshot snapshot = await _performFirebaseQuery(lowerIngredient);
      
      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first.data() as Map<String, dynamic>;
        String category = (doc['category'] as String? ?? 'Unknown').trim();
        String description = (doc['description'] as String? ?? 'No description available').trim();
        String riskLevel = (doc['risk_level'] as String? ?? category).trim();
        List<dynamic> healthEffects = doc['health_effects'] as List<dynamic>? ?? [];
        
        print("Found in Firebase: $ingredient -> $category");
        
        return {
          "name": ingredient,
          "category": _normalizeCategory(category),
          "description": description.isNotEmpty ? description : _buildDescriptionFromHealthEffects(healthEffects),
          "risk_level": riskLevel,
          "health_effects": healthEffects,
          "source": "Firebase Database"
        };
      }
      
    } catch (e) {
      print("Firebase error for ingredient '$ingredient': $e");
    }
    
    // Enhanced local analysis with comprehensive chemical database
    return _getEnhancedLocalAnalysis(lowerIngredient, ingredient);
  }

  Future<QuerySnapshot> _performFirebaseQuery(String ingredient) async {
    // Strategy 1: Exact match
    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('chemicals')
        .where('name', isEqualTo: ingredient)
        .limit(1)
        .get();
    
    if (snapshot.docs.isNotEmpty) return snapshot;
    
    // Strategy 2: Aliases array contains
    snapshot = await FirebaseFirestore.instance
        .collection('chemicals')
        .where('aliases', arrayContains: ingredient)
        .limit(1)
        .get();
    
    if (snapshot.docs.isNotEmpty) return snapshot;
    
    // Strategy 3: Clean ingredient name variations
    String cleanIngredient = ingredient
        .replaceAll(RegExp(r'\s+(powder|extract|oil|acid|salt)$'), '')
        .trim();
    
    if (cleanIngredient != ingredient) {
      snapshot = await FirebaseFirestore.instance
          .collection('chemicals')
          .where('aliases', arrayContains: cleanIngredient)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) return snapshot;
    }
    
    // Strategy 4: Word-by-word search for compound ingredients
    if (ingredient.contains(' ')) {
      List<String> words = ingredient.split(' ');
      for (String word in words.where((w) => w.length > 3)) {
        snapshot = await FirebaseFirestore.instance
            .collection('chemicals')
            .where('aliases', arrayContains: word)
            .limit(1)
            .get();
        
        if (snapshot.docs.isNotEmpty) {
          print("Found match for word: $word in compound: $ingredient");
          return snapshot;
        }
      }
    }
    
    return snapshot; // Empty snapshot
  }

  String _normalizeCategory(String category) {
    String lower = category.toLowerCase();
    if (lower.contains('safe') || lower.contains('good') || lower.contains('beneficial')) return 'Safe';
    if (lower.contains('moderate') || lower.contains('caution') || lower.contains('medium')) return 'Moderate';
    if (lower.contains('harmful') || lower.contains('dangerous') || lower.contains('bad') || lower.contains('toxic')) return 'Harmful';
    return 'Safe'; // Default to safe for unknown categories
  }

  String _buildDescriptionFromHealthEffects(List<dynamic> healthEffects) {
    if (healthEffects.isEmpty) return 'No specific health effects documented';
    return healthEffects.take(2).join(', ');
  }

  Map<String, dynamic> _getEnhancedLocalAnalysis(String lowerIngredient, String originalName) {
    // COMPREHENSIVE DATABASE FOR ALL FOOD TYPES
    Map<String, Map<String, String>> knownIngredients = {
      // HARMFUL CHEMICALS - RED
      // Sugars and Sweeteners
      'high fructose corn syrup': {'category': 'Harmful', 'description': 'Linked to obesity, diabetes, fatty liver disease'},
      'hfcs': {'category': 'Harmful', 'description': 'Linked to obesity, diabetes, fatty liver disease'},
      'corn syrup': {'category': 'Harmful', 'description': 'High in empty calories, promotes weight gain'},
      'fructose': {'category': 'Harmful', 'description': 'Excess consumption linked to liver damage'},
      'sucrose': {'category': 'Harmful', 'description': 'Added sugar contributes to obesity and diabetes'},
      'glucose': {'category': 'Harmful', 'description': 'Added sugar spikes blood sugar'},
      'dextrose': {'category': 'Harmful', 'description': 'Rapidly absorbed sugar'},
      'maltodextrin': {'category': 'Harmful', 'description': 'High glycemic index, spikes blood sugar'},
      'sugar': {'category': 'Harmful', 'description': 'Added sugar contributes to inflammation'},
      'cane sugar': {'category': 'Harmful', 'description': 'Added sugar linked to metabolic diseases'},
      'brown sugar': {'category': 'Harmful', 'description': 'Added sugar with minimal nutritional benefit'},
      'fruit juice concentrate': {'category': 'Harmful', 'description': 'Concentrated sugar without fiber'},

      // Artificial Sweeteners
      'aspartame': {'category': 'Harmful', 'description': 'Neurotoxin linked to headaches and neurological damage'},
      'acesulfame potassium': {'category': 'Harmful', 'description': 'Potential carcinogen'},
      'sucralose': {'category': 'Harmful', 'description': 'Damages gut microbiome'},
      'saccharin': {'category': 'Harmful', 'description': 'Known carcinogen in animal studies'},

      // Preservatives
      'sodium benzoate': {'category': 'Harmful', 'description': 'Forms benzene (carcinogen)'},
      'potassium benzoate': {'category': 'Harmful', 'description': 'Can form carcinogenic benzene'},
      'potassium sorbate': {'category': 'Harmful', 'description': 'DNA damage potential'},
      'sodium nitrate': {'category': 'Harmful', 'description': 'Linked to cancer risk'},
      'sodium nitrite': {'category': 'Harmful', 'description': 'Carcinogenic, associated with cancer'},

      // Artificial Colors
      'red 40': {'category': 'Harmful', 'description': 'Carcinogenic, linked to ADHD'},
      'yellow 5': {'category': 'Harmful', 'description': 'Allergic reactions, potential carcinogen'},
      'yellow 6': {'category': 'Harmful', 'description': 'Adrenal and kidney tumors'},
      'blue 1': {'category': 'Harmful', 'description': 'Chromosome damage risk'},
      'blue 2': {'category': 'Harmful', 'description': 'Brain tumors in studies'},
      'caramel color': {'category': 'Harmful', 'description': 'May contain carcinogenic contaminant'},

      // Flavor Enhancers
      'monosodium glutamate': {'category': 'Harmful', 'description': 'Neurotoxin, can cause headaches'},
      'msg': {'category': 'Harmful', 'description': 'Neurotoxin, can cause headaches'},
      'disodium guanylate': {'category': 'Harmful', 'description': 'Flavor enhancer with health concerns'},

      // Stabilizers and Thickeners
      'carrageenan': {'category': 'Harmful', 'description': 'Inflammatory, digestive issues'},
      'polysorbate 80': {'category': 'Harmful', 'description': 'Causes intestinal inflammation'},
      
      // Antioxidants
      'bht': {'category': 'Harmful', 'description': 'Butylated hydroxytoluene, potential carcinogen'},
      'bha': {'category': 'Harmful', 'description': 'Butylated hydroxyanisole, possible carcinogen'},
      'tbhq': {'category': 'Harmful', 'description': 'Tertiary butylhydroquinone, toxic'},

      // Emulsifiers
      'propylene glycol': {'category': 'Harmful', 'description': 'Industrial chemical, organ toxicity'},
      'sodium stearoyl lactylate': {'category': 'Harmful', 'description': 'Allergic reactions, toxic'},

      // MODERATE CHEMICALS - ORANGE
      'xanthan gum': {'category': 'Moderate', 'description': 'Generally safe but digestive issues possible'},
      'gellan gum': {'category': 'Moderate', 'description': 'Generally safe but limited studies'},
      'cellulose gum': {'category': 'Moderate', 'description': 'Generally safe but can cause bloating'},
      'citric acid': {'category': 'Moderate', 'description': 'Can erode tooth enamel'},
      'malic acid': {'category': 'Moderate', 'description': 'Can contribute to tooth erosion'},
      'fumaric acid': {'category': 'Moderate', 'description': 'Generally safe in small amounts'},
      'lecithin': {'category': 'Moderate', 'description': 'Generally safe, often from GMO sources'},

      // SAFE CHEMICALS - GREEN
      'fruit juice': {'category': 'Safe', 'description': 'Natural fruit content with vitamins'},
      'vegetable juice': {'category': 'Safe', 'description': 'Natural vegetable content'},
      'pure juice': {'category': 'Safe', 'description': '100% juice without additives'},
      'water': {'category': 'Safe', 'description': 'Essential hydration'},
      'stevia': {'category': 'Safe', 'description': 'Natural zero-calorie sweetener'},
      'monk fruit': {'category': 'Safe', 'description': 'Natural zero-calorie sweetener'},
      'ascorbic acid': {'category': 'Safe', 'description': 'Vitamin C, generally beneficial'},
      'vitamin c': {'category': 'Safe', 'description': 'Essential antioxidant vitamin'},
      'vitamin a': {'category': 'Safe', 'description': 'Essential for vision and immune function'},
      'vitamin d': {'category': 'Safe', 'description': 'Essential for bone health'},
      'calcium': {'category': 'Safe', 'description': 'Essential for bone health'},
      'potassium': {'category': 'Safe', 'description': 'Essential mineral for heart function'},
    };

    // ENHANCED MATCHING LOGIC
    for (String key in knownIngredients.keys) {
      // Exact match
      if (lowerIngredient == key) {
        return {
          "name": originalName,
          "category": knownIngredients[key]!['category']!,
          "description": knownIngredients[key]!['description']!,
          "source": "Local Database"
        };
      }
      
      // Partial match (ingredient contains keyword)
      if (lowerIngredient.contains(key) && key.length > 3) {
        return {
          "name": originalName,
          "category": knownIngredients[key]!['category']!,
          "description": knownIngredients[key]!['description']!,
          "source": "Local Database (Partial Match)"
        };
      }
      
      // Keyword match (keyword contains ingredient)
      if (key.contains(lowerIngredient) && lowerIngredient.length > 3) {
        return {
          "name": originalName,
          "category": knownIngredients[key]!['category']!,
          "description": knownIngredients[key]!['description']!,
          "source": "Local Database (Keyword Match)"
        };
      }
    }
    
    // Enhanced pattern matching for all food types
    if (_containsSugarKeyword(lowerIngredient)) {
      return {
        "name": originalName,
        "category": "Harmful",
        "description": "Added sugar contributes to obesity, diabetes, heart disease",
        "source": "Sugar Detection Algorithm"
      };
    }
    
    if (_containsArtificialSweetenerKeyword(lowerIngredient)) {
      return {
        "name": originalName,
        "category": "Harmful",
        "description": "Artificial sweetener with potential health risks",
        "source": "Sweetener Detection Algorithm"
      };
    }
    
    if (_containsPreservativeKeyword(lowerIngredient)) {
      return {
        "name": originalName,
        "category": "Harmful",
        "description": "Chemical preservative with health concerns",
        "source": "Preservative Detection Algorithm"
      };
    }
    
    if (_containsArtificialColorKeyword(lowerIngredient)) {
      return {
        "name": originalName,
        "category": "Harmful",
        "description": "Artificial color linked to health issues",
        "source": "Color Detection Algorithm"
      };
    }

    if (_containsProcessedKeyword(lowerIngredient)) {
      return {
        "name": originalName,
        "category": "Moderate",
        "description": "Processed ingredient commonly found in packaged foods",
        "source": "Processed Food Detection"
      };
    }

    // Default classification
    return _classifyByDefaultFoodRules(lowerIngredient, originalName);
  }

  bool _containsSugarKeyword(String ingredient) {
    List<String> sugarKeywords = [
      'sugar', 'syrup', 'sweetener', 'sweetened', 'nectar',
      'concentrate', 'fructose', 'glucose', 'sucrose', 'dextrose',
      'maltose', 'lactose', 'maltodextrin', 'corn sweetener', 'honey'
    ];
    
    return sugarKeywords.any((keyword) => ingredient.contains(keyword));
  }

  bool _containsArtificialSweetenerKeyword(String ingredient) {
    List<String> sweetenerKeywords = [
      'aspartame', 'acesulfame', 'sucralose', 'saccharin', 'neotame',
      'advantame', 'sweetener', 'sugar-free', 'diet'
    ];
    
    return sweetenerKeywords.any((keyword) => ingredient.contains(keyword));
  }

  bool _containsPreservativeKeyword(String ingredient) {
    List<String> preservativeKeywords = [
      'benzoate', 'sorbate', 'sulfite', 'nitrate', 'nitrite',
      'preservative', 'preserved', 'bht', 'bha', 'tbhq'
    ];
    
    return preservativeKeywords.any((keyword) => ingredient.contains(keyword));
  }

  bool _containsArtificialColorKeyword(String ingredient) {
    List<String> colorKeywords = [
      'red', 'yellow', 'blue', 'green', 'color', 'colour',
      'dye', 'caramel', 'fd&c', 'e-number'
    ];
    
    return colorKeywords.any((keyword) => ingredient.contains(keyword));
  }

  bool _containsProcessedKeyword(String ingredient) {
    List<String> processedKeywords = [
      'modified', 'hydrogenated', 'processed', 'enriched', 'fortified',
      'artificial', 'natural flavor', 'flavoring', 'emulsifier', 'stabilizer'
    ];
    
    return processedKeywords.any((keyword) => ingredient.contains(keyword));
  }

  Map<String, dynamic> _classifyByDefaultFoodRules(String lowerIngredient, String originalName) {
    // Common harmful food ingredients
    List<String> typicalHarmfulIngredients = [
      'concentrate', 'syrup', 'added', 'artificial', 'modified',
      'hydrogenated', 'processed', 'enriched', 'fortified'
    ];
    
    // Common safe food ingredients
    List<String> typicalSafeIngredients = [
      'juice', 'puree', 'pulp', 'fruit', 'vegetable', 'grain',
      'water', 'stevia', 'monk fruit', 'vitamin', 'mineral'
    ];
    
    if (typicalHarmfulIngredients.any((keyword) => lowerIngredient.contains(keyword))) {
      return {
        "name": originalName,
        "category": "Moderate",
        "description": "Processed ingredient with potential health concerns",
        "source": "Food Ingredient Analysis"
      };
    }
    
    if (typicalSafeIngredients.any((keyword) => lowerIngredient.contains(keyword))) {
      return {
        "name": originalName,
        "category": "Safe",
        "description": "Natural ingredient with nutritional benefits",
        "source": "Food Ingredient Analysis"
      };
    }
    
    // Default to moderate for unknown ingredients
    return {
      "name": originalName,
      "category": "Moderate",
      "description": "Unknown ingredient - caution advised",
      "source": "Default Classification"
    };
  }

  // Share function implementation with share_plus
  void _shareResults() {
    String shareText = _buildShareText();
    Share.share(shareText, subject: 'Food Safety Analysis Results');
  }

  String _buildShareText() {
    StringBuffer buffer = StringBuffer();
    
    buffer.writeln('🍎 FOOD SAFETY ANALYSIS REPORT');
    buffer.writeln('==============================');
    buffer.writeln();
    
    if (productName.isNotEmpty) {
      buffer.writeln('Product: $productName');
    }
    if (brandName.isNotEmpty) {
      buffer.writeln('Brand: $brandName');
    }
    
    buffer.writeln();
    buffer.writeln('📊 SAFETY SUMMARY');
    buffer.writeln('-----------------');
    buffer.writeln('Overall Score: ${score.toStringAsFixed(1)}/10');
    buffer.writeln('Grade: ${_getScoreGrade()}');
    buffer.writeln('Total Ingredients Analyzed: $totalIngredients');
    buffer.writeln('✅ Safe: $safeCount');
    buffer.writeln('⚠️ Moderate: $moderateCount');
    buffer.writeln('❌ Harmful: $harmfulCount');
    buffer.writeln();
    
    buffer.writeln('🔍 INGREDIENT ANALYSIS');
    buffer.writeln('---------------------');
    
    for (var ingredient in analyzedIngredients) {
      String emoji = '';
      switch (ingredient['category'].toLowerCase()) {
        case 'safe':
          emoji = '✅';
          break;
        case 'moderate':
          emoji = '⚠️';
          break;
        case 'harmful':
          emoji = '❌';
          break;
      }
      
      buffer.writeln('$emoji ${ingredient['name']}');
      buffer.writeln('   Category: ${ingredient['category']}');
      buffer.writeln('   Description: ${ingredient['description']}');
      if (ingredient['source'] != null) {
        buffer.writeln('   Source: ${ingredient['source']}');
      }
      buffer.writeln();
    }
    
    buffer.writeln('💡 RECOMMENDATION');
    buffer.writeln('----------------');
    buffer.writeln(_getHealthRecommendation());
    buffer.writeln();
    buffer.writeln('Generated by Food Safety Scanner App');
    
    return buffer.toString();
  }

  String _getScoreGrade() {
    if (score >= 8) return 'A';
    if (score >= 6) return 'B';
    if (score >= 4) return 'C';
    if (score >= 2) return 'D';
    return 'F';
  }

  String _getHealthRecommendation() {
    if (score >= 8) return 'Excellent choice! This product is mostly natural with minimal additives.';
    if (score >= 6) return 'Good choice! Contains some processed ingredients but generally safe.';
    if (score >= 4) return 'Moderate choice. Consider limiting consumption due to some harmful ingredients.';
    if (score >= 2) return 'Poor choice. Contains multiple harmful ingredients - avoid regular consumption.';
    return 'Very poor choice. High in harmful chemicals - best to avoid.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Safety Analysis"),
        backgroundColor: _getAppBarColor(),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showDebugInfo,
          ),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.green[600]),
                  const SizedBox(height: 16),
                  Text("Analyzing food ingredients...", style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  Text("Detecting harmful chemicals and additives", 
                       style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            )
          : totalIngredients == 0
              ? _buildNoIngredientsFound()
              : _buildResults(),
    );
  }

  Color _getAppBarColor() {
    if (score >= 7) return Colors.green[600]!;
    if (score >= 4) return Colors.orange[600]!;
    return Colors.red[600]!;
  }

  Widget _buildNoIngredientsFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: Colors.orange),
            const SizedBox(height: 16),
            Text(
              "No Ingredients Detected",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "The image may not contain a clear ingredients list.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: Icon(Icons.camera_alt),
              label: Text("Try Again"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (productName.isNotEmpty || brandName.isNotEmpty) _buildProductCard(),
          if (productName.isNotEmpty || brandName.isNotEmpty) const SizedBox(height: 16),
          _buildScoreCard(),
          const SizedBox(height: 20),
          _buildFilterSummary(),
          const SizedBox(height: 20),
          _buildIngredientsCard(),
          const SizedBox(height: 20),
          if (dataMap.values.any((v) => v > 0)) _buildPieChart(),
          const SizedBox(height: 20),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildProductCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_grocery_store, color: Colors.blue[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  "Product Information",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (brandName.isNotEmpty) ...[
              Text(
                "Brand: $brandName",
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              "Product: $productName",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSummary() {
    int originalCount = extractedIngredients.length;
    int filteredCount = filteredIngredients.length;
    int removedCount = originalCount - filteredCount;
    
    return Card(
      elevation: 2,
      color: Colors.blue[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.filter_alt, color: Colors.blue[700], size: 20),
                const SizedBox(width: 8),
                Text(
                  "Ingredient Filtering Summary",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue[800]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              "Found $originalCount total ingredients, filtered out $removedCount unnecessary ones",
              style: TextStyle(color: Colors.blue[700]),
            ),
            Text(
              "Analyzing $filteredCount relevant ingredients for safety",
              style: TextStyle(color: Colors.blue[700]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreCard() {
    Color scoreColor = score >= 7 ? Colors.green : score >= 4 ? Colors.orange : Colors.red;
    String scoreGrade = score >= 8 ? 'A' : 
                       score >= 6 ? 'B' : 
                       score >= 4 ? 'C' : 
                       score >= 2 ? 'D' : 'F';
    
    String healthMessage = _getHealthMessage();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: scoreColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      scoreGrade,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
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
                        "Safety Score: ${score.toStringAsFixed(1)}/10",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getScoreMessage(),
                        style: TextStyle(fontSize: 16, color: scoreColor, fontWeight: FontWeight.bold),
                      ),
                      if (healthMessage.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          healthMessage,
                          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn("$totalIngredients", "Total", Colors.blue),
                _buildStatColumn("$harmfulCount", "Harmful", Colors.red),
                _buildStatColumn("$moderateCount", "Moderate", Colors.orange),
                _buildStatColumn("$safeCount", "Safe", Colors.green),
              ],
            ),
            if (harmfulCount > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning, color: Colors.red[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Contains $harmfulCount harmful ingredient${harmfulCount > 1 ? 's' : ''}",
                        style: TextStyle(
                          color: Colors.red[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Ingredients Analysis ($totalIngredients found)",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...analyzedIngredients.map((ingredient) => _buildIngredientItem(ingredient)),
          ],
        ),
      ),
    );
  }

  Widget _buildIngredientItem(Map<String, dynamic> ingredient) {
    Color categoryColor = _getCategoryColor(ingredient["category"]);
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.only(top: 4, right: 12),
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
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: categoryColor),
                      ),
                      child: Text(
                        ingredient["category"].toUpperCase(),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: categoryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  ingredient["description"],
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
                if (ingredient["source"] != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    "Source: ${ingredient["source"]}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Safety Distribution",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: pie_chart.PieChart(
                dataMap: dataMap,
                animationDuration: const Duration(milliseconds: 800),
                chartLegendSpacing: 32,
                chartRadius: MediaQuery.of(context).size.width / 2.5,
                colorList: colorList,
                chartType: pie_chart.ChartType.disc,
                legendOptions: const pie_chart.LegendOptions(
                  legendPosition: pie_chart.LegendPosition.right,
                  showLegends: true,
                  legendShape: BoxShape.circle,
                  legendTextStyle: TextStyle(fontSize: 14),
                ),
                chartValuesOptions: const pie_chart.ChartValuesOptions(
                  showChartValueBackground: true,
                  showChartValues: true,
                  showChartValuesInPercentage: true,
                  decimalPlaces: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt),
            label: const Text("Scan Another"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _shareResults,
            icon: const Icon(Icons.share),
            label: const Text("Share"),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatColumn(String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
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

  String _getHealthMessage() {
    if (harmfulCount >= 3) {
      return "High in harmful chemicals - avoid regular consumption";
    } else if (harmfulCount >= 1) {
      return "Contains harmful additives - consume occasionally";
    } else if (moderateCount >= 3) {
      return "Multiple processed ingredients - moderate consumption advised";
    }
    return "";
  }

  String _getScoreMessage() {
    if (score >= 8) return "Excellent - Mostly Natural";
    if (score >= 6) return "Good - Minimal Processing";
    if (score >= 4) return "Fair - Some Additives";
    if (score >= 2) return "Poor - Multiple Issues";
    return "Very Poor - Avoid Regular Use";
  }

  void _showDebugInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Debug Information"),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Raw OCR Text:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(_rawOcrText.isEmpty ? "No text extracted" : _rawOcrText),
              ),
              SizedBox(height: 16),
              Text("Product Information:", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text("Brand: ${brandName.isEmpty ? 'Not detected' : brandName}"),
              Text("Product: ${productName.isEmpty ? 'Not detected' : productName}"),
              SizedBox(height: 16),
              Text("Original Ingredients (${extractedIngredients.length}):", 
                   style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  border: Border.all(color: Colors.orange[200]!),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(extractedIngredients.isEmpty 
                    ? "None found" 
                    : extractedIngredients.map((ing) => "• $ing").join("\n")),
              ),
              SizedBox(height: 16),
              Text("Filtered Ingredients (${filteredIngredients.length}):", 
                   style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  border: Border.all(color: Colors.blue[200]!),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(filteredIngredients.isEmpty 
                    ? "None found" 
                    : filteredIngredients.map((ing) => "• $ing").join("\n")),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Close"),
          ),
        ],
      ),
    );
  }

  Future<bool> _testFirebaseConnection() async {
    try {
      await FirebaseFirestore.instance
          .collection('chemicals')
          .limit(1)
          .get()
          .timeout(Duration(seconds: 5));
      return true;
    } catch (e) {
      print("Firebase connection test failed: $e");
      return false;
    }
  }
}
