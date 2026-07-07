import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- Models ---

class DirectorySubcategory {
  final String id;
  final String name;

  const DirectorySubcategory({
    required this.id,
    required this.name,
  });

  factory DirectorySubcategory.fromMap(Map<String, dynamic> map) {
    return DirectorySubcategory(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
    };
  }

  DirectorySubcategory copyWith({
    String? id,
    String? name,
  }) {
    return DirectorySubcategory(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }
}

class DirectoryCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final List<DirectorySubcategory> subcategories;

  const DirectoryCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.subcategories = const [],
  });

  factory DirectoryCategory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final subList = data['subcategories'] as List<dynamic>? ?? [];
    
    return DirectoryCategory(
      id: doc.id,
      name: data['name'] ?? '',
      // Hacky icon reconstruction, fallback to category
      icon: Icons.category, 
      color: Colors.blue, // Same for color
      subcategories: subList.map((e) => DirectorySubcategory.fromMap(Map<String,dynamic>.from(e))).toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'subcategories': subcategories.map((e) => e.toMap()).toList(),
    };
  }

  DirectoryCategory copyWith({
    String? id,
    String? name,
    IconData? icon,
    Color? color,
    List<DirectorySubcategory>? subcategories,
  }) {
    return DirectoryCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      subcategories: subcategories ?? this.subcategories,
    );
  }
}

class DirectoryListing {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String description;
  final String categoryId;
  final String? subcategoryId;
  final String? phone;
  final String? website;
  final bool canDM;

  const DirectoryListing({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.description,
    required this.categoryId,
    this.subcategoryId,
    this.phone,
    this.website,
    this.canDM = false,
  });

  factory DirectoryListing.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return DirectoryListing(
      id: doc.id,
      name: data['name'] ?? '',
      address: data['address'] ?? '',
      lat: (data['lat'] ?? 0.0).toDouble(),
      lng: (data['lng'] ?? 0.0).toDouble(),
      description: data['description'] ?? '',
      categoryId: data['categoryId'] ?? '',
      subcategoryId: data['subcategoryId'],
      phone: data['phone'],
      website: data['website'],
      canDM: data['canDM'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'address': address,
      'lat': lat,
      'lng': lng,
      'description': description,
      'categoryId': categoryId,
      if (subcategoryId != null) 'subcategoryId': subcategoryId,
      if (phone != null) 'phone': phone,
      if (website != null) 'website': website,
      'canDM': canDM,
    };
  }
}

// --- Providers ---

// Stream provider for categories
final directoryCategoriesProvider = StreamProvider<List<DirectoryCategory>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore.collection('directory_categories').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => DirectoryCategory.fromFirestore(doc)).toList();
  });
});

// Stream provider for all listings
final directoryListingsProvider = StreamProvider<List<DirectoryListing>>((ref) {
  final firestore = FirebaseFirestore.instance;
  return firestore.collection('directory_listings').snapshots().map((snapshot) {
    return snapshot.docs.map((doc) => DirectoryListing.fromFirestore(doc)).toList();
  });
});

// For UI compatibility, we will reconstruct a DirectoryState that resembles the old one
class DirectoryState {
  final List<DirectoryCategory> categories;
  final List<DirectoryListing> listings;

  const DirectoryState({
    required this.categories,
    required this.listings,
  });

  List<DirectoryCategory> getCategories() => categories;

  DirectoryCategory? getCategory(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<DirectoryListing> getListings(String categoryId, {String? subcategoryId}) {
    return listings.where((l) {
      if (l.categoryId != categoryId) return false;
      if (subcategoryId != null && l.subcategoryId != subcategoryId) return false;
      return true;
    }).toList();
  }

  List<DirectoryListing> getAllListings() => listings;
}

// Keep the same provider name so existing UI code works without changes
final directoryProvider = Provider<DirectoryState>((ref) {
  final categories = ref.watch(directoryCategoriesProvider).value ?? [];
  final listings = ref.watch(directoryListingsProvider).value ?? [];
  return DirectoryState(categories: categories, listings: listings);
});
