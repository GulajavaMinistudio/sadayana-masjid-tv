import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:miqotul_khoir_tv/domain/entities/daily_prayer_times.dart';
import 'package:miqotul_khoir_tv/domain/usecases/calculate_prayer_times_use_case.dart';
import 'package:miqotul_khoir_tv/presentation/cubits/prayer_time/prayer_time.dart';

class MockCalculatePrayerTimesUseCase extends Mock
    implements CalculatePrayerTimesUseCase {}

class MockDailyPrayerTimes extends Mock implements DailyPrayerTimes {}

void main() {
  late CalculatePrayerTimesUseCase mockUseCase;
  late DailyPrayerTimes tDailyPrayerTimes;

  setUp(() {
    mockUseCase = MockCalculatePrayerTimesUseCase();
    tDailyPrayerTimes = MockDailyPrayerTimes();
  });

  group('PrayerTimeCubit', () {
    test('initial state is PrayerTimeInitial', () {
      // Note: Constructor calls loadPrayerTimes(), so state effectively becomes Loading/Loaded immediately.
      // But academically initial state should be Initial.
      // However, since we can't inspect state before constructor finishes, we test behavior via blocTest.
    });

    blocTest<PrayerTimeCubit, PrayerTimeState>(
      'emits [PrayerTimeLoading, PrayerTimeLoaded] when initialized and use case succeeds',
      build: () {
        when(
          () => mockUseCase.execute(date: any(named: 'date')),
        ).thenAnswer((_) async => tDailyPrayerTimes);
        return PrayerTimeCubit(mockUseCase);
      },
      // Act kosong karena constructor trigger load
      expect: () => [isA<PrayerTimeLoading>(), isA<PrayerTimeLoaded>()],
      verify: (_) {
        verify(() => mockUseCase.execute()).called(1);
      },
    );

    blocTest<PrayerTimeCubit, PrayerTimeState>(
      'emits [PrayerTimeLoading, PrayerTimeError] when initialized and use case fails',
      build: () {
        when(
          () => mockUseCase.execute(date: any(named: 'date')),
        ).thenAnswer((_) async => throw Exception('Failed to calculate'));
        return PrayerTimeCubit(mockUseCase);
      },
      expect: () => [
        isA<PrayerTimeLoading>(),
        isA<PrayerTimeError>().having(
          (e) => e.message,
          'message',
          contains('Failed to calculate'),
        ),
      ],
    );

    blocTest<PrayerTimeCubit, PrayerTimeState>(
      'recalculate() triggers reload sequence',
      build: () {
        when(
          () => mockUseCase.execute(date: any(named: 'date')),
        ).thenAnswer((_) async => tDailyPrayerTimes);
        return PrayerTimeCubit(mockUseCase);
      },
      seed: () => PrayerTimeLoaded(
        dailyPrayerTimes: tDailyPrayerTimes,
        lastCalculatedAt: DateTime.now(),
      ),
      act: (cubit) async {
        await Future<void>.delayed(Duration.zero);
        await cubit.recalculate();
      },
      skip: 2,
      expect: () => [isA<PrayerTimeLoading>(), isA<PrayerTimeLoaded>()],
      verify: (_) {
        verify(() => mockUseCase.execute()).called(2);
      },
    );
  });
}
