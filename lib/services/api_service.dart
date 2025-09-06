import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://antiscam.koyeb.app";

  // ฟังก์ชันกลางสำหรับ parse response
  static Map<String, dynamic> _parseResponse(http.Response response) {
    if (response.statusCode == 200) {
      try {
        return json.decode(response.body) as Map<String, dynamic>;
      } catch (_) {
        throw Exception("❌ Invalid response format");
      }
    } else {
      throw Exception("❌ Request failed [${response.statusCode}] ${response.reasonPhrase}");
    }
  }

  // ✅ ตรวจสอบข้อความ
  static Future<Map<String, dynamic>> checkText(String text) async {
    final response = await http.post(
      Uri.parse("$baseUrl/check"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"text": text}),
    );
    return _parseResponse(response);
  }

  // ✅ เพิ่มเอกสารใหม่
  static Future<Map<String, dynamic>> addDocument(
    String text, {
    String? status,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "text": text.trim(),
        "status": status ?? "ไม่ระบุ",
      }),
    );
    return _parseResponse(response);
  }

  // ✅ ดึงรายการเอกสารทั้งหมด
  static Future<Map<String, dynamic>> getDocuments() async {
    final response = await http.get(Uri.parse("$baseUrl/list"));
    return _parseResponse(response);
  }

  // ✅ ลบเอกสาร (ตามข้อความ)
  static Future<Map<String, dynamic>> deleteDocument(String text) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/delete?text=${Uri.encodeComponent(text.trim())}"),
      headers: {"Content-Type": "application/json"},
    );
    return _parseResponse(response);
  }
}
