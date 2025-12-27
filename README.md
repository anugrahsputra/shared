# Shared Package

A reusable, opinionated Flutter package providing core infrastructure, data layer abstractions, and utilities for Flutter applications. This package is designed to enforce a "Safety First" philosophy, ensuring predictable, secure, and maintainable code across projects.

## Features

This package provides a robust foundation for building Flutter apps:

*   **Networking**: Pre-configured `Dio` client with smart caching (Hive), certificate pinning, and resiliency (retries).
*   **Storage**: Encrypted local storage using `flutter_secure_storage` and `EncryptedSharedPreferences`/Keychain.
*   **Architecture**: Clean Architecture abstractions (`Data` vs `Domain` layers), `Either` type error handling, and `safeCall` wrappers.
*   **Performance**: JSON parsing offloaded to background isolates.
*   **Utilities**: Logging, Navigation helpers, and dependency injection setup.

## Installation

This package can be consumed locally within a monorepo (using Melos) or remotely via Git.

### 1. Local Usage (Melos / Monorepo)

If you are working within a monorepo managed by **Melos**, add this package to your `pubspec.yaml` using a path dependency.

In your consumer app's `pubspec.yaml`:

```yaml
dependencies:
  shared:
    path: ../shared # Adjust path relative to your app
```

**Using Melos:**
Ensure your `melos.yaml` in the workspace root includes this package pattern:

```yaml
packages:
  - apps/**
  - packages/** # Assuming shared is inside a packages/ directory
```

Then run the bootstrap command to link dependencies:
```bash
melos bootstrap
```

### 2. Remote Usage (Git)

To use this package from a separate repository, reference it via Git in your `pubspec.yaml`:

```yaml
dependencies:
  shared:
    git:
      url: git@github.com:your-username/your-repo.git
      path: packages/shared # If the package is in a subdirectory
      ref: main # or a specific tag/commit hash
```

## Setup & Initialization

Before using any features, you must initialize the package's Dependency Injection (DI) module. This registers the `NetworkClient`, `LocalStorageManager`, and other core services with `GetIt`.

Call `init()` in your application's entry point (e.g., `main.dart`):

```dart
import 'package:flutter/material.dart';
import 'package:shared/di.dart' as shared_di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize shared module dependencies
  await shared_di.init();

  runApp(const MyApp());
}
```

## Usage Guide

### Networking (`NetworkClient`)

Use the `NetworkClient` for all HTTP requests. It handles caching, retries, and security automatically.

```dart
import 'package:shared/shared.dart';

class UserRepository {
  final NetworkClient _client;

  UserRepository(this._client);

  Future<Either<Failure, User>> getUser(String id) async {
    // safeCall catches exceptions and converts them to Failures
    return safeCall(() async {
      final response = await _client.get('/users/$id');
      // Parsing is handled automatically if you use the isolate parser helper
      return User.fromJson(response.data);
    });
  }
}
```

### Secure Storage (`LocalStorageManager`)

Store sensitive data like tokens securely.

```dart
import 'package:shared/shared.dart';

final storage = getIt<LocalStorageManager>();

// Write
await storage.write(key: 'auth_token', value: 'secret_token');

// Read
final token = await storage.read(key: 'auth_token');

// Delete
await storage.delete(key: 'auth_token');
```

### Error Handling

The package uses `dartz`'s `Either<Failure, T>` type. Always handle both success and failure cases.

```dart
final result = await repository.getData();

result.fold(
  (failure) {
    // Handle error (e.g., show dialog)
    print('Error: ${failure.message}');
  },
  (data) {
    // Handle success
    print('Data: $data');
  },
);
```

## Architecture

*   **`lib/data`**: Implementation details (Dio, Storage, DTOs).
*   **`lib/domain`**: Interfaces, Failures, Entities.
*   **`lib/utils`**: Helper classes (Logger, Debouncer).
*   **`lib/di.dart`**: Dependency Injection setup.

---
*Generated for the Shared Package.*