import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';
import 'package:miqotul_khoir_tv/presentation/pages/slideshow_preview_page.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/stored_slideshow_image.dart';

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

/// Widget tests untuk [SlideshowPreviewPage].
///
/// Ref: TASK-054 (Phase 8 — Slideshow Pengumuman)
void main() {
  final validPngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  late MockSlideshowFileStorageService mockStorage;

  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    mockStorage = MockSlideshowFileStorageService();
    when(() => mockStorage.readImageBytes(any())).thenAnswer((_) async => null);
  });

  const kImage = SlideshowImage(
    slotIndex: 2,
    fileName: 'slide_slot_2_1000.jpg',
    storedPath: '/non/existent/slide.jpg', // null bytes → errorBuilder
    mimeType: 'image/jpeg',
    width: 1280,
    height: 720,
    fileSizeBytes: 80000,
  );

  Widget buildTestWidget({SlideshowImage image = kImage}) {
    return RepositoryProvider<SlideshowFileStorageService>.value(
      value: mockStorage,
      child: ScreenUtilInit(
        designSize: const Size(1920, 1080),
        builder: (_, _) =>
            MaterialApp(home: SlideshowPreviewPage(image: image)),
      ),
    );
  }

  group('SlideshowPreviewPage', () {
    testWidgets('kanvas SizedBox 1280×720 ditemukan di widget tree', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final sizedBoxes = tester
          .widgetList<SizedBox>(find.byType(SizedBox))
          .where((b) => b.width == 1280 && b.height == 720);
      expect(sizedBoxes, isNotEmpty);
    });

    testWidgets(
      'StoredSlideshowImage me-resolve ke Image.memory saat bytes tersedia',
      (tester) async {
        when(
          () => mockStorage.readImageBytes(any()),
        ).thenAnswer((_) async => Uint8List.fromList(validPngBytes));

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(StoredSlideshowImage), findsOneWidget);
        final image = tester.widget<Image>(
          find.descendant(
            of: find.byType(StoredSlideshowImage),
            matching: find.byType(Image),
          ),
        );
        expect(image.image, isA<MemoryImage>());
        expect(find.byIcon(Icons.broken_image_outlined), findsNothing);
      },
    );

    testWidgets(
      'errorBuilder (broken_image_outlined) muncul saat readImageBytes mengembalikan null',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        expect(find.byType(StoredSlideshowImage), findsOneWidget);
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
        expect(find.text('File gambar tidak ditemukan'), findsOneWidget);
      },
    );

    testWidgets('header menampilkan label slot "Pratinjau · Slot 2"', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Pratinjau · Slot 2'), findsOneWidget);
    });

    testWidgets('header menampilkan nama file gambar', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('slide_slot_2_1000.jpg'), findsOneWidget);
    });

    testWidgets('tombol Tutup/back menutup halaman via FocusableWidget', (
      tester,
    ) async {
      bool popped = false;
      await tester.pumpWidget(
        RepositoryProvider<SlideshowFileStorageService>.value(
          value: mockStorage,
          child: ScreenUtilInit(
            designSize: const Size(1920, 1080),
            builder: (_, _) => MaterialApp(
              home: Builder(
                builder: (context) => TextButton(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SlideshowPreviewPage(image: kImage),
                      ),
                    );
                    popped = true;
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Buka SlideshowPreviewPage
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Simulasi tombol Escape (back) via KeyEvent
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(popped, isTrue);
    });

    testWidgets('background Scaffold berwarna hitam', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, equals(Colors.black));
    });
  });
}
