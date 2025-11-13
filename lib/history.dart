import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:microjobs/reg.dart';
import 'package:shared_preferences/shared_preferences.dart';


class ApplyHistoryPage extends StatefulWidget {
  const ApplyHistoryPage({super.key});

  @override
  State<ApplyHistoryPage> createState() => _ApplyHistoryPageState();
}

class _ApplyHistoryPageState extends State<ApplyHistoryPage>
    with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> appliedJobs = [];
  bool loading = false;

  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();

    fetchAppliedJobs(); // 🔹 Fetch data from API
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 🔹 Fetch Applied Jobs from API
  Future<void> fetchAppliedJobs() async {
    setState(() => loading = true);
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      int? loginid = prefs.getInt('login_id');
      if (loginid == null) {
        debugPrint("⚠️ Login ID not found");
        return;
      }

      var response = await Dio().get("$baseurl/RequestApi/$loginid");
print(response.data);
      if (response.statusCode == 200 && response.data is List) {
        List jobs = response.data;
        setState(() {
          appliedJobs = jobs.map<Map<String, dynamic>>((e) {
            return {
              "Jobrole": e["role"] ?? "No Title",
              "Fullname": e["Fullname"] ?? "Unknown Company",
              "Date": e["Date"] ?? "N/A",
              "Status": e["Status"] ?? "Pending",
             
            };
          }).toList();
        });
      } else {
        debugPrint("⚠️ Unexpected data format: ${response.data}");
      }
    } catch (e) {
      debugPrint("❌ Error fetching apply history: $e");
    } finally {
      setState(() => loading = false);
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "accepted":
        return const Color.fromARGB(255, 56, 172, 60);
      case "reject":
        return const Color.fromARGB(255, 249, 56, 56);
      default:
        return const Color.fromARGB(255, 247, 157, 40);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          height: 80,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4B6CB7), Color(0xFF182848)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 3),
                blurRadius: 32,
              ),
            ],
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(14),
              bottomRight: Radius.circular(14),
            ),
          ),
          child: SafeArea(
            child: Center(
              child: const Text(
                "Apply History",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF5F7FA), Color(0xFFE4EBF1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          image: DecorationImage(
            image: NetworkImage(
              "https://images.unsplash.com/photo-1504384308090-c894fdcc538d?auto=format&fit=crop&w=1500&q=80",
            ),
            fit: BoxFit.cover,
            opacity: 0.12,
          ),
        ),
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : appliedJobs.isEmpty
                ? const Center(
                    child: Text(
                      "No applied jobs found.",
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : FadeTransition(
                    opacity: _fadeAnimation,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 130, 12, 24),
                      itemCount: appliedJobs.length,
                      itemBuilder: (context, index) {
                        final job = appliedJobs[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration:
                              Duration(milliseconds: 500 + (index * 150)),
                          builder: (context, value, child) => Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 40 * (1 - value)),
                              child: child,
                            ),
                          ),
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.93),
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12.withOpacity(0.15),
                                  blurRadius: 12,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                              border: Border.all(
                                color: _getStatusColor(job["Status"])
                                    .withOpacity(0.25),
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  // Container(
                                  //   decoration: BoxDecoration(
                                  //     borderRadius: BorderRadius.circular(14),
                                  //     color: Colors.grey.shade100,
                                  //   ),
                                  //   padding: const EdgeInsets.all(10),
                                  //   child: Image.network(
                                  //     job["logo"],
                                  //     height: 45,
                                  //     width: 45,
                                  //   ),
                                  // ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          job["Jobrole"],
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          job["Fullname"],
                                          style: const TextStyle(
                                              fontSize: 16,fontWeight: FontWeight.w700,
                                              color: Color.fromARGB(137, 56, 56, 56)),
                                        ),
                                        const SizedBox(height: 6),
                                        
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 5),
                                        decoration: BoxDecoration(
                                          color:
                                              _getStatusColor(job["Status"])
                                                  .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          job["Status"],
                                          style: TextStyle(
                                            color:
                                                _getStatusColor(job["Status"]),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                     Text(
  "📅 ${job["Date"]?.isNotEmpty == true ? job["Date"] : "N/A"}",
  style: const TextStyle(
    fontSize: 12,
    color: Color.fromARGB(255, 97, 95, 95),
  ),
),

                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}
