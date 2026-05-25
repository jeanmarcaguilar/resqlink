import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Upload Image
  Future<String> uploadImage({
    required File imageFile,
    required String path,
    required String fileName,
  }) async {
    try {
      final ref = _storage.ref().child('$path/$fileName');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Upload Multiple Images
  Future<List<String>> uploadImages({
    required List<File> imageFiles,
    required String path,
  }) async {
    try {
      final downloadUrls = <String>[];
      for (int i = 0; i < imageFiles.length; i++) {
        final url = await uploadImage(
          imageFile: imageFiles[i],
          path: path,
          fileName: '${DateTime.now().millisecondsSinceEpoch}_$i',
        );
        downloadUrls.add(url);
      }
      return downloadUrls;
    } catch (e) {
      throw Exception('Failed to upload images: $e');
    }
  }

  // Delete File
  Future<void> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  // Delete Multiple Files
  Future<void> deleteFiles(List<String> fileUrls) async {
    try {
      for (final url in fileUrls) {
        await deleteFile(url);
      }
    } catch (e) {
      throw Exception('Failed to delete files: $e');
    }
  }

  // Get File Download URL
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to get download URL: $e');
    }
  }
}
