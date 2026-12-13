import 'package:flutter/material.dart';

import '../../../application/services/business_profile_service.dart';
import '../../../domain/entities/business_profile.dart';
import '../../../domain/services/validators.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../utils/error_handler.dart';
import '../../widgets/smooth_scroll.dart';

Future<BusinessProfile?> showBusinessProfileDialog(
  BuildContext context, {
  required BusinessProfileService service,
  required BusinessProfile profile,
}) {
  return showDialog<BusinessProfile>(
    context: context,
    builder: (_) => _BusinessProfileDialog(service: service, profile: profile),
  );
}

class _BusinessProfileDialog extends StatefulWidget {
  const _BusinessProfileDialog({required this.service, required this.profile});

  final BusinessProfileService service;
  final BusinessProfile profile;

  @override
  State<_BusinessProfileDialog> createState() => _BusinessProfileDialogState();
}

class _BusinessProfileDialogState extends State<_BusinessProfileDialog> {
  final _form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  final _scrollCtrl = SmoothScrollController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _controllers = {
      'legalName': TextEditingController(text: profile.legalName),
      'taxId': TextEditingController(text: profile.taxId),
      'representativeName': TextEditingController(
        text: profile.representativeName,
      ),
      'representativeId': TextEditingController(text: profile.representativeId),
      'address': TextEditingController(text: profile.address),
      'city': TextEditingController(text: profile.city),
      'phone': TextEditingController(text: profile.phone),
      'email': TextEditingController(text: profile.email),
      'currencyCode': TextEditingController(text: profile.currencyCode),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.incomeProfileTitle),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          controller: _scrollCtrl,
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field('legalName', l10n.incomeLegalName, required: true),
                _field('taxId', l10n.incomeTaxId, required: true),
                _field(
                  'representativeName',
                  l10n.incomeRepresentativeName,
                  required: true,
                ),
                _field('representativeId', l10n.incomeRepresentativeId),
                _field('address', l10n.incomeAddress),
                _field('city', l10n.incomeCity),
                _field('phone', l10n.incomePhone),
                _field('email', l10n.incomeEmail),
                _field('currencyCode', l10n.incomeCurrency),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.incomeSaveBusiness),
        ),
      ],
    );
  }

  Widget _field(String key, String label, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextFormField(
        controller: _controllers[key],
        decoration: InputDecoration(labelText: label),
        textCapitalization: key == 'email'
            ? TextCapitalization.none
            : TextCapitalization.sentences,
        validator: required
            ? (value) => (value ?? '').trim().isEmpty
                  ? AppLocalizations.of(context).incomeRequiredFields
                  : null
            : null,
      ),
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final value = widget.profile.copyWith(
      legalName: _controllers['legalName']!.text,
      taxId: _controllers['taxId']!.text,
      representativeName: _controllers['representativeName']!.text,
      representativeId: _controllers['representativeId']!.text,
      address: _controllers['address']!.text,
      city: _controllers['city']!.text,
      phone: _controllers['phone']!.text,
      email: _controllers['email']!.text,
      currencyCode: _controllers['currencyCode']!.text,
    );
    setState(() => _saving = true);
    try {
      final saved = await widget.service.save(value);
      if (!mounted) return;
      ErrorHandler.showMessage(l10n.incomeProfileSaved);
      Navigator.pop(context, saved);
    } on ValidationException catch (error) {
      ErrorHandler.showMessage(error.message, isError: true);
    } catch (error) {
      ErrorHandler.show(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
