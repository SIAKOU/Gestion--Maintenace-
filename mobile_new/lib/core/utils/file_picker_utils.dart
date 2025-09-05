// lib/core/utils/file_picker_utils.dart

import 'dart:io';
import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mime/mime.dart';

/// Types de fichiers supportés
enum AppFileType {
  image,
  video,
  document,
  any,
}

/// Classe utilitaire pour la sélection de fichiers
class FilePickerUtils {
  /// Vérifie et demande les permissions nécessaires
  static Future<bool> requestPermissions() async {
    final status = await Permission.storage.status;
    
    if (!status.isGranted) {
      final result = await Permission.storage.request();
      return result.isGranted;
    }
    
    return true;
  }

  /// Ouvre le sélecteur de fichiers
  static Future<PlatformFile?> pickFile({
    AppFileType type = AppFileType.any,
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    try {
      // Vérifier les permissions
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Permission denied');
      }

      // Configurer le type de fichier
      final FileType fileType;
      final List<String>? extensions;

      switch (type) {
        case AppFileType.image:
          fileType = FileType.image;
          extensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
          break;
        case AppFileType.video:
          fileType = FileType.video;
          extensions = ['mp4', 'mov', 'avi', 'wmv', 'flv', 'mkv'];
          break;
        case AppFileType.document:
          fileType = FileType.custom;
          extensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'];
          break;
        case AppFileType.any:
          fileType = FileType.any;
          extensions = null;
          break;
      }

      // Ouvrir le sélecteur de fichiers
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowedExtensions: allowedExtensions ?? extensions,
        dialogTitle: dialogTitle,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files.first;
      }

      return null;
    } catch (e) {
      throw Exception('Failed to pick file: ${e.toString()}');
    }
  }

  /// Ouvre le sélecteur de fichiers multiples
  static Future<List<PlatformFile>> pickMultipleFiles({
    AppFileType type = AppFileType.any,
    List<String>? allowedExtensions,
    String? dialogTitle,
  }) async {
    try {
      // Vérifier les permissions
      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Permission denied');
      }

      // Configurer le type de fichier
      final FileType fileType;
      final List<String>? extensions;

      switch (type) {
        case AppFileType.image:
          fileType = FileType.image;
          extensions = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
          break;
        case AppFileType.video:
          fileType = FileType.video;
          extensions = ['mp4', 'mov', 'avi', 'wmv', 'flv', 'mkv'];
          break;
        case AppFileType.document:
          fileType = FileType.custom;
          extensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'];
          break;
        case AppFileType.any:
          fileType = FileType.any;
          extensions = null;
          break;
      }

      // Ouvrir le sélecteur de fichiers
      final FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: fileType,
        allowedExtensions: allowedExtensions ?? extensions,
        dialogTitle: dialogTitle,
        allowMultiple: true,
      );

      if (result != null && result.files.isNotEmpty) {
        return result.files;
      }

      return [];
    } catch (e) {
      throw Exception('Failed to pick files: ${e.toString()}');
    }
  }

  /// Obtient le type MIME d'un fichier
  static String getMimeType(String path) {
    final mimeType = lookupMimeType(path);
    return mimeType ?? 'application/octet-stream';
  }

  /// Vérifie si le fichier est une image
  static bool isImage(String path) {
    final mimeType = getMimeType(path);
    return mimeType.startsWith('image/');
  }

  /// Vérifie si le fichier est une vidéo
  static bool isVideo(String path) {
    final mimeType = getMimeType(path);
    return mimeType.startsWith('video/');
  }

  /// Vérifie si le fichier est un document
  static bool isDocument(String path) {
    final mimeType = getMimeType(path);
    return mimeType == 'application/pdf' ||
        mimeType == 'application/msword' ||
        mimeType == 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' ||
        mimeType == 'application/vnd.ms-excel' ||
        mimeType == 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ||
        mimeType == 'text/plain';
  }

  /// Obtient l'extension du fichier
  static String getFileExtension(String path) {
    return path.split('.').last.toLowerCase();
  }

  /// Formate la taille du fichier en format lisible
  static String formatFileSize(int bytes, {int decimals = 2}) {
    if (bytes <= 0) return '0 B';
    
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes) / log(1024)).floor();
    
    return '${(bytes / pow(1024, i)).toStringAsFixed(decimals)} ${suffixes[i]}';
  }

  /// Valide la taille du fichier
  static bool validateFileSize(PlatformFile file, {int maxSizeInBytes = 10485760}) {
    return file.size <= maxSizeInBytes;
  }

  /// Valide le type de fichier
  static bool validateFileType(PlatformFile file, List<String> allowedExtensions) {
    final extension = getFileExtension(file.name);
    return allowedExtensions.contains(extension.toLowerCase());
  }

  /// Lit le contenu d'un fichier texte
  static Future<String> readTextFile(PlatformFile file) async {
    try {
      final fileData = File(file.path!);
      return await fileData.readAsString();
    } catch (e) {
      throw Exception('Failed to read file: ${e.toString()}');
    }
  }

  /// Obtient le nom du fichier sans extension
  static String getFileNameWithoutExtension(String path) {
    final fileName = path.split('/').last;
    final dotIndex = fileName.lastIndexOf('.');
    
    if (dotIndex == -1) {
      return fileName;
    }
    
    return fileName.substring(0, dotIndex);
  }

  /// Sauvegarde un fichier dans le stockage local
  static Future<File> saveFileLocally(PlatformFile platformFile, String destinationPath) async {
    try {
      final file = File(destinationPath);
      final bytes = platformFile.bytes;
      
      if (bytes != null) {
        await file.writeAsBytes(bytes);
      } else if (platformFile.path != null) {
        final sourceFile = File(platformFile.path!);
        await sourceFile.copy(destinationPath);
      } else {
        throw Exception('No file data available');
      }
      
      return file;
    } catch (e) {
      throw Exception('Failed to save file: ${e.toString()}');
    }
  }
}

/// Extension pour PlatformFile
extension PlatformFileExtension on PlatformFile {
  /// Obtient le type MIME du fichier
  String get mimeType {
    return FilePickerUtils.getMimeType(name);
  }

  /// Vérifie si le fichier est une image
  bool get isImage {
    return FilePickerUtils.isImage(name);
  }

  /// Vérifie si le fichier est une vidéo
  bool get isVideo {
    return FilePickerUtils.isVideo(name);
  }

  /// Vérifie si le fichier est un document
  bool get isDocument {
    return FilePickerUtils.isDocument(name);
  }

  /// Obtient l'extension du fichier
  String get extension {
    return FilePickerUtils.getFileExtension(name);
  }

  /// Formate la taille du fichier
  String get formattedSize {
    return FilePickerUtils.formatFileSize(size);
  }
}
