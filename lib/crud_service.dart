import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';

class PickedImage{
  final File file;
  final String url;
  PickedImage({required this.file, required this.url});
}

class CrudService{
  final CollectionReference items =
  FirebaseFirestore.instance.collection('items');

  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'dxjxislll', 'flutter_nodes_preset',
    cache: false,
    );

  final ImagePicker _picker = ImagePicker();

  Future<PickedImage?> pickImageForAddItem() async{
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile == null) return null;

    final file = File(pickedFile.path);

    final response = await _cloudinary.uploadFile(
      CloudinaryFile.fromFile(
        file.path,
        resourceType: CloudinaryResourceType.Image
      )
    );
    return PickedImage(file: file, url: response.secureUrl);
  }


  //CREATE
    Future<void> addItemWithImage(String name, int quantity, String? imageUrl) async {
      await items.add(
        {
          'name': name,
          'quantity': quantity,
          'image_url': imageUrl,
          'isFavorite': false,
          'createdAt': Timestamp.now()
        }
      );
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

  Future <void> updateItemWithImage(String id, String name, int quantity, String? imageUrl) {
    return items.doc(id).update({
      'name': name,
      'quantity': quantity,
      'image_url': imageUrl
    });
  }

  //DELETE
  Future <void> deleteItem(String id) {
    return items.doc(id).delete();
  }
}
