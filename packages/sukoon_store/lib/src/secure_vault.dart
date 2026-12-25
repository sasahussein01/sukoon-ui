// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// خزنة آمنة — guarded wrapper over flutter_secure_storage (Keychain /
// EncryptedSharedPreferences). For tokens and secrets only; ordinary
// data belongs in SukoonStore. Every call degrades to null/false on
// unsupported platforms instead of throwing.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// عقد الخزنة — injectable so tests use memory, devices use the plugin.
abstract interface class SukoonVaultBackend {
  Future<String?> read(String key);
  Future<bool> write(String key, String value);
  Future<bool> delete(String key);
  Future<bool> contains(String key);
}

/// Backend ذاكرة للاختبارات — NOT secure, never use for real secrets.
class SukoonMemoryVaultBackend implements SukoonVaultBackend {
  final Map<String, String> _data = <String, String>{};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<bool> write(String key, String value) async {
    _data[key] = value;
    return true;
  }

  @override
  Future<bool> delete(String key) async {
    _data.remove(key);
    return true;
  }

  @override
  Future<bool> contains(String key) async => _data.containsKey(key);
}

class _PluginVaultBackend implements SukoonVaultBackend {
  _PluginVaultBackend(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<bool> write(String key, String value) async {
    await _storage.write(key: key, value: value);
    return true;
  }

  @override
  Future<bool> delete(String key) async {
    await _storage.delete(key: key);
    return true;
  }

  @override
  Future<bool> contains(String key) => _storage.containsKey(key: key);
}

/// خزنة سكون الآمنة — tokens/secrets with calm failure semantics.
///
/// ```dart
/// final vault = SukoonSecureVault();
/// await vault.write('auth_token', token);
/// final token = await vault.read('auth_token'); // null when absent
/// ```
class SukoonSecureVault {
  SukoonSecureVault({SukoonVaultBackend? backend})
    : _backend =
          backend ??
          // Default options: AES-GCM + RSA-OAEP key wrapping on Android,
          // Keychain on iOS (flutter_secure_storage 11 defaults).
          _PluginVaultBackend(const FlutterSecureStorage());

  /// Memory vault for tests/previews — not secure.
  factory SukoonSecureVault.memory() =>
      SukoonSecureVault(backend: SukoonMemoryVaultBackend());

  final SukoonVaultBackend _backend;

  Future<String?> read(String key) async {
    try {
      return await _backend.read(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> write(String key, String value) async {
    try {
      return await _backend.write(key, value);
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(String key) async {
    try {
      return await _backend.delete(key);
    } catch (_) {
      return false;
    }
  }

  Future<bool> contains(String key) async {
    try {
      return await _backend.contains(key);
    } catch (_) {
      return false;
    }
  }
}
