import 'dart:convert';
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

  UserModel? biometricUser() =>
      users().where((user) => user.biometricEnabled).firstOrNull;

  Future<void> setBiometric(
    UserModel user,
    String password,
    bool enabled,
  ) async {
    if (login(user.email, password)?.id != user.id) {
      throw StateError('Kata sandi salah.');
    }
    await _storage.writeList(StorageKeys.users, [
      for (final account in users())
        if (account.id == user.id || (enabled && account.biometricEnabled))
          {
            ...account.toJson(),
            'biometricEnabled': enabled && account.id == user.id,
          }
        else
          account.toJson(),
    ]);
  }

  Future<String> createRecoveryCode(UserModel user, String password) async {
    if (login(user.email, password)?.id != user.id) {
      throw StateError('Kata sandi salah.');
    }
    final random = Random.secure();
    final code = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join().toUpperCase();
    await _storage.writeList(StorageKeys.users, [
      for (final account in users())
        if (account.id == user.id)
          {...account.toJson(), 'recoveryHash': _recoveryHash(code)}
        else
          account.toJson(),
    ]);
    return [
      for (var i = 0; i < code.length; i += 8) code.substring(i, i + 8),
    ].join('-');
  }

  static String _recoveryHash(String code) =>
      sha256.convert(utf8.encode(code)).toString();

  Future<bool> resetPassword(String email, String code, String password) async {
    if (password.length < 8) throw StateError('Kata sandi minimal 8 karakter.');
    final normalized = email.trim().toLowerCase();
    final key = code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    if (!RegExp(r'^[0-9A-F]{32}$').hasMatch(key)) return false;
    final accounts = users();
    final index = accounts.indexWhere((user) => user.email == normalized);
    if (index < 0 || accounts[index].recoveryHash != _recoveryHash(key))
      return false;
    final account = accounts[index];
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256)).join('-');
    accounts[index] = UserModel(
      id: account.id,
      name: account.name,
      email: account.email,
      salt: salt,
      passwordHash: sha256.convert('$salt$password'.codeUnits).toString(),
    );
    final wasSignedIn = currentUser()?.id == account.id;
    await _storage.writeList(
      StorageKeys.users,
      accounts.map((user) => user.toJson()).toList(),
    );
    if (wasSignedIn) await setCurrentUser(null);
    return true;
  }

  Future<void> setCurrentUser(UserModel? user) async {
    if (user == null) {
      await _storage.remove(StorageKeys.currentUser);
    } else {
      await _storage.write(StorageKeys.currentUser, {
        'id': user.id,
        'passwordHash': user.passwordHash,
      });
    }
  }

  UserModel? currentUser() {
    final value = _storage.read<Map>(StorageKeys.currentUser);
    if (value == null) return null;
    return users()
        .where(
          (user) =>
              user.id == value['id'] &&
              user.passwordHash == value['passwordHash'],
        )
        .firstOrNull;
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
    await saveAll(items);
  }

  Future<void> saveAll(Iterable<ProductModel> items) => _storage.writeList(
    StorageKeys.products,
    items.map((p) => p.toJson()).toList(),
  );

  Future<void> delete(String id) => saveAll(all().where((p) => p.id != id));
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
