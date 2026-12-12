import 'package:flutter/material.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/entities/service.dart';
import '../../domain/entities/manicurist.dart';
import '../../domain/services/payment_balance.dart';
import '../../utils/formatters.dart';

class AptRowControllers {
  String clientName = '';
  String? clientPhone;
  int? clientId;
  String time24 = '';
  List<ServiceEntry> selectedServiceEntries = [];
  String servicesText = '';
  int? selectedManicuristId;
  String manicuristName = '';
  double totalPrice = 0;
  List<PaymentEntry> payments = [];
  String paymentText = '';
  double adicional = 0;
  String descripcion = '';
  final descCtrl = TextEditingController();
  final adicCtrl = TextEditingController();

  void updateServices(List<ServiceEntry> entries, List<Service> services) {
    selectedServiceEntries = List.from(entries);
    servicesText = entries
        .map((e) {
          final svc = services.cast<Service?>().firstWhere(
            (s) => s?.id == e.serviceId,
            orElse: () => null,
          );
          final name = svc?.name ?? (e.name.isNotEmpty ? e.name : '?');
          return '$name (\$${formatPrice(e.price)})';
        })
        .join(', ');
  }

  void updateManicuristName(int? id, List<Manicurist> manicurists) {
    if (id == null) {
      manicuristName = '';
      return;
    }
    final man = manicurists.cast<Manicurist?>().firstWhere(
      (m) => m?.id == id,
      orElse: () => null,
    );
    manicuristName = man?.name ?? '?';
  }

  void updatePayments(List<PaymentEntry> newPayments) {
    payments = List.from(newPayments);
    paymentText = newPayments
        .map((p) => '${p.displayMethod} \$${formatPrice(p.amount)}')
        .join(' + ');
  }

  bool get hasPaymentError => hasPaymentMismatch(
    total: totalPrice,
    adicional: adicional,
    payments: payments,
  );

  void dispose() {
    descCtrl.dispose();
    adicCtrl.dispose();
  }
}
