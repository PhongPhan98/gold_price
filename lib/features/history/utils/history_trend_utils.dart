import '../models/price_history_point.dart';

class HistoryTrendUtils {
  static String buildTrendInsight(List<PriceHistoryPoint> points) {
    if (points.length < 2) {
      return 'Chưa đủ dữ liệu để phân tích xu hướng.';
    }

    final first = points.first.value;
    final last = points.last.value;
    final delta = last - first;
    final deltaPercent = first == 0 ? 0 : (delta / first) * 100;

    final movement =
        delta > 0
            ? 'tăng'
            : delta < 0
            ? 'giảm'
            : 'đi ngang';

    return 'Xu hướng đang $movement ${delta.abs().toStringAsFixed(1)} (${deltaPercent.abs().toStringAsFixed(2)}%) so với đầu kỳ.';
  }
}
