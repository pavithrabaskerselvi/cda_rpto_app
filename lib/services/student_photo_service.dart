import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/file_picker_helper.dart';
import 'cloudinary_service.dart';

/// Result of a photo pick + upload attempt.
enum StudentPhotoResult { uploaded, cancelled, tooLarge, failed }

/// Handles a profile photo for a student or an instructor: pick an image,
/// upload it to Cloudinary, and save the URL on the Firestore document.
///
/// Defaults are for students (`students` collection, `photoUrl` field).
/// Instructors pass `collection: 'instructors', field: 'profileImageUrl'`.
///
/// The photo is written with a direct update of that one field, so it
/// never overwrites other fields, and other screens that save the record
/// (edit, bulk import) never touch the photo.
class StudentPhotoService {
  StudentPhotoService._(); // static-only class

  /// Largest photo accepted, in bytes (5 MB).
  static const int maxBytes = 5 * 1024 * 1024;

  static DocumentReference<Map<String, dynamic>> _doc(
      String collection, String id) =>
      FirebaseFirestore.instance.collection(collection).doc(id);

  /// Opens the image picker, uploads the chosen photo and saves its URL.
  static Future<StudentPhotoResult> pickAndUpload(
      String id, {
        String collection = 'students',
        String field = 'photoUrl',
        String folder = 'student_photos',
      }) async {
    final file = await FilePickerHelper.pickImage();
    if (file == null || file.bytes == null) {
      return StudentPhotoResult.cancelled;
    }
    if (file.size > maxBytes) return StudentPhotoResult.tooLarge;

    final url = await CloudinaryService.uploadDocument(
      file.bytes!,
      file.name,
      folder: folder,
    );
    if (url == null) return StudentPhotoResult.failed;

    try {
      await _doc(collection, id).update({
        field: url,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return StudentPhotoResult.uploaded;
    } catch (_) {
      return StudentPhotoResult.failed;
    }
  }

  /// Removes the photo link from the record (the image stays in
  /// Cloudinary, since deleting there needs a signed server call).
  static Future<bool> remove(
      String id, {
        String collection = 'students',
        String field = 'photoUrl',
      }) async {
    try {
      await _doc(collection, id).update({
        field: FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (_) {
      return false;
    }
  }
}