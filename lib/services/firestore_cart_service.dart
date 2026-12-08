import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/plant_product.dart';
import '../utils/number_parsers.dart';

class FirestoreCartService {
  static CollectionReference<Map<String, dynamic>>? get collection {
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance.collection('nasagh_cart');
  }

  // READ: live Firestore stream.
  static Stream<QuerySnapshot<Map<String, dynamic>>>? watch() =>
      collection?.orderBy('createdAt').snapshots();

  // CREATE: add a catalog plant or increase the existing quantity.
  static Future<void> addPlant(PlantProduct plant, int quantity) async {
    final cart = collection;
    if (cart == null) throw StateError('Firebase is not configured');
    final existing = await cart.where('plantId', isEqualTo: plant.id).limit(1).get();
    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      await doc.reference.update({'quantity': parseInt(doc.data()['quantity']) + quantity});
    } else {
      await cart.add({
        'plantId': plant.id, 'name': plant.nameEn, 'nameAr': plant.nameAr,
        'price': plant.price, 'quantity': quantity,
        'careNote': '${plant.sunlightEn} • ${plant.wateringEn}',
        'careNoteAr': '${plant.sunlightAr} • ${plant.wateringAr}',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  static Future<void> addCustom(String name, double price, int quantity, String note) async {
    final cart = collection;
    if (cart == null) throw StateError('Firebase is not configured');
    await cart.add({
      'name': name, 'nameAr': name, 'price': price, 'quantity': quantity,
      'careNote': note, 'careNoteAr': note, 'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // UPDATE and DELETE.
  static Future<void> update(DocumentSnapshot<Map<String, dynamic>> doc, Map<String, dynamic> data) => doc.reference.update(data);
  static Future<void> delete(DocumentSnapshot<Map<String, dynamic>> doc) => doc.reference.delete();

  static Future<void> changeQuantity(DocumentSnapshot<Map<String, dynamic>> doc, int quantity) async {
    if (quantity < 1) {
      await delete(doc);
    } else {
      await update(doc, {'quantity': quantity});
    }
  }

  static Future<void> clearPurchased(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
