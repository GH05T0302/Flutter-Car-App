import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:ggt_assignment/core/supabase.dart';

/// Where a receipt lives in the private bucket; storage rules only allow the owner's folder.
String receiptPath(String uid, String entryId) => '$uid/$entryId.jpg';

/// Photos in a private bucket: receipts by default, renewal certificates in "documents".
class ReceiptStore {
  final String bucket;
  ReceiptStore([this.bucket = 'receipts']);
  StorageFileApi get _bucket => db.storage.from(bucket);
  String get _uid => db.auth.currentUser!.id;

  /// Camera or gallery, shrunk to about 1600 px JPEG. Null if the user backs out.
  static Future<XFile?> pick(ImageSource source) =>
      ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600, imageQuality: 80);

  Future<String> upload(String entryId, XFile photo) async {
    final path = receiptPath(_uid, entryId);
    await _bucket.uploadBinary(path, await photo.readAsBytes(),
        fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
    return path;
  }

  Future<String> signedUrl(String path) => _bucket.createSignedUrl(path, 3600);

  Future<void> delete(String path) => _bucket.remove([path]);

  /// Every photo of the signed-in user in this bucket (used before deleting the account).
  Future<void> deleteAllMine() async {
    while (true) {
      final files = await _bucket.list(path: _uid, searchOptions: const SearchOptions(limit: 100));
      if (files.isEmpty) return;
      final gone = await _bucket.remove([for (final f in files) '$_uid/${f.name}']);
      if (gone.isEmpty) return; // nothing removable: stop rather than loop forever
    }
  }
}
