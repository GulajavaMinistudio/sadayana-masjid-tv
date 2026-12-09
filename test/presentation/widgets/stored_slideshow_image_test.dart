import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/stored_slideshow_image.dart';

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

void main() {
  final validPngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  late MockSlideshowFileStorageService mockStorage;

  setUp(() {
    mockStorage = MockSlideshowFileStorageService();
  });

  Widget buildTestable({
    required String storedPath,
    WidgetBuilder? loadingBuilder,
  }) {
    return RepositoryProvider<SlideshowFileStorageService>.value(
      value: mockStorage,
      child: MaterialApp(
        home: Scaffold(
          body: StoredSlideshowImage(
            storedPath: storedPath,
            fit: BoxFit.scaleDown,
            loadingBuilder: loadingBuilder,
            errorBuilder: (_) => const Icon(Icons.broken_image_outlined),
          ),
        ),
      ),
    );
  }

  testWidgets('renders loading placeholder while readImageBytes is pending', (
    tester,
  ) async {
    final completer = Completer<Uint8List?>();
    when(
      () => mockStorage.readImageBytes('/slot/1.png'),
    ).thenAnswer((_) => completer.future);

    await tester.pumpWidget(
      buildTestable(
        storedPath: '/slot/1.png',
        loadingBuilder: (_) => const Text('Memuat...'),
      ),
    );

    expect(find.text('Memuat...'), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    completer.complete(validPngBytes);
    await tester.pumpAndSettle();
  });

  testWidgets('renders Image.memory with gaplessPlayback when bytes resolve', (
    tester,
  ) async {
    when(
      () => mockStorage.readImageBytes('web_blob://slot1.png'),
    ).thenAnswer((_) async => validPngBytes);

    await tester.pumpWidget(buildTestable(storedPath: 'web_blob://slot1.png'));
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<MemoryImage>());
    expect(image.gaplessPlayback, isTrue);
    expect(image.fit, equals(BoxFit.scaleDown));
    expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
  });

  testWidgets(
    'renders errorBuilder when readImageBytes returns null or throws',
    (tester) async {
      when(
        () => mockStorage.readImageBytes('/missing.png'),
      ).thenAnswer((_) async => null);

      await tester.pumpWidget(buildTestable(storedPath: '/missing.png'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);

      when(
        () => mockStorage.readImageBytes('/error.png'),
      ).thenAnswer((_) async => throw Exception('read failed'));

      await tester.pumpWidget(buildTestable(storedPath: '/error.png'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    },
  );

  testWidgets('re-fetches bytes only when storedPath changes', (tester) async {
    when(
      () => mockStorage.readImageBytes(any()),
    ).thenAnswer((_) async => validPngBytes);

    await tester.pumpWidget(buildTestable(storedPath: 'web_blob://a.png'));
    await tester.pumpAndSettle();

    // Same storedPath rebuild should not trigger duplicate read
    await tester.pumpWidget(buildTestable(storedPath: 'web_blob://a.png'));
    await tester.pumpAndSettle();
    verify(() => mockStorage.readImageBytes('web_blob://a.png')).called(1);

    // Different storedPath triggers fresh read
    await tester.pumpWidget(buildTestable(storedPath: 'web_blob://b.png'));
    await tester.pumpAndSettle();
    verify(() => mockStorage.readImageBytes('web_blob://b.png')).called(1);
  });
}
