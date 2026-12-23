import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subslife/features/settings/data/firebase_cloud_sync_service.dart';

import '../../../support/samples.dart';

class _FakeUser extends Fake implements User {
  @override
  String get uid => 'user-1';
}

class _FakeCredential extends Fake implements UserCredential {}

class _FakeAuth extends Fake implements FirebaseAuth {
  bool canSignIn = true;

  @override
  User? currentUser;

  @override
  Future<UserCredential> signInAnonymously() async {
    if (!canSignIn) throw Exception('圏外');
    currentUser = _FakeUser();
    return _FakeCredential();
  }
}

// ignore: subtype_of_sealed_class
class _FakeDocument extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _FakeDocument(this.path);

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _FakeCollection('$path/$collectionPath');
}

// ignore: subtype_of_sealed_class
class _FakeCollection extends Fake
    implements CollectionReference<Map<String, dynamic>> {
  _FakeCollection(this.path);

  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) =>
      _FakeDocument('${this.path}/$path');
}

class _FakeBatch extends Fake implements WriteBatch {
  final written = <String, Object?>{};
  bool isCommitted = false;

  @override
  void set<T>(DocumentReference<T> document, T data, [SetOptions? options]) {
    written[document.path] = data;
  }

  @override
  Future<void> commit() async => isCommitted = true;
}

class _FakeFirestore extends Fake implements FirebaseFirestore {
  final lastBatch = _FakeBatch();
  bool canChangeSettings = true;
  Settings? savedSettings;

  @override
  WriteBatch batch() => lastBatch;

  @override
  CollectionReference<Map<String, dynamic>> collection(String collectionPath) =>
      _FakeCollection(collectionPath);

  @override
  set settings(Settings settings) {
    if (!canChangeSettings) throw Exception('すでに使い始めている');
    savedSettings = settings;
  }
}

void main() {
  late _FakeAuth auth;
  late _FakeFirestore firestore;
  late FirebaseCloudSyncService service;

  setUp(() {
    auth = _FakeAuth();
    firestore = _FakeFirestore();
    service = FirebaseCloudSyncService(firestore: firestore, auth: auth);
  });

  test('利用者ごとの決まった場所へ、まとめて 1 回で送る', () async {
    await service.signIn();

    await service.upload(
      subscriptions: [subscription()],
      expenses: [expense(isSubscription: true)],
    );

    final written = firestore.lastBatch.written;
    expect(written.keys, [
      'users/user-1/subscriptions/sub-1',
      'users/user-1/expense_entries/exp-1',
    ]);
    expect(
      written['users/user-1/expense_entries/exp-1'],
      containsPair('isSubscription', 1),
    );
    expect(firestore.lastBatch.isCommitted, isTrue);
    expect(firestore.savedSettings?.persistenceEnabled, isTrue);
  });

  test('ログインしていなければ、送らずに例外を投げる', () async {
    expect(service.isSignedIn, isFalse);
    await expectLater(
      service.upload(subscriptions: [subscription()], expenses: []),
      throwsException,
    );
    expect(firestore.lastBatch.isCommitted, isFalse);
  });

  test('ログインの失敗は、理由を添えて投げる', () async {
    auth.canSignIn = false;
    await expectLater(service.signIn(), throwsException);
  });

  test('オフライン用の設定ができなくても、ログインは成功する', () async {
    firestore.canChangeSettings = false;
    await service.signIn();
    expect(service.isSignedIn, isTrue);
  });
}
