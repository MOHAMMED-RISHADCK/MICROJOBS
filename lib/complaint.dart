import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:dio/dio.dart';

import 'package:microjobs/reg.dart';
import 'package:shared_preferences/shared_preferences.dart' show SharedPreferences;

/// 🔹 Complaint Model
class ComplaintModel {
  final String complaint;
  final String? reply;
  final String date;

  ComplaintModel({required this.complaint, this.reply, required this.date});

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      complaint: json['Complaint'] ?? json['complaint'] ?? '',
      reply: json['Reply'] ?? json['reply'],
      date: json['Date'] ?? json['date'] ?? '',
    );
  }
}

class JobComplaintPage extends StatefulWidget {
  const JobComplaintPage({super.key});

  @override
  State<JobComplaintPage> createState() => _JobComplaintPageState();
}

class _JobComplaintPageState extends State<JobComplaintPage> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController complaintController = TextEditingController();

  List<ComplaintModel> complaints = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    fetchComplaints();
  }

  @override
  void dispose() {
    complaintController.dispose();
    super.dispose();
  }

  /// 🔹 Fetch complaints from backend
  Future<void> fetchComplaints() async {
    setState(() => loading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');
      if (loginid == null) {
        debugPrint("⚠️ No login_id found in SharedPreferences");
        return;
      }

      var response = await Dio().get("$baseurl/ComplaintApi/$loginid");
      if (response.statusCode == 200 && response.data is List) {
        List data = response.data;
        setState(() {
          complaints = data.map((e) => ComplaintModel.fromJson(e)).toList();
        });
      } else {
        debugPrint("⚠️ Unexpected response format: ${response.data}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching complaints: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  /// 🔹 Submit a complaint
  Future<void> _submitComplaint() async {
    if (formKey.currentState!.validate()) {
      try {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        int? loginid = prefs.getInt('login_id');
        if (loginid == null) return;

        var dio = Dio();
        var response = await dio.post(
          "$baseurl/ComplaintApi/$loginid",
          data: {'Complaint': complaintController.text.trim()},
        );

        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('✅ Complaint submitted successfully!'),
              backgroundColor: Colors.indigo,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          complaintController.clear();
          fetchComplaints(); // refresh after adding
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Failed to submit complaint: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  /// 🔹 UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 70,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5361FF), Color(0xFF738BFF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          "Complaints & Replies",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.8,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 🔹 Complaint Form
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.indigo.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Form(
                          key: formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.support_agent_rounded,
                                    color: Color(0xFF4E54FF),
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    "Submit a Complaint",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF3A3B7B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                "Describe your concern below. Our admin will respond soon.",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 18),

                              TextFormField(
                                controller: complaintController,
                                maxLines: 5,
                                decoration: InputDecoration(
                                  hintText: "Type your issue here...",
                                  prefixIcon: const Icon(
                                    Icons.feedback_outlined,
                                    color: Color(0xFF4E54FF),
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF8F9FB),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF4E54FF),
                                      width: 1.3,
                                    ),
                                  ),
                                  contentPadding: const EdgeInsets.all(16),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return "Please enter your complaint";
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              Center(
                                child: ElevatedButton.icon(
                                  onPressed: _submitComplaint,
                                  icon: const Icon(Icons.send_rounded),
                                  label: const Text(
                                    "Submit Complaint",
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF4E54FF),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 32,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Text(
                    "Your Complaints & Replies",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF303E7A),
                    ),
                  ),
                  const SizedBox(height: 10),

                  complaints.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.only(top: 40),
                            child: Text(
                              "No complaints yet.",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: complaints.length,
                          itemBuilder: (context, index) {
                            final item = complaints[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.indigo.withOpacity(0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: const [
                                      Icon(Icons.report_problem,
                                          color: Colors.indigo),
                                      SizedBox(width: 8),
                                      Text(
                                        "Complaint",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.indigo,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.complaint.isNotEmpty
                                        ? item.complaint
                                        : 'No complaint text',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const Divider(),
                                  Row(
                                    children: const [
                                      Icon(Icons.reply, color: Colors.green),
                                      SizedBox(width: 8),
                                      Text(
                                        " Reply",
                                        style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.reply ?? '⏳ Awaiting admin response...',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: item.reply == null
                                          ? const Color.fromARGB(115, 69, 66, 66)
                                          : const Color.fromARGB(221, 81, 79, 79),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.bottomRight,
                                    child: Text(
                                      "📅 ${item.date.isNotEmpty ? item.date : 'N/A'}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color.fromARGB(137, 69, 64, 64),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }
}
