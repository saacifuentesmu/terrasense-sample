import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:terrasense/core/backend/backend_providers.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/features/devices/data/csv_utils.dart';
import 'package:terrasense/features/devices/models/cycle.dart';
import 'package:terrasense/features/devices/providers/device_providers.dart';

/// Screen that lets the user pick a cycle and view its CSV data.
///
/// The background sync only downloads the latest cycle per device.
/// When the user selects an older cycle that isn't available locally,
/// it is downloaded on demand from Firebase Storage.
class DataReadScreen extends ConsumerStatefulWidget {
  const DataReadScreen({
    required this.deviceId,
    super.key,
  });

  final String deviceId;

  @override
  ConsumerState<DataReadScreen> createState() => _DataReadScreenState();
}

class _DataReadScreenState extends ConsumerState<DataReadScreen> {
  int? _selectedCycle;
  List<List<String>>? _rows;
  bool _isLoading = false;
  String? _error;

  String get _deviceName {
    final devices = ref.read(deviceListProvider);
    return devices
        .firstWhere(
          (d) => d.id == widget.deviceId,
          orElse: () => devices.first,
        )
        .name;
  }

  Future<void> _loadCycleData(int cycle) async {
    setState(() {
      _selectedCycle = cycle;
      _isLoading = true;
      _error = null;
      _rows = null;
    });

    try {
      // Try reading local file first.
      var data = await CsvUtils.readAll(_deviceName, cycle);

      // If no local file, download from cloud on demand.
      if (data.isEmpty) {
        final downloaded = await _downloadCycle(cycle);
        if (downloaded) {
          data = await CsvUtils.readAll(_deviceName, cycle);
        }
      }

      if (!mounted) return;

      if (data.isEmpty) {
        setState(() {
          _isLoading = false;
          _error = context.l10n.noDataForCycle(cycle);
        });
        return;
      }

      setState(() {
        _rows = data;
        _isLoading = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = context.l10n.errorReading('$e');
      });
    }
  }

  /// Downloads a cycle CSV from Firebase Storage on demand.
  /// Returns true if the download succeeded.
  Future<bool> _downloadCycle(int cycle) async {
    final localPath =
        await CsvUtils.getLocalFilePath(_deviceName, cycle);
    if (localPath == null) return false;

    // Ensure parent directory exists.
    final file = File(localPath);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }

    final fileStore = ref.read(fileStoreProvider);
    final result = await fileStore.downloadCsv(
      localPath,
      _deviceName,
      cycle,
    );
    return result != null;
  }

  @override
  Widget build(BuildContext context) {
    final cyclesAsync =
        ref.watch(deviceCyclesProvider(_deviceName));

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.readTitle(_deviceName)),
      ),
      body: cyclesAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text('${context.l10n.error}: $e'),
        ),
        data: (cycles) {
          if (cycles.isEmpty) {
            return Center(
              child: Text(context.l10n.noCyclesForDevice),
            );
          }

          final sorted = cycles.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          // Auto-load latest cycle on first build.
          if (_selectedCycle == null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _loadCycleData(sorted.first);
            });
          }

          return Column(
            children: [
              _CycleSelector(
                cycles: cycles,
                sortedKeys: sorted,
                selected: _selectedCycle,
                onSelected: _loadCycleData,
              ),
              const Divider(height: 1),
              Expanded(child: _buildDataArea()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDataArea() {
    if (_selectedCycle == null) {
      return Center(child: Text(context.l10n.selectCycle));
    }
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _error!,
            style: const TextStyle(color: Colors.red),
          ),
        ),
      );
    }

    final rows = _rows;
    if (rows == null || rows.isEmpty) {
      return Center(child: Text(context.l10n.noData));
    }

    final headers = rows.first;
    final dataRows = rows.skip(1).toList();

    if (dataRows.isEmpty) {
      return Center(child: Text(context.l10n.headersOnly));
    }

    // Sort by Fecha + Hora if available.
    final fechaIdx = headers.indexOf('Fecha');
    final horaIdx = headers.indexOf('Hora');
    if (fechaIdx >= 0 && horaIdx >= 0) {
      dataRows.sort((a, b) {
        final tsA = _ts(a, fechaIdx, horaIdx);
        final tsB = _ts(b, fechaIdx, horaIdx);
        return tsA.compareTo(tsB);
      });
    }

    return _StickyHeaderTable(
      headers: headers,
      rows: dataRows,
    );
  }

  String _ts(List<String> row, int fi, int hi) {
    final f = fi < row.length ? row[fi] : '';
    final h = hi < row.length ? row[hi] : '';
    return '$f $h';
  }
}

// ---------------------------------------------------------------------------
// Cycle selector
// ---------------------------------------------------------------------------

class _CycleSelector extends StatelessWidget {
  const _CycleSelector({
    required this.cycles,
    required this.sortedKeys,
    required this.selected,
    required this.onSelected,
  });

  final Map<int, Cycle> cycles;
  final List<int> sortedKeys;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        itemCount: sortedKeys.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final num = sortedKeys[index];
          final cycle = cycles[num]!;
          final dateStr =
              DateFormat('yyyy-MM-dd').format(cycle.startDate);

          return ChoiceChip(
            label: Text(
              context.l10n.cycleChip(num, dateStr),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
            selected: selected == num,
            onSelected: (_) => onSelected(num),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sticky-header DataTable
//
// The header row stays pinned at the top while the data rows scroll
// vertically. Both header and body scroll horizontally in sync.
// ---------------------------------------------------------------------------

class _StickyHeaderTable extends StatefulWidget {
  const _StickyHeaderTable({
    required this.headers,
    required this.rows,
  });

  final List<String> headers;
  final List<List<String>> rows;

  @override
  State<_StickyHeaderTable> createState() => _StickyHeaderTableState();
}

class _StickyHeaderTableState extends State<_StickyHeaderTable> {
  final _verticalCtl = ScrollController();
  final _headerHorizontalCtl = ScrollController();
  final _bodyHorizontalCtl = ScrollController();

  @override
  void initState() {
    super.initState();

    // Keep header and body horizontal scroll in sync.
    _bodyHorizontalCtl.addListener(_syncHeaderFromBody);
    _headerHorizontalCtl.addListener(_syncBodyFromHeader);

    // Auto-scroll to bottom (latest entry).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_verticalCtl.hasClients) {
        _verticalCtl.animateTo(
          _verticalCtl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _syncHeaderFromBody() {
    if (_headerHorizontalCtl.hasClients &&
        _headerHorizontalCtl.offset != _bodyHorizontalCtl.offset) {
      _headerHorizontalCtl.jumpTo(_bodyHorizontalCtl.offset);
    }
  }

  void _syncBodyFromHeader() {
    if (_bodyHorizontalCtl.hasClients &&
        _bodyHorizontalCtl.offset != _headerHorizontalCtl.offset) {
      _bodyHorizontalCtl.jumpTo(_headerHorizontalCtl.offset);
    }
  }

  @override
  void dispose() {
    _bodyHorizontalCtl.removeListener(_syncHeaderFromBody);
    _headerHorizontalCtl.removeListener(_syncBodyFromHeader);
    _verticalCtl.dispose();
    _headerHorizontalCtl.dispose();
    _bodyHorizontalCtl.dispose();
    super.dispose();
  }

  static const _colSpacing = 12.0;
  static const _headerStyle = TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 13,
  );
  static const _cellStyle = TextStyle(fontSize: 12);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Sticky header row
        ColoredBox(
          color: colorScheme.surfaceContainerHighest,
          child: SingleChildScrollView(
            controller: _headerHorizontalCtl,
            scrollDirection: Axis.horizontal,
            child: _buildRow(
              widget.headers,
              style: _headerStyle,
              padding: const EdgeInsets.symmetric(
                vertical: 10,
                horizontal: 8,
              ),
            ),
          ),
        ),
        const Divider(height: 1),
        // Scrollable body
        Expanded(
          child: SingleChildScrollView(
            controller: _verticalCtl,
            child: SingleChildScrollView(
              controller: _bodyHorizontalCtl,
              scrollDirection: Axis.horizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final row in widget.rows)
                    _buildRow(
                      row,
                      style: _cellStyle,
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 8,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
    List<String> cells, {
    required TextStyle style,
    required EdgeInsets padding,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < widget.headers.length; i++)
          Container(
            width: _colWidth(i),
            padding: padding,
            child: Text(
              i < cells.length ? cells[i] : '',
              style: style,
            ),
          ),
      ],
    );
  }

  /// Fixed column widths — wider for text-heavy columns.
  double _colWidth(int index) {
    final header = index < widget.headers.length
        ? widget.headers[index]
        : '';
    if (header == 'Observaciones') return 160;
    if (header == 'Fecha') return 100;
    return 65 + _colSpacing;
  }
}
