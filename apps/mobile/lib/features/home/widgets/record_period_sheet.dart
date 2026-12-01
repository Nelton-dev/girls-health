import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../data/providers.dart';

/// Abre o fluxo de registo de menstruação.
///
/// Pergunta o essencial (como na primeira utilização):
/// 1. Primeiro dia da última menstruação (DUM);
/// 2. Duração do sangramento;
/// 3. Duração habitual do ciclo — OPCIONAL (se não souber, 28 dias;
///    a média móvel substitui este valor à medida que há registos).
///
/// Devolve `true` se o registo foi guardado.
Future<bool> showRecordPeriodSheet(BuildContext context) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: GColors.canvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _RecordPeriodSheet(),
  );
  return saved ?? false;
}

class _RecordPeriodSheet extends ConsumerStatefulWidget {
  const _RecordPeriodSheet();

  @override
  ConsumerState<_RecordPeriodSheet> createState() => _RecordPeriodSheetState();
}

class _RecordPeriodSheetState extends ConsumerState<_RecordPeriodSheet> {
  DateTime _start = DateTime.now();
  int _bleedingDays = 5;
  int _cycleDays = 28;
  bool _cycleKnown = false; // "não sei" → usa 28 até haver registos

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Alça
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: GColors.inkMuted.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Registar menstruação',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: GColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Só o essencial — as estimativas afinam com os teus registos.',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
              color: GColors.inkMuted.withValues(alpha: 0.95),
            ),
          ),
          const SizedBox(height: 20),

          // 1) Data do primeiro dia
          const _FieldLabel('1 · Quando começou?'),
          const SizedBox(height: 8),
          _DateTile(
            date: _start,
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _start,
                firstDate: DateTime(2020),
                lastDate: today,
              );
              if (picked != null) setState(() => _start = picked);
            },
          ),
          const SizedBox(height: 20),

          // 2) Duração do sangramento
          const _FieldLabel('2 · Quanto tempo durou o fluxo?'),
          const SizedBox(height: 8),
          _Stepper(
            value: _bleedingDays,
            unit: _bleedingDays == 1 ? 'dia' : 'dias',
            min: 1,
            max: 10,
            onChanged: (v) => setState(() => _bleedingDays = v),
          ),
          const SizedBox(height: 20),

          // 3) Ciclo opcional
          const _FieldLabel('3 · Duração habitual do ciclo (opcional)'),
          const SizedBox(height: 8),
          if (_cycleKnown)
            _Stepper(
              value: _cycleDays,
              unit: 'dias',
              min: 15,
              max: 60,
              onChanged: (v) => setState(() => _cycleDays = v),
            )
          else
            _DateTile(
              icon: Icons.help_outline_rounded,
              label: 'Não sei / não tenho a certeza',
              onTap: () => setState(() => _cycleKnown = true),
            ),
          const SizedBox(height: 4),
          Text(
            _cycleKnown
                ? 'Podes alterar quando quiseres — com registos suficientes '
                      'o app usa a tua média real.'
                : 'Sem problema: começamos com 28 dias e ajustamos '
                      'automaticamente com os próximos registos.',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              height: 1.4,
              color: GColors.inkMuted.withValues(alpha: 0.95),
            ),
          ),
          const SizedBox(height: 20),

          // Guardar
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: GColors.primaryStrong,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              child: const Text('Guardar registo'),
            ),
          ),
          const SizedBox(height: 12),
          // Disclaimer ADR-008
          Text(
            'As previsões são estimativas estatísticas dos teus registos — '
            'não são diagnóstico nem método contraceptivo.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 11,
              height: 1.4,
              color: GColors.inkMuted.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_cycleKnown) {
      ref.read(setCycleLengthProvider)(_cycleDays);
    }
    ref.read(recordPeriodProvider)(_start, _bleedingDays);
    Navigator.of(context).pop(true);
  }
}

// ---------------------------------------------------------------------------
// Componentes internos
// ---------------------------------------------------------------------------

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: GColors.ink,
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    this.date,
    required this.onTap,
    this.icon = Icons.event_rounded,
    this.label,
  });

  final DateTime? date;
  final VoidCallback onTap;
  final IconData icon;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label ??
        DateFormat('d MMMM yyyy', 'pt_BR').format(date!);
    return Material(
      color: GColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            border: Border.all(color: GColors.primary.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: GColors.primaryStrong),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: GColors.ink,
                  ),
                ),
              ),
              const Icon(Icons.edit_calendar_rounded,
                  size: 18, color: GColors.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: GColors.surface,
        border: Border.all(color: GColors.secondary.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _RoundBtn(
            icon: Icons.remove_rounded,
            enabled: value > min,
            onTap: () => onChanged(value - 1),
          ),
          Expanded(
            child: Text(
              '$value $unit',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: GColors.ink,
              ),
            ),
          ),
          _RoundBtn(
            icon: Icons.add_rounded,
            enabled: value < max,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: enabled ? onTap : null,
      radius: 22,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled ? GColors.actionLavender : GColors.surfaceSoft,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? GColors.secondaryStrong : GColors.inkMuted,
        ),
      ),
    );
  }
}
