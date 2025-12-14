import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// ------------------------------------------------------------
///  МОДЕЛЬ ОДНІЄЇ КОЛЕКЦІЇ
/// ------------------------------------------------------------
class CollectionBoard {
  String name;

 
  List<String> imagePaths;

  
  
  List<List<String>> labels;

  CollectionBoard({
    required this.name,
    required this.imagePaths,
    required this.labels,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'imagePaths': imagePaths,
        'labels': labels,
      };

  static CollectionBoard fromJson(Map<String, dynamic> json) {
    return CollectionBoard(
      name: json['name'],
      imagePaths: List<String>.from(json['imagePaths'] ?? []),
      labels: (json['labels'] as List?)
              ?.map((e) => List<String>.from(e))
              .toList() ??
          [], 
    );
  }
}

/// ------------------------------------------------------------
///  СЕРВІС КОЛЕКЦІЙ
/// ------------------------------------------------------------
class CollectionsService {
  static const String _storageKey = 'saved_boards';

  /// Головний список колекцій
  static List<CollectionBoard> boards = [];

  /// ---------------------- LOAD ----------------------
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    if (raw == null) {
      boards = [];
      return;
    }

    final decoded = jsonDecode(raw) as List;
    boards = decoded.map((e) => CollectionBoard.fromJson(e)).toList();
  }

  /// ---------------------- SAVE ----------------------
  static Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw =
        jsonEncode(boards.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, raw);
  }

  /// ---------------------- CREATE NEW BOARD ----------------------
  static Future<void> createBoard(String name) async {
    boards.add(CollectionBoard(name: name, imagePaths: [], labels: []));
    await save();
  }

  /// ---------------------- ADD IMAGE + LABELS ----------------------
  ///
  /// [index]
  /// [image]
  /// [detectedLabels]
  ///
  static Future<void> addImageToBoard(
      int index, File image, List<String> detectedLabels) async {
    if (index < 0 || index >= boards.length) return;

    
    final dir = await getApplicationDocumentsDirectory();
    final newPath =
        '${dir.path}/board_${DateTime.now().millisecondsSinceEpoch}.png';

    final newFile = await image.copy(newPath);

    
    boards[index].imagePaths.add(newFile.path);

    
    boards[index].labels.add(detectedLabels);

    await save();
  }

  /// ---------------------- DELETE PHOTO ----------------------
  static Future<void> deletePhoto(int boardIndex, int photoIndex) async {
    if (boardIndex < 0 || boardIndex >= boards.length) return;

    final board = boards[boardIndex];
    if (photoIndex < 0 || photoIndex >= board.imagePaths.length) return;

    board.imagePaths.removeAt(photoIndex);
    board.labels.removeAt(photoIndex);

    await save();
  }

  /// ---------------------- DELETE BOARD ----------------------
  static Future<void> deleteBoard(int index) async {
    if (index < 0 || index >= boards.length) return;
    boards.removeAt(index);
    await save();
  }
}
