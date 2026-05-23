import 'package:mocktail/mocktail.dart';
import 'package:terrasense/features/devices/data/firestore_service.dart';
import 'package:terrasense/features/devices/data/storage_service.dart';

class MockStorageService extends Mock implements StorageService {}

class MockFirestoreService extends Mock implements FirestoreService {}
