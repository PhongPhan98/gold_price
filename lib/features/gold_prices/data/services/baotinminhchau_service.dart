import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/models/gold_price_entry.dart';
import '../../../../core/network/gold_price_exception.dart';
import '../../../../core/network/network_constants.dart';
import '../../../../core/utils/date_time_formatter.dart';

class BaoTinMinhChauService {
  Future<List<GoldPriceEntry>> fetchPrices() async {
    try {
      final response = await http
          .get(
            Uri.parse(
              'https://api-finance-t19.24hmoney.vn/v1/web/world-stock/gold-price/all',
            ),
          )
          .timeout(NetworkConstants.requestTimeout);

      if (response.statusCode != 200) {
        throw GoldPriceException(
          'Không thể tải dữ liệu BTMC (mã ${response.statusCode}).',
        );
      }

      final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
      final dataList = jsonResponse['data'] as List<dynamic>? ?? [];

      return dataList
          .whereType<Map<String, dynamic>>()
          .where((row) => row['company_key'] == 'bao-tin-minh-chau')
          .map((row) {
            return GoldPriceEntry(
              name: row['company']?.toString() ?? 'Unknown',
              buyPrice: row['buy_price_today']?.toString() ?? '0',
              sellPrice: row['sell_price_today']?.toString() ?? '0',
              updatedAt: _formatTimestamp(row['time_crawl']),
              buyChange: row['buy_change']?.toString(),
              sellChange: row['sell_change']?.toString(),
              buyChangePercent: row['percent_buy']?.toString(),
              sellChangePercent: row['percent_sell']?.toString(),
            );
          })
          .toList();
    } on GoldPriceException {
      rethrow;
    } catch (_) {
      throw const GoldPriceException(
        'Không thể kết nối tới nguồn giá vàng BTMC. Vui lòng thử lại.',
      );
    }
  }

  String _formatTimestamp(Object? timestamp) {
    final seconds = int.tryParse(timestamp?.toString() ?? '');
    if (seconds == null) {
      return 'Unknown';
    }

    return DateTimeFormatter.ddMMyyyyHHmm(
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000),
    );
  }
}
