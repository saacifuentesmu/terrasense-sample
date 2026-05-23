import 'package:mocktail/mocktail.dart';
import 'package:terrasense/core/backend/ports/data_store.dart';
import 'package:terrasense/core/backend/ports/file_store.dart';

class MockFileStore extends Mock implements FileStore {}

class MockDataStore extends Mock implements DataStore {}
