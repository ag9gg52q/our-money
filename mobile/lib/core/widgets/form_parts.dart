import 'package:material_ui/material_ui.dart';

import '../format/months.dart';
import '../forms/validators.dart';
import '../theme.dart';

/// O opțiune dintr-o listă de alegere: id-ul trimis la API și numele afișat.
typedef ChoiceOption = ({String id, String name});

/// Bandă roșie deasupra formularului, pentru erorile fără câmp pe ecran.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(appRadius),
      ),
      child: Text(message, style: const TextStyle(color: AppColors.danger)),
    );
  }
}

/// Notă informativă (ex. „Datoriile acestei cheltuieli se gestionează pe site.”).
class InfoNote extends StatelessWidget {
  const InfoNote({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warmSoft,
        borderRadius: BorderRadius.circular(appRadius),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.warm),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppColors.warm)),
          ),
        ],
      ),
    );
  }
}

/// Câmpul de dată: arată „23 dec. 2026”; apăsarea deschide selectorul (în [onTap]).
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.date,
    required this.enabled,
    required this.onTap,
    this.errorText,
    this.label = 'Data',
  });

  final DateTime date;
  final bool enabled;
  final VoidCallback onTap;
  final String? errorText;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(appRadius),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          enabled: enabled,
          suffixIcon: const Icon(Icons.calendar_today_outlined),
        ),
        child: Text(formatShortDate(date)),
      ),
    );
  }
}

/// Selectorul de dată în română, de la 2000 până la un an în viitor.
Future<DateTime?> pickFormDate(BuildContext context, DateTime current) =>
    showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );

/// Listă de alegere (dropdown) obligatorie. O valoare care nu mai e printre opțiuni nu se
/// selectează (dropdown-ul ar arunca o eroare). Fără [onChanged] câmpul e dezactivat.
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.options,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final String hint;
  final String? value;
  final List<ChoiceOption> options;
  final ValueChanged<String?>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final selected = options.any((o) => o.id == value) ? value : null;
    return DropdownButtonFormField<String>(
      initialValue: selected,
      isExpanded: true,
      hint: Text(hint),
      decoration: InputDecoration(labelText: label, errorText: errorText),
      items: [
        for (final option in options)
          DropdownMenuItem(
            value: option.id,
            child: Text(option.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
      validator: validateRequiredChoice,
    );
  }
}

/// Butonul „Salvează” cu stare de încărcare.
class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.surface,
              ),
            )
          : const Text('Salvează'),
    );
  }
}

/// Dialog de confirmare cu două butoane; întoarce `true` dacă utilizatorul a confirmat.
/// [destructive] colorează butonul de confirmare cu roșu (ștergere, anulare).
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Anulează',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        TextButton(
          style: destructive
              ? TextButton.styleFrom(foregroundColor: AppColors.danger)
              : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Dialogul de confirmare a ștergerii („Anulează” / „Șterge”).
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) => confirmAction(
  context,
  title: title,
  message: message,
  confirmLabel: 'Șterge',
  destructive: true,
);
