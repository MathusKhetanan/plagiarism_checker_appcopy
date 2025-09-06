import 'package:flutter/material.dart';
import '../services/api_service.dart';

class InsertRecordPage extends StatefulWidget {
  const InsertRecordPage({super.key});

  @override
  State<InsertRecordPage> createState() => _InsertRecordPageState();
}

class _InsertRecordPageState extends State<InsertRecordPage> {
  final TextEditingController _textInputCtrl = TextEditingController();
  String _pickedFlag = "✅ ไม่ติดลิขสิทธิ์";
  List<Map<String, dynamic>> _items = [];
  bool _busy = true; // โหลดข้อมูล
  bool _saving = false; // เพิ่ม/ลบกำลังทำงานอยู่

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  // ✅ โหลดข้อมูลจาก API
  Future<void> _fetchData() async {
    try {
      setState(() => _busy = true);

      final res = await ApiService.getDocuments();
      final docs = res['documents'];

      final items = (docs != null && docs is List)
          ? docs.map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : <Map<String, dynamic>>[];

      setState(() {
        _items = items;
        _busy = false;
      });
    } catch (e) {
      setState(() {
        _items = [];
        _busy = false;
      });
      _showSnackBar("❌ โหลดข้อมูลล้มเหลว: $e", Colors.red);
    }
  }

  @override
  void dispose() {
    _textInputCtrl.dispose();
    super.dispose();
  }

  // ✅ เพิ่มข้อมูล
  Future<void> _saveRecord() async {
    final text = _textInputCtrl.text.trim();

    if (text.isEmpty) {
      _showSnackBar("❗ กรุณากรอกข้อความก่อนบันทึก", Colors.orange);
      return;
    }

    if (_items.any((doc) => (doc["text"] ?? "").toString().trim() == text)) {
      _showSnackBar("⚠️ ข้อความนี้มีอยู่แล้วในระบบ", Colors.red);
      return;
    }

    try {
      setState(() => _saving = true);

      final res = await ApiService.addDocument(text, status: _pickedFlag);

      // ✅ backend ต้อง return id มาด้วย
      final newDoc = {
        "id": res["id"],
        "text": text,
        "status": _pickedFlag,
      };

      setState(() {
        _items.add(newDoc);
        _saving = false;
      });

      _textInputCtrl.clear();
      _showSnackBar("✅ บันทึกข้อมูลสำเร็จ", Colors.green);
    } catch (e) {
      setState(() => _saving = false);
      _showSnackBar("❌ บันทึกข้อมูลล้มเหลว: $e", Colors.red);
    }
  }

  // ✅ ลบข้อมูลด้วย id
  Future<void> _removeRecord(String id, String text) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("ยืนยันการลบ"),
        content: Text("คุณต้องการลบข้อมูลนี้หรือไม่?\n\n$text"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("ยกเลิก"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("ลบ"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      setState(() => _saving = true);

      final res = await ApiService.deleteDocument(id);

      if (res["message"].toString().contains("สำเร็จ")) {
        setState(() {
          _items.removeWhere((doc) => doc["id"].toString() == id.toString());
          _saving = false;
        });
        _showSnackBar("✅ ลบข้อมูลสำเร็จ", Colors.green);
      } else {
        setState(() => _saving = false);
        _showSnackBar("⚠️ ${res["message"]}", Colors.orange);
      }
    } catch (e) {
      setState(() => _saving = false);
      _showSnackBar("❌ การลบล้มเหลว: $e", Colors.red);
    }
  }

  void _showSnackBar(String message, Color bgColor) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(message), backgroundColor: bgColor),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("เพิ่มข้อมูลใหม่"),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // ✅ ช่องกรอกข้อความ
                TextField(
                  controller: _textInputCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "ข้อความ",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ เลือกสถานะ
                Row(
                  children: [
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text("✅ ไม่ติดลิขสิทธิ์"),
                        value: "✅ ไม่ติดลิขสิทธิ์",
                        groupValue: _pickedFlag,
                        onChanged: (value) =>
                            setState(() => _pickedFlag = value!),
                      ),
                    ),
                    Expanded(
                      child: RadioListTile<String>(
                        title: const Text("⚠️ ติดลิขสิทธิ์"),
                        value: "⚠️ ติดลิขสิทธิ์",
                        groupValue: _pickedFlag,
                        onChanged: (value) =>
                            setState(() => _pickedFlag = value!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ✅ ปุ่มบันทึก
                ElevatedButton.icon(
                  onPressed: _saving ? null : _saveRecord,
                  icon: const Icon(Icons.add),
                  label: const Text("บันทึกข้อมูล"),
                ),
                const SizedBox(height: 20),

                // ✅ ตารางข้อมูล
                Expanded(
                  child: _busy
                      ? const Center(child: CircularProgressIndicator())
                      : _items.isEmpty
                          ? const Center(child: Text("ยังไม่มีข้อมูลในระบบ"))
                          : Scrollbar(
                              thumbVisibility: true,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: DataTable(
                                    headingRowColor: MaterialStateProperty.all(
                                      Colors.indigo.shade100,
                                    ),
                                    border: TableBorder.all(color: Colors.grey),
                                    columns: const [
                                      DataColumn(label: Text("ข้อความ")),
                                      DataColumn(label: Text("สถานะ")),
                                      DataColumn(label: Text("จัดการ")),
                                    ],
                                    rows: _items
                                        .map(
                                          (doc) => DataRow(
                                            cells: [
                                              DataCell(Text(doc["text"].toString())),
                                              DataCell(Text(doc["status"].toString())),
                                              DataCell(
                                                IconButton(
                                                  icon: const Icon(Icons.delete,
                                                      color: Colors.red),
                                                  onPressed: _saving
                                                      ? null
                                                      : () {
                                                          _removeRecord(
                                                            doc["id"].toString(),
                                                            doc["text"].toString(),
                                                          );
                                                        },
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ),
                              ),
                            ),
                ),
              ],
            ),
          ),

          if (_saving)
            Container(
              color: Colors.black45,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
