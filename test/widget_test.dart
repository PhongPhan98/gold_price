import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gia_vang_hom_nay/main.dart';

void main() {
  testWidgets('home screen shows main product actions', (tester) async {
    await tester.pumpWidget(const GoldPriceApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byIcon(Icons.compare_arrows), findsWidgets);
    expect(find.text('So sánh nhanh'), findsWidgets);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pump();

    expect(find.text('Cảnh báo giá'), findsOneWidget);
    expect(find.text('So sánh nhanh'), findsWidgets);
    expect(find.text('Lịch sử giá'), findsOneWidget);
    expect(find.text('Portfolio vàng'), findsNothing);
    expect(find.text('Nâng cấp Premium'), findsNothing);
  });
}
