import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trivastore/main.dart';
import 'package:trivastore/services/gemini_advisor_service.dart';
import 'package:trivastore/state/app_state.dart';

void main() {
  testWidgets('Onboarding navigates to Sign In and MainShell', (tester) async {
    await tester.pumpWidget(const TrivaStoreApp());

    expect(find.text('Welcome To\nTRIVA STORE'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);

    await tester.tap(find.text('LOGIN'));
    await tester.pumpAndSettle();

    expect(find.text('TRIVASTORE'), findsWidgets);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Notifikasi'), findsOneWidget);
    expect(find.text('Akun'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Produk Unggulan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Produk Unggulan'), findsOneWidget);

    // Switch to Keranjang and open Checkout bottom sheet
    await tester.tap(find.text('Keranjang'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout Sekarang'), findsOneWidget);

    await tester.tap(find.text('Checkout Sekarang'));
    await tester.pumpAndSettle();
    expect(find.text('Ongkos Kirim (COD)'), findsOneWidget);
    expect(find.text('BUAT PESANAN'), findsOneWidget);
  });

  test('TrivaStoreState calculates checked cart totals accurately', () {
    final state = TrivaStoreState();
    final initialTotal = state.selectedCartSubtotal;
    expect(initialTotal, 7490000 + 6299000);
    expect(state.totalCartBadgeCount, 2);

    state.toggleCartSelection(state.cartItems.first.id);
    expect(state.selectedCartSubtotal, 6299000);

    state.completeCheckout();
    expect(state.cartItems.length, 1);
    expect(state.ordersCount, 13);
  });

  test('GeminiAdvisorService parses Interactions API v1 response & REC tags',
      () async {
    final mockClient = MockClient((request) async {
      expect(
        request.url.toString(),
        'https://generativelanguage.googleapis.com/v1/interactions',
      );
      expect(request.headers['x-goog-api-key'], 'test-key');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['model'], 'gemini-4-hydrogen');

      return http.Response(
        jsonEncode({
          'id': 'inter_123',
          'status': 'completed',
          'steps': [
            {
              'type': 'model_output',
              'content': [
                {
                  'type': 'text',
                  'text':
                      'Pilihan terbaik untuk budgetmu adalah iPhone 13 Pro 128GB Black! [REC:ip13pro-128-blk]',
                }
              ],
            }
          ],
        }),
        200,
      );
    });

    final service = GeminiAdvisorService(client: mockClient);
    final reply = await service.askAdvisor(
      prompt: 'Budget 6 jutaan',
      apiKey: 'test-key',
    );

    expect(reply.isLiveGemini, isTrue);
    expect(reply.interactionId, 'inter_123');
    expect(reply.text, contains('iPhone 13 Pro 128GB Black'));
    expect(reply.text, isNot(contains('[REC:')));
    expect(reply.recommendedProducts.length, 1);
    expect(reply.recommendedProducts.first.id, 'ip13pro-128-blk');
  });
}
