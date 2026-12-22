import 'dart:math';

import 'package:crypto/crypto.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/services/storage_service.dart';
import '../models/models.dart';

class AuthRepository {
  AuthRepository(this._storage);
  final StorageService _storage;

  List<UserModel> users() =>
      _storage.readList(StorageKeys.users).map(UserModel.fromJson).toList();

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (users().any((u) => u.email.toLowerCase() == normalized)) {
      throw Exception('Email sudah digunakan');
    }
    final salt = List.generate(
      16,
      (_) => Random.secure().nextInt(256),
    ).join('-');
    final hash = sha256.convert('$salt$password'.codeUnits).toString();
    final newUsers = users()
      ..add(
        UserModel(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: name.trim(),
          email: normalized,
          passwordHash: hash,
          salt: salt,
        ),
      );
    await _storage.writeList(
      StorageKeys.users,
      newUsers.map((u) => u.toJson()).toList(),
    );
  }

  UserModel? login(String email, String password) {
    final normalized = email.trim().toLowerCase();
    try {
      final user = users().firstWhere(
        (u) => u.email.toLowerCase() == normalized,
      );
      final hash = sha256.convert('${user.salt}$password'.codeUnits).toString();
      return hash == user.passwordHash ? user : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> setCurrentUser(UserModel? user) async {
    if (user == null) {
      await _storage.remove(StorageKeys.currentUser);
    } else {
      await _storage.write(StorageKeys.currentUser, user.toJson());
    }
  }

  UserModel? currentUser() {
    final value = _storage.read<Map>(StorageKeys.currentUser);
    return value == null
        ? null
        : UserModel.fromJson(Map<String, dynamic>.from(value));
  }
}

class ProductRepository {
  ProductRepository(this._storage);
  final StorageService _storage;
  List<ProductModel> all() => _storage
      .readList(StorageKeys.products)
      .map(ProductModel.fromJson)
      .toList();
  Future<void> save(ProductModel product) async {
    final items = all();
    final index = items.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      items[index] = product;
    } else {
      items.add(product);
    }
    await _storage.writeList(
      StorageKeys.products,
      items.map((p) => p.toJson()).toList(),
    );
  }

  Future<void> delete(String id) async {
    final items = all()..removeWhere((p) => p.id == id);
    await _storage.writeList(
      StorageKeys.products,
      items.map((p) => p.toJson()).toList(),
    );
  }
}

class CategoryRepository {
  CategoryRepository(this._storage);
  final StorageService _storage;
  List<CategoryModel> all() => _storage
      .readList(StorageKeys.categories)
      .map(CategoryModel.fromJson)
      .toList();
  Future<void> save(CategoryModel category) async {
    final items = all();
    final index = items.indexWhere((c) => c.id == category.id);
    if (index >= 0) {
      items[index] = category;
    } else {
      items.add(category);
    }
    await _storage.writeList(
      StorageKeys.categories,
      items.map((c) => c.toJson()).toList(),
    );
  }

  Future<void> delete(String id) async {
    final items = all()..removeWhere((c) => c.id == id);
    await _storage.writeList(
      StorageKeys.categories,
      items.map((c) => c.toJson()).toList(),
    );
  }
}

class TransactionRepository {
  TransactionRepository(this._storage);
  final StorageService _storage;
  List<TransactionModel> all() => _storage
      .readList(StorageKeys.transactions)
      .map(TransactionModel.fromJson)
      .toList();
  Future<void> add(TransactionModel transaction) async {
    final items = all()..insert(0, transaction);
    await _storage.writeList(
      StorageKeys.transactions,
      items.map((t) => t.toJson()).toList(),
    );
  }
}
