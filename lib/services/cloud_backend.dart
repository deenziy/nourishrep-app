import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'json_storage.dart';

// Stores each key as a document in users/{uid}/data/{key}.
// Note: one Firestore document holds at most 1 MB.
class CloudBackend implements StorageBackend {
  final CollectionReference<Map<String, dynamic>> _collection;
  final Map<String, Object?> _cache;

  CloudBackend._(this._collection, this._cache);

  // Loads everything first, so a failed load can never overwrite cloud data
  // with empty lists.
  static Future<CloudBackend> open(String uid) async {
    final collection = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('data');

    QuerySnapshot<Map<String, dynamic>> snapshot;
    try {
      snapshot = await collection
          .get(const GetOptions(source: Source.server))
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // Offline: only trust the cache when it actually has data.
      snapshot = await collection.get(const GetOptions(source: Source.cache));
      if (snapshot.docs.isEmpty) rethrow;
    }

    return CloudBackend._(collection, {
      for (final doc in snapshot.docs) doc.id: doc.data()['value'],
    });
  }

  @override
  Future<Object?> read(String key) async {
    final value = _cache[key];

    return value == null ? null : jsonDecode(jsonEncode(value));
  }

  @override
  Future<void> write(String key, Object? value) async {
    _cache[key] = value;
    final doc = _collection.doc(key);

    // Not awaited: offline, this only completes once the server is reached.
    unawaited(
      (value == null ? doc.delete() : doc.set({'value': value})).catchError(
        (Object error) => debugPrint('Cloud save failed ($key): $error'),
      ),
    );
  }
}
