import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'package:miqotul_khoir_tv/domain/entities/display_state.dart';
import 'package:miqotul_khoir_tv/domain/entities/slideshow_image.dart';
import 'package:miqotul_khoir_tv/domain/services/slideshow_file_storage_service.dart';
import 'package:miqotul_khoir_tv/presentation/pages/main_display/layouts/slideshow_layout.dart';
import 'package:miqotul_khoir_tv/presentation/widgets/stored_slideshow_image.dart';

class MockSlideshowFileStorageService extends Mock
    implements SlideshowFileStorageService {}

/// Widget tests untuk [SlideshowLayout].
///
/// Ref: TASK-053 (Phase 8 — Slideshow Pengumuman)
void main() {
  final validPngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  const kImage = SlideshowImage(
    slotIndex: 1,
    fileName: 'slide_slot_1_1000.jpg',
    storedPath: '/non/existent/slide.jpg', // null bytes → errorBuilder
    mimeType: 'image/jpeg',
    width: 1920,
    height: 1080,
    fileSizeBytes: 100000,
  );

  late MockSlideshowFileStorageService mockStorage;

  setUp(() {
    mockStorage = MockSlideshowFileStorageService();
    when(() => mockStorage.readImageBytes(any())).thenAnswer((_) async => null);
  });

  SlideshowAnnouncementState buildState({
    SlideshowImage image = kImage,
    int currentIndex = 0,
    int totalItems = 3,
    int remainingSlotSeconds = 90,
    int remainingImageSeconds = 12,
  }) {
    return SlideshowAnnouncementState(
      currentImage: image,
      currentIndex: currentIndex,
      totalItems: totalItems,
      currentTime: DateTime(2026, 5, 7, 10, 0, 0),
      totalSlotDurationSeconds: 120,
      remainingSlotSeconds: remainingSlotSeconds,
      imageDurationSeconds: 15,
      remainingImageSeconds: remainingImageSeconds,
    );
  }

  Widget buildTestWidget(SlideshowAnnouncementState state) {
    return RepositoryProvider<SlideshowFileStorageService>.value(
      value: mockStorage,
      child: ScreenUtilInit(
        designSize: const Size(1920, 1080),
        builder: (_, _) => MaterialApp(
          home: Scaffold(body: SlideshowLayout(state: state)),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Tests
  // ---------------------------------------------------------------------------

  group('SlideshowLayout', () {
    testWidgets('kanvas SizedBox 1280×720 ditemukan di widget tree', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(buildState()));
      await tester.pumpAndSettle();

      final sizedBoxes = tester
          .widgetList<SizedBox>(find.byType(SizedBox))
          .where((b) => b.width == 1280 && b.height == 720);
      expect(sizedBoxes, isNotEmpty);
    });

    testWidgets(
      'menampilkan StoredSlideshowImage yang me-resolve ke Image.memory saat bytes tersedia',
      (tester) async {
        when(
          () => mockStorage.readImageBytes(any()),
        ).thenAnswer((_) async => Uint8List.fromList(validPngBytes));

        await tester.pumpWidget(buildTestWidget(buildState()));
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
      'menampilkan errorBuilder (broken_image_outlined) saat readImageBytes mengembalikan null',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(buildState()));
        await tester.pumpAndSettle();

        expect(find.byType(StoredSlideshowImage), findsOneWidget);
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
        expect(find.text('File gambar tidak ditemukan'), findsOneWidget);
      },
    );

    testWidgets(
      'footer menampilkan posisi indikator "1 / 3" untuk currentIndex=0, totalItems=3',
      (tester) async {
        await tester.pumpWidget(
          buildTestWidget(buildState(currentIndex: 0, totalItems: 3)),
        );
        await tester.pumpAndSettle();

        expect(find.text('1 / 3'), findsOneWidget);
      },
    );

    testWidgets('footer menampilkan posisi "2 / 3" untuk currentIndex=1', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(buildState(currentIndex: 1, totalItems: 3)),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 / 3'), findsOneWidget);
    });

    testWidgets('footer menampilkan sisa waktu gambar dalam detik', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestWidget(buildState(remainingImageSeconds: 12)),
      );
      await tester.pumpAndSettle();

      expect(find.text('12 dtk'), findsOneWidget);
    });

    testWidgets('Container hitam sebagai canvas background ada di tree', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget(buildState()));
      await tester.pumpAndSettle();

      // Ada Container dengan color black di dalam Stack
      final blackContainers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) => c.color == Colors.black);
      expect(blackContainers, isNotEmpty);
    });
  });
}
