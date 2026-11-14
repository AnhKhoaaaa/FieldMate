import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../data/field_profile.dart';
import '../firebase_options.dart';
import 'services.dart';

/// Uploads the field file (boundary, farmer-reported part) to Cloud Firestore for the pipeline to read
/// (docs/kien-truc.md, §6). Each device signs in anonymously and writes exactly one document
/// `fields/<device id>`; rules in `firestore.rules` let only that device write, and no app read.
/// Offline, Firestore keeps the write on device and sends it when back online.
///
/// The field id is the device id: the pipeline writes indices files to `fields/<device id>/` on Hosting (pipeline/ingest/firestore_fields.py).
class FirestoreFieldUploader implements FieldUploader {
  FirestoreFieldUploader({required this.guessedCrop});

  /// Crop the satellite guessed during setup (to fill `crop_confirmed`).
  final Future<String?> Function() guessedCrop;

  static const collection = 'fields';

  @override
  Future<String?> upload(FieldProfile profile) async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final auth = FirebaseAuth.instance;
    final uid = auth.currentUser?.uid ?? (await auth.signInAnonymously()).user!.uid;
    await FirebaseFirestore.instance.collection(collection).doc(uid).set({
      ...fieldDocument(profile, fieldId: uid, guessedCrop: await guessedCrop(), ownerUid: uid),
      'updated_at': FieldValue.serverTimestamp(),
    });
    return uid;
  }
}

/// Field document written to Firestore: the contract field file plus the document's server id.
Map<String, Object?> fieldDocument(FieldProfile p, {required String fieldId, String? guessedCrop, required String ownerUid}) => {
  ...fieldContractJson(p, fieldId: fieldId, guessedCrop: guessedCrop),
  'owner_uid': ownerUid,
};
