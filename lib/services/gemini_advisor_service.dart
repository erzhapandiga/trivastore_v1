import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/dummy_data.dart';
import '../models/product.dart';
import '../theme/app_theme.dart';

class AdvisorReply {
  const AdvisorReply({
    required this.text,
    required this.recommendedProducts,
    required this.isLiveGemini,
    this.interactionId,
  });

  final String text;
  final List<IPhoneProduct> recommendedProducts;
  final bool isLiveGemini;
  final String? interactionId;
}

/// Calls the Gemini Interactions API (`POST /v1/interactions`) using
/// `gemini-4-hydrogen` with stateful `previous_interaction_id` support.
/// When no API key is configured, provides a smart catalog-aware demo fallback.
class GeminiAdvisorService {
  GeminiAdvisorService({http.Client? client})
      : _client = client ?? http.Client();

  static const String _interactionsEndpoint =
      'https://generativelanguage.googleapis.com/v1/interactions';
  static const String modelName = 'gemini-4-hydrogen';

  final http.Client _client;

  String _buildCatalogSystemInstruction() {
    final buffer = StringBuffer()
      ..writeln(
        'Kamu adalah TRIVA AI Advisor, asisten ahli iPhone pre-owned tersertifikasi di aplikasi TRIVASTORE (Indonesia).',
      )
      ..writeln(
        'Tugasmu membantu pembeli memilih atau membandingkan iPhone second berkualitas dari katalog resmi TRIVASTORE di bawah ini.',
      )
      ..writeln(
        'Jawab dengan bahasa Indonesia yang ringkas, jujur, ramah, dan terstruktur (poin singkat).',
      )
      ..writeln(
        'Setiap kali merekomendasikan unit spesifik dari katalog, sertakan tag [REC:<product_id>] di akhir paragraf agar aplikasi menampilkan kartu produk interaktif (maksimal 3 tag).',
      )
      ..writeln(
        'Semua unit TRIVASTORE bergaransi 30 hari pengembalian, lulus 32 titik QC, 100% original Apple, dan gratis ongkir COD.',
      )
      ..writeln('\nKATALOG TRIVASTORE SAAT INI:');

    for (final p in DummyData.products) {
      buffer.writeln(
        '- id=${p.id} | ${p.name} | Harga=${formatRupiah(p.price)} | Grade=${p.grade} | Battery=${p.batteryHealth}% | Chip=${p.chipset} | Layar=${p.displaySize} | Kamera=${p.cameraSummary} | Catatan=${p.conditionNote}',
      );
    }
    return buffer.toString();
  }

  Future<AdvisorReply> askAdvisor({
    required String prompt,
    required String apiKey,
    String? previousInteractionId,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 550));
      return _buildOfflineDemoReply(prompt);
    }

    final payload = <String, dynamic>{
      'model': modelName,
      'input': prompt,
      'system_instruction': _buildCatalogSystemInstruction(),
      'generation_config': {'max_output_tokens': 700},
      if (previousInteractionId != null && previousInteractionId.isNotEmpty)
        'previous_interaction_id': previousInteractionId,
    };

    final response = await _client.post(
      Uri.parse(_interactionsEndpoint),
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': trimmedKey,
      },
      body: jsonEncode(payload),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String message = 'Gagal terhubung ke Gemini API (${response.statusCode}).';
      try {
        final errJson = jsonDecode(response.body) as Map<String, dynamic>;
        final errObj = errJson['error'] as Map<String, dynamic>?;
        if (errObj != null && errObj['message'] is String) {
          message = errObj['message'] as String;
        }
      } catch (_) {}
      throw Exception(message);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final interactionId = data['id'] as String?;
    final rawText = _extractTextFromSteps(data['steps']);

    final recommendations = _extractRecommendations(rawText);
    final cleanedText =
        rawText.replaceAll(RegExp(r'\[REC:[^\]]+\]'), '').trim();

    return AdvisorReply(
      text: cleanedText.isEmpty
          ? 'Maaf, belum ada respons teks dari Gemini.'
          : cleanedText,
      recommendedProducts: recommendations,
      isLiveGemini: true,
      interactionId: interactionId,
    );
  }

  String _extractTextFromSteps(dynamic stepsRaw) {
    if (stepsRaw is! List) return '';
    final buffer = StringBuffer();
    for (final step in stepsRaw) {
      if (step is! Map<String, dynamic>) continue;
      if (step['type'] != 'model_output') continue;
      final content = step['content'];
      if (content is! List) continue;
      for (final part in content) {
        if (part is Map<String, dynamic> &&
            part['type'] == 'text' &&
            part['text'] is String) {
          if (buffer.isNotEmpty) buffer.writeln();
          buffer.write(part['text'] as String);
        }
      }
    }
    return buffer.toString().trim();
  }

  List<IPhoneProduct> _extractRecommendations(String text) {
    final matches = RegExp(r'\[REC:([a-zA-Z0-9\-_]+)\]').allMatches(text);
    final found = <IPhoneProduct>[];
    final seenIds = <String>{};

    for (final m in matches) {
      final id = m.group(1);
      if (id == null || seenIds.contains(id)) continue;
      final product = DummyData.products.where((p) => p.id == id).firstOrNull;
      if (product != null) {
        found.add(product);
        seenIds.add(id);
      }
    }

    if (found.isEmpty) {
      final lower = text.toLowerCase();
      for (final p in DummyData.products) {
        if (lower.contains(p.series.toLowerCase()) && !seenIds.contains(p.id)) {
          found.add(p);
          seenIds.add(p.id);
          if (found.length >= 2) break;
        }
      }
    }
    return found.take(3).toList();
  }

  AdvisorReply _buildOfflineDemoReply(String prompt) {
    final q = prompt.toLowerCase();

    if (q.contains('7') || q.contains('6') || q.contains('budget') || q.contains('murah')) {
      final p13 = DummyData.products.firstWhere((p) => p.id == 'ip13-128-mid');
      final p13Pro = DummyData.products.firstWhere((p) => p.id == 'ip13pro-128-blk');
      final p14 = DummyData.products.firstWhere((p) => p.id == 'ip14-128-slv');
      return AdvisorReply(
        text:
            'Untuk budget Rp 5–7 jutaan di TRIVASTORE, ini 3 opsi paling worth it:\n'
            '• iPhone 13 128GB (${formatRupiah(p13.price)}) — Battery 89%, paling hemat untuk harian.\n'
            '• iPhone 13 Pro 128GB (${formatRupiah(p13Pro.price)}) — Layar 120Hz ProMotion + Triple Camera Grade A.\n'
            '• iPhone 14 128GB (${formatRupiah(p14.price)}) — Photonic Engine & usia dukungan iOS lebih panjang.\n\n'
            'Tips: Masukkan Gemini API Key lewat ikon kunci di kanan atas untuk konsultasi interaktif real-time dengan Gemini 4 Hydrogen.',
        recommendedProducts: [p13Pro, p14, p13],
        isLiveGemini: false,
      );
    }

    if (q.contains('kamera') || q.contains('foto') || q.contains('pro') || q.contains('baterai')) {
      final p15Pro = DummyData.products.firstWhere((p) => p.id == 'ip15pro-256-nat');
      final p14Pro = DummyData.products.firstWhere((p) => p.id == 'ip14pro-256-prp');
      return AdvisorReply(
        text:
            'Kalau prioritasmu kamera Pro & baterai awet:\n'
            '• iPhone 15 Pro 256GB (${formatRupiah(p15Pro.price)}) — Battery Health 96%, bodi Titanium ringan, chip A17 Pro & video Log.\n'
            '• iPhone 14 Pro 256GB (${formatRupiah(p14Pro.price)}) — Battery Health 91%, kamera utama 48MP ProRAW + Dynamic Island.',
        recommendedProducts: [p15Pro, p14Pro],
        isLiveGemini: false,
      );
    }

    if (q.contains('16') || q.contains('baru') || q.contains('terbaru')) {
      final p16 = DummyData.products.firstWhere((p) => p.id == 'ip16-128-ult');
      final p15 = DummyData.products.firstWhere((p) => p.id == 'ip15-128-blk');
      return AdvisorReply(
        text:
            'Untuk seri terbaru dengan kondisi like-new:\n'
            '• iPhone 16 Basic 128GB Ultramarine (${formatRupiah(p16.price)}) — Battery Health 99%, chip A18 siap Apple Intelligence & Camera Control.\n'
            '• iPhone 15 128GB Black (${formatRupiah(p15.price)}) — Battery Health 95%, sudah USB-C & Dynamic Island dengan harga lebih hemat.',
        recommendedProducts: [p16, p15],
        isLiveGemini: false,
      );
    }

    final p13Pro = DummyData.products.firstWhere((p) => p.id == 'ip13pro-128-blk');
    final p14 = DummyData.products.firstWhere((p) => p.id == 'ip14-128-slv');
    return AdvisorReply(
      text:
          'Halo! Saya TRIVA AI Advisor. Berdasarkan stok Grade A terlaris saat ini:\n'
          '• iPhone 13 Pro 128GB Black (${formatRupiah(p13Pro.price)}) — Favorit dengan layar 120Hz ProMotion.\n'
          '• iPhone 14 128GB Silver (${formatRupiah(p14.price)}) — Desain modern dengan Battery Health 87%.\n\n'
          'Ceritakan budget atau kebutuhanmu (kamera, gaming, atau baterai), atau tap ikon kunci di kanan atas untuk mengaktifkan Live Gemini 4 Hydrogen API.',
      recommendedProducts: [p13Pro, p14],
      isLiveGemini: false,
    );
  }
}
