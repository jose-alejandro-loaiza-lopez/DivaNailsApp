import 'package:diva_nails/application/services/stats_service.dart';
import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/screens/stats/stats_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';

class DelayedRangeRepository extends FakeAppointmentRepository {
  DelayedRangeRepository(super.seed);

  @override
  Future<List<Appointment>> getInRange(DateTime from, DateTime to) async {
    await Future<void>.delayed(
      from.month == 1
          ? const Duration(milliseconds: 120)
          : const Duration(milliseconds: 5),
    );
    return super.getInRange(from, to);
  }
}

void main() {
  late FakeAppointmentRepository appointments;
  late StatsController controller;

  Appointment appointment(DateTime date, double total) =>
      Appointment(serviceEntries: const [], date: date, totalPrice: total);

  setUp(() {
    appointments = FakeAppointmentRepository([
      appointment(DateTime(2024, 1, 1), 10),
      appointment(DateTime(2024, 1, 8), 20),
      appointment(DateTime(2024, 3, 5), 30),
    ]);
    controller = StatsController(
      StatsService(
        appointments,
        FakeManicuristRepository(),
        FakeServiceRepository(),
        FakeClientRepository(),
      ),
      clock: () => DateTime(2024, 1, 3),
    );
  });

  tearDown(() {
    controller.dispose();
  });

  test('starts on the ISO week of today', () async {
    await controller.initialize();

    expect(controller.weekNumber, 1);
    expect(controller.weekYear, 2024);
    expect(controller.from, DateTime(2024, 1, 1));
    expect(controller.to, DateTime(2024, 1, 7));
    expect(controller.stats.gross, 10);
  });

  test('navigates between weeks and reports the right period', () async {
    await controller.initialize();

    controller.nextWeek();
    await pumpEventQueue();
    expect(controller.weekNumber, 2);
    expect(controller.stats.gross, 20);

    controller.previousWeek();
    await pumpEventQueue();
    expect(controller.weekNumber, 1);
    expect(controller.stats.gross, 10);
  });

  test('goToToday returns to the current ISO week', () async {
    await controller.initialize();
    controller.nextWeek();
    await pumpEventQueue();
    expect(controller.weekNumber, 2);

    controller.goToToday();
    await pumpEventQueue();

    expect(controller.weekNumber, 1);
    expect(controller.from, DateTime(2024, 1, 1));
    expect(controller.stats.gross, 10);
  });

  test('jumps to a selected ISO week', () async {
    await controller.initialize();

    controller.selectWeek(10, 2024);
    await pumpEventQueue();

    expect(controller.from, DateTime(2024, 3, 4));
    expect(controller.to, DateTime(2024, 3, 10));
    expect(controller.stats.gross, 30);
  });

  test('range mode resets to today', () async {
    await controller.initialize();

    controller.selectMode(StatsDateMode.range);

    expect(controller.mode, StatsDateMode.range);
    expect(controller.from, DateTime(2024, 1, 3));
    expect(controller.to, DateTime(2024, 1, 3));
    await pumpEventQueue();
  });

  test('swaps an inverted date range automatically', () async {
    await controller.initialize();

    controller.setFrom(DateTime(2024, 3, 10));

    expect(controller.from, DateTime(2024, 1, 7));
    expect(controller.to, DateTime(2024, 3, 10));
    await pumpEventQueue();
  });

  test(
    'discards stale responses when navigation is faster than loading',
    () async {
      controller.dispose();
      appointments = DelayedRangeRepository([
        appointment(DateTime(2024, 1, 1), 10),
        appointment(DateTime(2024, 3, 5), 30),
      ]);
      controller = StatsController(
        StatsService(
          appointments,
          FakeManicuristRepository(),
          FakeServiceRepository(),
          FakeClientRepository(),
        ),
        clock: () => DateTime(2024, 1, 3),
      );
      await controller.initialize();

      controller.setFrom(DateTime(2024, 1, 20));
      controller.selectWeek(10, 2024);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(controller.from, DateTime(2024, 3, 4));
      expect(controller.stats.gross, 30);
    },
  );
}
