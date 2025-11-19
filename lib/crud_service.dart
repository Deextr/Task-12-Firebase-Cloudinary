
import 'package:cloud_firestore/cloud_firestore.dart';

class CrudService {
  final CollectionReference items =
  FirebaseFirestore.instance.collection('items');

  Future <void> addItem(String name, int quantity) {


    //CREATE
    return items.add({
      'name': name,
      'quantity': quantity,
      'isFavorite': false,
      'createdAt': Timestamp.now(),
    });
  }

  //READ
  Stream<List<QueryDocumentSnapshot>> getItems({bool? favoriteOnly}) {
    return items.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      if (favoriteOnly == true) {
        return snapshot.docs.where((doc) => doc['isFavorite'] == true).toList();
      }
      return snapshot.docs;
    });
  }

  Future<void> initializeMissingFavoriteFields() async {
    final snapshot = await items.get();
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>?;
      if (data != null && !data.containsKey('isFavorite')) {
        await items.doc(doc.id).update({'isFavorite': false});
      }
    }
  }

  // Toggle favorite status
  Future<void> toggleFavorite(String id, bool isFavorite) {
    return items.doc(id).update({
      'isFavorite': !isFavorite,
    });
  }

  //UPDATE
  Future <void> updateItem(String id, String name, int quantity) {
    return items.doc(id).update({
      'name': name,
      'quantity': quantity
    });
  }


  //DELETE
  Future <void> deleteItem(String id) {
    return items.doc(id).delete();
  }
}