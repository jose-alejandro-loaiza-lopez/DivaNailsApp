import 'package:diva_nails/services/app_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tracks only the domains that changed', () {
    final tracker = DataChangeTracker();
    expect(tracker.poll(), isEmpty);

    final clientsBefore = AppData.instance.revisionOf(DataDomain.clients);
    final appointmentsBefore = AppData.instance.revisionOf(
      DataDomain.appointments,
    );

    AppData.instance.notifyChanged([DataDomain.clients]);

    expect(tracker.poll(), {DataDomain.clients});
    expect(AppData.instance.revisionOf(DataDomain.clients), clientsBefore + 1);
    expect(
      AppData.instance.revisionOf(DataDomain.appointments),
      appointmentsBefore,
    );
    expect(tracker.poll(), isEmpty);
  });

  test('legacy notification without domains marks every domain', () {
    final tracker = DataChangeTracker();

    AppData.instance.notifyChanged();

    expect(tracker.poll(), DataDomain.values.toSet());
  });
}
