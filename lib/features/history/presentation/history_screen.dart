import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/models/provider_summary.dart';
import '../models/history_range.dart';
import '../models/price_history_point.dart';
import '../utils/history_provider_utils.dart';
import '../utils/history_sample_generator.dart';
import '../utils/history_trend_utils.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.summaries});

  final List<ProviderSummary> summaries;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final List<ProviderSummary> _providers;

  int _selectedProviderIndex = 0;
  HistoryRange _selectedRange = HistoryRange.sevenDays;

  @override
  void initState() {
    super.initState();
    _providers = HistoryProviderUtils.ensureProviders(widget.summaries);
  }

  void _onRangeChanged(HistoryRange? value) {
    if (value == null) {
      return;
    }

    setState(() {
      _selectedRange = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedProvider = _providers[_selectedProviderIndex];
    final providerName = selectedProvider.title;
    final baseValue = HistoryProviderUtils.resolveBaseValue(selectedProvider);
    final sampleHistory = HistorySampleGenerator.generateFromBase(
      baseValue: baseValue,
      prefixLabel: 'D',
      range: _selectedRange,
    );
    final insight = HistoryTrendUtils.buildTrendInsight(sampleHistory);
    const valueBullets = [
      'So sánh diễn biến giá theo nhiều khoảng thời gian.',
      'Theo dõi xu hướng tăng, giảm và mức biến động.',
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử giá')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lịch sử và xu hướng',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Chọn nhà cung cấp và khoảng thời gian để xem xu hướng giá.',
                    style: TextStyle(color: Colors.white70, height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    dropdownColor: Colors.black87,
                    key: ValueKey(_selectedProviderIndex),
                    decoration: const InputDecoration(
                      labelText: 'Nhà cung cấp',
                    ),
                    style: const TextStyle(color: Colors.white),
                    items:
                        _providers.asMap().entries.map((entry) {
                          return DropdownMenuItem<int>(
                            value: entry.key,
                            child: Text(entry.value.title),
                          );
                        }).toList(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }
                      setState(() {
                        _selectedProviderIndex = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<HistoryRange>(
                    dropdownColor: Colors.black87,
                    key: ValueKey(_selectedRange),
                    decoration: const InputDecoration(
                      labelText: 'Khoảng thời gian',
                    ),
                    style: const TextStyle(color: Colors.white),
                    items:
                        HistoryRange.values.map((range) {
                          return DropdownMenuItem<HistoryRange>(
                            value: range,
                            child: Text(range.label),
                          );
                        }).toList(),
                    onChanged: _onRangeChanged,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Nguồn: $providerName • Dải: ${_selectedRange.label}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Xem đầy đủ dữ liệu mẫu trong các mốc 7, 30 hoặc 90 ngày.',
                    style: TextStyle(color: Colors.white70, height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  ...valueBullets.map((bullet) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: Colors.greenAccent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              bullet,
                              style: const TextStyle(
                                color: Colors.white70,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Insight xu hướng',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    insight,
                    style: const TextStyle(
                      color: Colors.greenAccent,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _HistoryPreviewCard(points: sampleHistory),
        ],
      ),
    );
  }
}

class _HistoryPreviewCard extends StatelessWidget {
  const _HistoryPreviewCard({required this.points});

  final List<PriceHistoryPoint> points;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dữ liệu lịch sử',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...points.map((point) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 58,
                      child: Text(
                        point.label,
                        style: const TextStyle(color: Colors.white60),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: ((point.value % 100000000) / 100000000)
                              .clamp(0.15, 1.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.greenAccent,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      point.value.toStringAsFixed(0),
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
