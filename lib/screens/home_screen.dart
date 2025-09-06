import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'insert_record_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController _controller = TextEditingController();
  String result = "";
  Map<String, dynamic>? matchedDoc; // ✅ เก็บทั้ง text + status

  /// ✅ normalize สำหรับเปรียบเทียบ
  String _normalize(String text) {
    return text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  void _checkText() async {
    final input = _controller.text.trim();

    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❗ กรุณากรอกข้อความก่อนตรวจสอบ")),
      );
      return;
    }

    try {
      final res = await ApiService.getDocuments(); // ✅ ดึงเอกสารทั้งหมด
      final docs = res['documents'] as List? ?? [];

      final normalizedInput = _normalize(input);

      // ✅ หาว่ามีเอกสารที่ตรง 100% หรือไม่
      final found = docs.cast<Map<String, dynamic>>().firstWhere(
            (doc) => _normalize(doc['text'].toString()) == normalizedInput,
            orElse: () => {},
          );

      setState(() {
        if (found.isNotEmpty) {
          matchedDoc = found;
          result =
              "✅ พบข้อความนี้ในระบบ (ตรง 100%)\nสถานะ: ${matchedDoc?['status'] ?? "-"}";
        } else {
          matchedDoc = null;
          result = "ℹ️ ไม่พบเอกสารที่ตรงกันในระบบ";
        }
      });
    } catch (e) {
      setState(() {
        result = "❌ Error: $e";
        matchedDoc = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool found = matchedDoc != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Document Checker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "เพิ่มข้อมูลใหม่",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InsertRecordPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "กรอกข้อความเพื่อตรวจสอบ",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _checkText,
              icon: const Icon(Icons.search),
              label: const Text("ตรวจสอบ"),
            ),
            const SizedBox(height: 20),

            if (result.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ✅ แสดงผลสรุป
                  Card(
                    color: (matchedDoc?['status']?.toString().contains("ติด") ?? false)
                        ? Colors.red[50]
                        : (matchedDoc != null
                            ? Colors.green[50]
                            : Colors.grey[200]),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        result,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: (matchedDoc?['status']?.toString().contains("ติด") ?? false)
                              ? Colors.red
                              : (matchedDoc != null
                                  ? Colors.green
                                  : Colors.black87),
                        ),
                      ),
                    ),
                  ),

                  // ✅ รายละเอียดเพิ่มเติม
                  if (found) ...[
                    const SizedBox(height: 12),
                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "📄 เอกสารที่ตรงกัน:",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(matchedDoc?['text'] ?? "",
                                style: const TextStyle(fontSize: 14)),
                            const SizedBox(height: 12),
                            Text(
                              matchedDoc?['status'] ?? "-",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: (matchedDoc?['status']
                                            ?.toString()
                                            .contains("ติด") ??
                                        false)
                                    ? Colors.red
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]
                ],
              ),
          ],
        ),
      ),
    );
  }
}
