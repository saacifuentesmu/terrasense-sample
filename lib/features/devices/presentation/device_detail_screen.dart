import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:terrasense/core/backend/backend_providers.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/core/utils/error_handler.dart';
import 'package:terrasense/features/devices/data/csv_utils.dart';
import 'package:terrasense/features/devices/models/cycle.dart';
import 'package:terrasense/features/devices/providers/device_providers.dart';
import 'package:terrasense/features/sync/providers/sync_providers.dart';

class DeviceDetailScreen extends ConsumerStatefulWidget {
  const DeviceDetailScreen({required this.deviceId, super.key});

  final String deviceId;

  @override
  ConsumerState<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends ConsumerState<DeviceDetailScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late final TextEditingController _roomTempCtl;
  late final TextEditingController _humidityCtl;
  late final TextEditingController _co2Ctl;
  late final TextEditingController _temp1Ctl;
  late final TextEditingController _temp2Ctl;
  late final TextEditingController _temp3Ctl;
  late final TextEditingController _temp4Ctl;
  late final TextEditingController _ventilationCtl;
  late final TextEditingController _reflowCtl;
  late final TextEditingController _irrigationCtl;
  late final TextEditingController _observationsCtl;
  late final TextEditingController _cycleCtl;

  // State
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  Cycle? _currentCycle;
  bool _isSubmitting = false;
  bool _isCreatingNewCycle = false;

  String get _deviceName {
    final devices = ref.read(deviceListProvider);
    return devices
        .firstWhere((d) => d.id == widget.deviceId, orElse: () => devices.first)
        .name;
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedTime = TimeOfDay.now();

    _roomTempCtl = TextEditingController();
    _humidityCtl = TextEditingController();
    _co2Ctl = TextEditingController();
    _temp1Ctl = TextEditingController();
    _temp2Ctl = TextEditingController();
    _temp3Ctl = TextEditingController();
    _temp4Ctl = TextEditingController();
    _ventilationCtl = TextEditingController(text: '0')
      ..addListener(_updateReflow);
    _reflowCtl = TextEditingController(text: '100');
    _irrigationCtl = TextEditingController();
    _observationsCtl = TextEditingController();
    _cycleCtl = TextEditingController();
  }

  @override
  void dispose() {
    _roomTempCtl.dispose();
    _humidityCtl.dispose();
    _co2Ctl.dispose();
    _temp1Ctl.dispose();
    _temp2Ctl.dispose();
    _temp3Ctl.dispose();
    _temp4Ctl.dispose();
    _ventilationCtl
      ..removeListener(_updateReflow)
      ..dispose();
    _reflowCtl.dispose();
    _irrigationCtl.dispose();
    _observationsCtl.dispose();
    _cycleCtl.dispose();
    super.dispose();
  }

  void _updateReflow() {
    final v = int.tryParse(_ventilationCtl.text) ?? -1;
    if (v >= 0 && v <= 100) {
      _reflowCtl.text = (100 - v).toString();
    } else if (_ventilationCtl.text.isEmpty) {
      _reflowCtl.text = '100';
    }
  }

  // -----------------------------------------------------------------------
  // Cycle resolution
  // -----------------------------------------------------------------------

  void _initCycleFromData(Map<int, Cycle> cycles) {
    if (_currentCycle != null) return;
    if (cycles.isEmpty) {
      _isCreatingNewCycle = true;
      return;
    }
    final sorted = cycles.keys.toList()..sort((a, b) => b.compareTo(a));
    _currentCycle = cycles[sorted.first];
    _cycleCtl.text = _currentCycle!.number.toString();
  }

  /// Resets the cycle text field to [_currentCycle], or blank if none.
  /// Called when the user cancels a switch/create so the field doesn't keep
  /// showing a number that isn't actually active.
  void _resetCycleField() {
    if (!mounted) return;
    setState(() {
      _cycleCtl.text = _currentCycle?.number.toString() ?? '';
    });
  }

  /// Asks the user to confirm switching to an already-existing cycle.
  /// Defaults to "no" if dismissed via barrier tap or back button.
  Future<bool> _confirmSwitchToExisting(int number, Cycle existing) async {
    final l = context.l10n;
    final startStr = DateFormat('yyyy-MM-dd').format(existing.startDate);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.switchCycleTitle),
        content: Text(l.switchCycleBody(number, startStr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.switchAction),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _createNewCycle(Map<int, Cycle> existingCycles) async {
    final l = context.l10n;
    final enteredNumber = int.tryParse(_cycleCtl.text.trim());
    if (enteredNumber == null || enteredNumber <= 0) {
      _showSnack(l.invalidCycleNumber, isError: true);
      _resetCycleField();
      return;
    }

    if (existingCycles.containsKey(enteredNumber)) {
      // Confirm before switching: a mistyped digit shouldn't silently move
      // data entry into a different cycle.
      final existing = existingCycles[enteredNumber]!;
      final confirmed = await _confirmSwitchToExisting(enteredNumber, existing);
      if (!confirmed) {
        _resetCycleField();
        return;
      }
      setState(() {
        _currentCycle = existing;
        _isCreatingNewCycle = false;
      });
      _showSnack(l.switchedToCycle(enteredNumber));
      return;
    }

    // Collect bags count.
    final bagsCtl = TextEditingController();
    final bags = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final formKey = GlobalKey<FormState>();
        return AlertDialog(
          title: Text(l.newCycleTitle(enteredNumber)),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: bagsCtl,
              decoration: InputDecoration(
                labelText: l.numberOfBags,
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return l.required;
                }
                final n = int.tryParse(v.trim());
                if (n == null || n <= 0) {
                  return l.mustBePositive;
                }
                return null;
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, int.parse(bagsCtl.text.trim()));
                }
              },
              child: Text(l.next),
            ),
          ],
        );
      },
    );
    // Defer disposal past the dialog's exit animation; the AnimatedBuilder
    // rebuilds the TextFormField one more frame and would read a disposed
    // controller otherwise.
    WidgetsBinding.instance.addPostFrameCallback((_) => bagsCtl.dispose());
    if (bags == null) {
      _resetCycleField();
      return;
    }
    if (!mounted) return;

    final startDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (startDate == null) {
      _resetCycleField();
      return;
    }
    if (!mounted) return;

    final newCycle = Cycle(
      number: enteredNumber,
      startDate: startDate,
      bags: bags,
    );

    final store = ref.read(dataStoreProvider);
    final ok = await store.createOrUpdateCycle(_deviceName, newCycle);
    if (!ok) {
      if (mounted) {
        _showSnack(l.cycleCreateFailed, isError: true);
      }
      return;
    }

    await CsvUtils.createWithHeaders(_deviceName, enteredNumber);

    if (!mounted) return;
    setState(() {
      _currentCycle = newCycle;
      _cycleCtl.text = enteredNumber.toString();
      _isCreatingNewCycle = false;
    });
    // Invalidate both: the per-device doc (this screen) and the meta/latest
    // summary (home screen) — they're separate provider caches.
    ref
      ..invalidate(deviceCyclesProvider(_deviceName))
      ..invalidate(allDevicesLatestCycleProvider);
    _showSnack(l.cycleCreated(enteredNumber, bags));
  }

  // -----------------------------------------------------------------------
  // Submit
  // -----------------------------------------------------------------------

  Future<void> _submit(Map<int, Cycle> existingCycles) async {
    if (_isSubmitting) return;
    final l = context.l10n;

    // Dispatch to _createNewCycle when there's no active cycle or the user
    // typed a different number; it handles both "switch to existing" and
    // "create new" branches.
    final typed = int.tryParse(_cycleCtl.text.trim());
    final divergent = typed != null && typed != _currentCycle?.number;
    if (_currentCycle == null || divergent) {
      await _createNewCycle(existingCycles);
      if (_currentCycle == null) return;
    }

    if (!_formKey.currentState!.validate()) {
      _showSnack(l.fixErrors, isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final cycle = _currentCycle!;
      final entryDt = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );
      final day = max(1, entryDt.difference(cycle.startDate).inDays + 1);

      final row = [
        day.toString(),
        _roomTempCtl.text.trim(),
        _temp1Ctl.text.trim(),
        _temp2Ctl.text.trim(),
        _temp3Ctl.text.trim(),
        _temp4Ctl.text.trim(),
        _ventilationCtl.text.trim(),
        _reflowCtl.text.trim(),
        _co2Ctl.text.trim(),
        _humidityCtl.text.trim(),
        _irrigationCtl.text.trim(),
        _observationsCtl.text.trim(),
        DateFormat('yyyy-MM-dd').format(entryDt),
        DateFormat('HH:mm').format(entryDt),
      ];

      await CsvUtils.appendRow(_deviceName, cycle.number, row);
      await ref
          .read(syncStateProvider.notifier)
          .markForUpload(_deviceName, cycle.number);

      if (!mounted) return;
      _showSnack(l.dataSaved);
      _clearFields();
      if (mounted) context.pop();
    } on Exception catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _clearFields() {
    _roomTempCtl.clear();
    _humidityCtl.clear();
    _co2Ctl.clear();
    _temp1Ctl.clear();
    _temp2Ctl.clear();
    _temp3Ctl.clear();
    _temp4Ctl.clear();
    _ventilationCtl.text = '0';
    _irrigationCtl.clear();
    _observationsCtl.clear();
    setState(() {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    });
  }

  // -----------------------------------------------------------------------
  // Date/time picker
  // -----------------------------------------------------------------------

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: _selectedTime,
      );
      if (time != null && mounted) {
        setState(() {
          _selectedDate = date;
          _selectedTime = time;
        });
      }
    }
  }

  // -----------------------------------------------------------------------
  // Validators
  // -----------------------------------------------------------------------

  String? _validateTemp(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    if (n == null) return context.l10n.invalidNumber;
    if (n < 10 || n > 40) return context.l10n.tempRange;
    return null;
  }

  String? _validateHumidity(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    if (n == null) return context.l10n.invalidNumber;
    if (n < 0 || n > 100) return context.l10n.humidityRange;
    return null;
  }

  String? _validateCO2(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v.trim());
    if (n == null) return context.l10n.invalidInteger;
    if (n < 0 || n > 5000) return context.l10n.co2Range;
    return null;
  }

  String? _validatePercent(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = int.tryParse(v.trim());
    if (n == null) return context.l10n.invalidInteger;
    if (n < 0 || n > 100) return context.l10n.percentRange;
    return null;
  }

  String? _validateNonNeg(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.trim());
    if (n == null) return context.l10n.invalidNumber;
    if (n < 0) return context.l10n.cannotBeNegative;
    return null;
  }

  // -----------------------------------------------------------------------
  // Helpers
  // -----------------------------------------------------------------------

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: isError ? Colors.redAccent : null,
        ),
      );
  }

  // -----------------------------------------------------------------------
  // Build
  // -----------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final cyclesAsync = ref.watch(deviceCyclesProvider(_deviceName));
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(_deviceName)),
      body: cyclesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 8),
              Text('${l.errorLoadingCycles}: $e'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(deviceCyclesProvider(_deviceName)),
                child: Text(l.retry),
              ),
            ],
          ),
        ),
        data: (cycles) {
          _initCycleFromData(cycles);
          return _buildForm(cycles);
        },
      ),
    );
  }

  Widget _buildForm(Map<int, Cycle> cycles) {
    final l = context.l10n;
    final cycle = _currentCycle;
    final entryDt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final day = cycle != null
        ? max(1, entryDt.difference(cycle.startDate).inDays + 1)
        : 1;
    final startStr = cycle != null
        ? DateFormat('yyyy-MM-dd').format(cycle.startDate)
        : 'N/A';
    final dateTimeStr =
        '${DateFormat('yyyy-MM-dd').format(_selectedDate)} '
        '${_selectedTime.format(context)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cycle row
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _cycleCtl,
                    decoration: InputDecoration(
                      labelText: l.currentCycle,
                      hintText: _isCreatingNewCycle
                          ? l.enterNewCycle
                          : l.editToSwitch,
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    enabled: !_isSubmitting,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!_isCreatingNewCycle && cycle != null) ...[
                        Text(
                          '${l.start}: $startStr',
                          style: const TextStyle(fontSize: 13),
                        ),
                        Text(
                          '${l.bags}: ${cycle.bags}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ],
                      if (cycle != null)
                        Text(
                          l.dayValue(day),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Date/time
            FilledButton.icon(
              onPressed: _isSubmitting ? null : _pickDateTime,
              icon: const Icon(Icons.calendar_today),
              label: Text(l.entryDateTime(dateTimeStr)),
            ),
            const Divider(height: 15),

            // Temperatures
            _section(l.temperatures, [
              _field(
                l.roomTemp,
                _roomTempCtl,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                validator: _validateTemp,
              ),
              Row(
                children: [
                  Expanded(
                    child: _field(
                      l.bag1,
                      _temp1Ctl,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateTemp,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _field(
                      l.bag2,
                      _temp2Ctl,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateTemp,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _field(
                      l.bag3,
                      _temp3Ctl,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateTemp,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: _field(
                      l.bag4,
                      _temp4Ctl,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateTemp,
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 10),

            // Room environment
            _section(l.room, [
              Row(
                children: [
                  Expanded(
                    child: _field(
                      l.humidity,
                      _humidityCtl,
                      keyboard: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateHumidity,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      l.co2,
                      _co2Ctl,
                      keyboard: TextInputType.number,
                      validator: _validateCO2,
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 10),

            // Damper
            _section(l.damper, [
              Row(
                children: [
                  Expanded(
                    child: _field(
                      l.ventilation,
                      _ventilationCtl,
                      keyboard: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: _validatePercent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _field(
                      l.recirculation,
                      _reflowCtl,
                      keyboard: TextInputType.number,
                      formatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: _validatePercent,
                    ),
                  ),
                ],
              ),
            ]),
            const SizedBox(height: 10),

            // Irrigation & observations
            _section(l.irrigationAndObs, [
              _field(
                l.irrigation,
                _irrigationCtl,
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                validator: _validateNonNeg,
              ),
              _field(
                l.observations,
                _observationsCtl,
                keyboard: TextInputType.multiline,
                maxLines: 3,
              ),
            ]),
            const SizedBox(height: 20),

            // Submit
            Center(
              child: FilledButton.icon(
                onPressed: _isSubmitting ? null : () => _submit(cycles),
                icon: _isSubmitting
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(l.saveData),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(
            color: context.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 8),
        ...children.map(
          (c) => Padding(padding: const EdgeInsets.only(bottom: 10), child: c),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? formatters,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    final effectiveFormatters =
        formatters ??
        (keyboard == const TextInputType.numberWithOptions(decimal: true)
            ? [FilteringTextInputFormatter.allow(RegExp(r'^\d*[.,]?\d*'))]
            : keyboard == TextInputType.number
            ? [FilteringTextInputFormatter.digitsOnly]
            : null);

    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      keyboardType: keyboard,
      inputFormatters: effectiveFormatters,
      maxLines: maxLines,
      textInputAction: maxLines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      validator: validator,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      enabled: !_isSubmitting,
    );
  }
}
