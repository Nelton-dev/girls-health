import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../diary/diary_logic.dart';
import '../../shell/app_shell.dart';

/// Diário íntimo: fluxo, humor, sintomas, notas e sinais de alerta.
///
/// Tudo local (ADR-003/004). Os sinais de alerta apenas orientam a procurar
/// um profissional — nunca são apresentados como diagnóstico (ADR-008).
class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage> {
  DateTime _day = _today();
  FlowLevel _flow = FlowLevel.none;
  int _mood = 3;
  Set<String> _symptoms = {};
  Set<String> _alerts = {};
  int _glasses = 0;
  bool _loading = true;
  bool _saving = false;
  final _notes = TextEditingController();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    _loadDay(_day);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _loadDay(DateTime day) async {
    final d = DateTime(day.year, day.month, day.day);
    final log = await ref.read(dbProvider).dailyLogFor(d);
    if (!mounted) return;
    setState(() {
      _day = d;
      _flow = FlowLevelX.fromValue(log?.flow ?? 0);
      _mood = log?.score ?? 3;
      _symptoms = decodeIds(log?.symptomsJson).toSet();
      _alerts = decodeIds(log?.alertSignsJson).toSet();
      _glasses = log?.glassesOfWater ?? 0;
      _notes.text = log?.notes ?? '';
      _loading = false;
    });
  }

  void _changeDay(int delta) {
    final next = _day.add(Duration(days: delta));
    if (next.isAfter(_today())) return;
    setState(() => _loading = true);
    _loadDay(next);
  }

  String get _dayLabel =>
      DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(_day);

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref.read(saveDiaryProvider)(
      day: _day,
      moodScore: _mood,
      flow: _flow,
      symptoms: _symptoms,
      alertSigns: _alerts,
      glasses: _glasses,
      notes: _notes.text,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Diário guardado neste telemóvel. Só tu tens acesso.',
            style: const TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13,
            ),
          ),
          backgroundColor: GColors.secondaryStrong,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const HomeHeader(title: 'Diário'),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    const _PrivacyNote(),
                    const SizedBox(height: 14),
                    _DayNavigator(
                      label: _dayLabel,
                      isToday: _day == _today(),
                      onPrevious: () => _changeDay(-1),
                      onNext: _day == _today() ? null : () => _changeDay(1),
                      onToday: _day == _today()
                          ? null
                          : () {
                              setState(() => _loading = true);
                              _loadDay(_today());
                            },
                    ),
                    const SizedBox(height: 20),
                    const _SectionTitle('Fluxo'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final f in FlowLevel.values)
                          _Chip(
                            label: f.label,
                            selected: _flow == f,
                            selectedColor: GColors.primaryStrong,
                            onTap: () => setState(() => _flow = f),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const _SectionTitle('Como te sentes'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var score = 4; score >= 0; score--)
                          _Chip(
                            label: '${moodEmoji(score)} ${moodLabel(score)}',
                            selected: _mood == score,
                            selectedColor: GColors.secondary,
                            onTap: () => setState(() => _mood = score),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const _SectionTitle('Sintomas'),
                    const SizedBox(height: 4),
                    for (final group in SymptomGroup.values) ...[
                      const SizedBox(height: 8),
                      Text(
                        group.label,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: GColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final s
                              in symptomCatalog.where((s) => s.group == group))
                            _Chip(
                              label: s.label,
                              selected: _symptoms.contains(s.id),
                              selectedColor: const Color(0xFFCFF5EC),
                              selectedTextColor: GColors.ink,
                              onTap: () => setState(() {
                                if (!_symptoms.add(s.id)) {
                                  _symptoms.remove(s.id);
                                }
                              }),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 20),
                    const _SectionTitle('Sinais de alerta'),
                    const SizedBox(height: 4),
                    const Text(
                      'Marca o que sentires. Estes sinais não são um '
                      'diagnóstico — servem para saber quando procurar ajuda.',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 11,
                        height: 1.4,
                        color: GColors.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4F4),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFF6C9CC)),
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in alertSignCatalog)
                            _Chip(
                              label: a.label,
                              selected: _alerts.contains(a.id),
                              selectedColor: const Color(0xFFFDE2E4),
                              selectedTextColor: const Color(0xFF9F1239),
                              onTap: () => setState(() {
                                if (!_alerts.add(a.id)) {
                                  _alerts.remove(a.id);
                                }
                              }),
                            ),
                        ],
                      ),
                    ),
                    if (hasAlertSigns(_alerts)) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.health_and_safety_outlined,
                                size: 18, color: Color(0xFF9F1239)),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                alertGuidance,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 12,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF7F1D1D),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    const _SectionTitle('Notas do dia'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _notes,
                      maxLines: 3,
                      maxLength: 500,
                      style: const TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13,
                        color: GColors.ink,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Como foi o teu dia? (opcional)',
                        hintStyle: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          color: GColors.inkMuted,
                        ),
                        filled: true,
                        fillColor: GColors.surface,
                        counterStyle: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 10,
                          color: GColors.inkMuted,
                        ),
                        contentPadding: const EdgeInsets.all(14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: _saving
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_rounded, size: 20),
                        label: Text(_saving ? 'A guardar…' : 'Guardar diário'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _SectionTitle('Histórico'),
                    const SizedBox(height: 8),
                    _History(onSelect: (day) {
                      setState(() => _loading = true);
                      _loadDay(day);
                    }),
                  ],
                ),
        ),
      ],
    );
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7E9FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: GColors.secondaryStrong),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'O teu diário fica só neste telemóvel. A escola nunca vê estes '
              'registos. É educativo e não substitui um profissional de saúde.',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 12,
                height: 1.4,
                color: GColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayNavigator extends StatelessWidget {
  const _DayNavigator({
    required this.label,
    required this.isToday,
    required this.onPrevious,
    required this.onNext,
    required this.onToday,
  });

  final String label;
  final bool isToday;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onToday;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _RoundIconButton(
          icon: Icons.chevron_left_rounded,
          onTap: onPrevious,
          tooltip: 'Dia anterior',
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                label[0].toUpperCase() + label.substring(1),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: GColors.ink,
                ),
              ),
              if (!isToday)
                GestureDetector(
                  onTap: onToday,
                  child: const Text(
                    'Voltar a hoje',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: GColors.primaryStrong,
                    ),
                  ),
                )
              else
                const Text(
                  'Hoje',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: GColors.tertiaryStrong,
                  ),
                ),
            ],
          ),
        ),
        _RoundIconButton(
          icon: Icons.chevron_right_rounded,
          onTap: onNext,
          tooltip: 'Dia seguinte',
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: GColors.surface,
        disabledBackgroundColor: GColors.surfaceSoft,
        foregroundColor: GColors.ink,
        disabledForegroundColor: GColors.inkMuted,
        minimumSize: const Size(40, 40),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.selectedColor,
    this.selectedTextColor = Colors.white,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color selectedTextColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? selectedColor : GColors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? selectedTextColor : GColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: GColors.ink,
      ),
    );
  }
}

class _History extends ConsumerWidget {
  const _History({required this.onSelect});

  final void Function(DateTime day) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logs = ref.watch(recentDailyLogsProvider);
    return logs.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const Text(
        'Não foi possível ler o histórico.',
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          color: GColors.inkMuted,
        ),
      ),
      data: (rows) {
        if (rows.isEmpty) {
          return const Text(
            'Ainda não há registos. Guarda o primeiro acima.',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12,
              color: GColors.inkMuted,
            ),
          );
        }
        return Column(
          children: [
            for (final log in rows.take(10)) _HistoryTile(log: log, onSelect: onSelect),
          ],
        );
      },
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.log, required this.onSelect});

  final DailyMood log;
  final void Function(DateTime day) onSelect;

  @override
  Widget build(BuildContext context) {
    final symptoms = decodeIds(log.symptomsJson);
    final alerts = decodeIds(log.alertSignsJson);
    final flow = FlowLevelX.fromValue(log.flow);
    final date = DateFormat("d MMM", 'pt_BR').format(log.day);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: GColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onSelect(log.day),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Text(moodEmoji(log.score), style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        date,
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: GColors.ink,
                        ),
                      ),
                      Text(
                        '${flow.label} · ${symptoms.isEmpty ? 'sem sintomas' : '${symptoms.length} sintoma(s)'}',
                        style: const TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 11,
                          color: GColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (alerts.isNotEmpty)
                  const Icon(Icons.health_and_safety_outlined,
                      size: 18, color: Color(0xFF9F1239))
                else
                  const Icon(Icons.chevron_right_rounded,
                      size: 20, color: GColors.inkMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
