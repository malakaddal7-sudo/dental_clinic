import 'package:flutter/material.dart';
import 'doctor_colors.dart';
import 'add_appointment_screen.dart';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<String?> uploadToCloudinaryWeb(
  Uint8List fileBytes,
  String fileName,
) async {
  final url = Uri.parse(
    "https://api.cloudinary.com/v1_1/dsd8zea8q/auto/upload",
  );

  final request = http.MultipartRequest('POST', url)
    ..fields['upload_preset'] = 'doctor_license'
    ..files.add(
      http.MultipartFile.fromBytes('file', fileBytes, filename: fileName),
    );

  final response = await request.send();
  final resBody = await response.stream.bytesToString();

  print("STATUS: ${response.statusCode}");
  print("BODY: $resBody");

  if (response.statusCode == 200) {
    final match = RegExp(r'"secure_url":"(.*?)"').firstMatch(resBody);
    return match?.group(1);
  }

  return null;
}

class PatientDetailScreen extends StatefulWidget {
  final String name;
  final String initials;
  final Color avatarColor;

  const PatientDetailScreen({
    super.key,
    required this.name,
    required this.initials,
    required this.avatarColor,
  });

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _loading = true;

  // Medical record data
  final List<Map<String, dynamic>> _diagnoses = [
    {
      'title': 'Gingivitis',
      'date': '10 Mar 2026',
      'notes': 'Mild inflammation, prescribed mouthwash.',
    },
    {
      'title': 'Cavity (Tooth #14)',
      'date': '02 Jan 2026',
      'notes': 'Composite filling applied.',
    },
  ];

  final List<Map<String, dynamic>> _appointments = [
    {
      'type': 'Cleaning',
      'date': '15 May 2026',
      'time': '09:30',
      'status': 'Upcoming',
    },
    {
      'type': 'Root Canal',
      'date': '10 Mar 2026',
      'time': '11:00',
      'status': 'Completed',
    },
  ];

  final List<String> _xrayImages = [
    'https://upload.wikimedia.org/wikipedia/commons/thumb/6/6e/Bitewing_xray.jpg/320px-Bitewing_xray.jpg',
    'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7e/Periapical_x-ray.jpg/320px-Periapical_x-ray.jpg',
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: DC.text,
            size: 18,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Patient Record',
          style: TextStyle(color: DC.text, fontWeight: FontWeight.bold),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: DC.border),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded, color: DC.green),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddAppointmentScreen(patientName: widget.name),
              ),
            ),
            tooltip: 'Add Appointment',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: DC.green))
          : Column(
              children: [
                _buildHeader(),
                TabBar(
                  controller: _tabs,
                  indicatorColor: DC.green,
                  labelColor: DC.green,
                  unselectedLabelColor: DC.textSub,
                  indicatorWeight: 2,
                  labelStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Info'),
                    Tab(text: 'Diagnosis'),
                    Tab(text: 'X-Ray'),
                    Tab(text: 'Apts'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      _buildInfoTab(),
                      _buildDiagnosisTab(),
                      _buildXRayTab(),
                      _buildAppointmentsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Hero(
            tag: 'patient_${widget.name}',
            child: CircleAvatar(
              radius: 35,
              backgroundColor: widget.avatarColor.withOpacity(0.15),
              child: Text(
                widget.initials,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: widget.avatarColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: DC.text,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'ID: #DC-2026-08',
                  style: TextStyle(color: DC.textSub, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: DC.greenGlow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: DC.border),
                  ),
                  child: const Text(
                    'Active Patient',
                    style: TextStyle(
                      color: DC.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── INFO TAB ──────────────────────────────────────────────────
  Widget _buildInfoTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _infoCard('Personal Details', [
          _infoRow(Icons.cake_outlined, 'Date of Birth', '15 March 1998'),
          _infoRow(Icons.wc_outlined, 'Gender', 'Female'),
          _infoRow(Icons.phone_outlined, 'Phone', '+213 555 111 222'),
          _infoRow(Icons.email_outlined, 'Email', 'amira.benali@mail.com'),
          _infoRow(Icons.location_on_outlined, 'Address', 'Sétif, Algeria'),
        ]),
        const SizedBox(height: 14),
        _infoCard('Medical Background', [
          _infoRow(Icons.bloodtype_outlined, 'Blood Type', 'A+'),
          _infoRow(Icons.warning_amber_outlined, 'Allergies', 'Penicillin'),
          _infoRow(Icons.medical_information_outlined, 'Conditions', 'None'),
        ]),
      ],
    );
  }

  Widget _infoCard(String title, List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: DC.cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: DC.green,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: DC.green, size: 16),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(color: DC.textSub, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: DC.text,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── DIAGNOSIS TAB ─────────────────────────────────────────────
  Widget _buildDiagnosisTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                '${_diagnoses.length} diagnoses on record',
                style: const TextStyle(color: DC.textSub, fontSize: 12),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _addDiagnosis,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: DC.greenGlow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: DC.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded, color: DC.green, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Add Diagnosis',
                        style: TextStyle(color: DC.green, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _diagnoses.isEmpty
              ? _emptyState(Icons.assignment_outlined, 'No diagnoses yet')
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _diagnoses.length,
                  itemBuilder: (_, i) {
                    final d = _diagnoses[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: DC.cardDecoration,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.medical_services_outlined,
                                color: DC.green,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                d['title'],
                                style: const TextStyle(
                                  color: DC.text,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                d['date'],
                                style: const TextStyle(
                                  color: DC.textSub,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            d['notes'],
                            style: const TextStyle(
                              color: DC.textSub,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _addDiagnosis() {
    final titleCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DC.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Diagnosis',
              style: TextStyle(
                color: DC.text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _sheetField(titleCtrl, 'Diagnosis Title', Icons.title),
            const SizedBox(height: 12),
            _sheetField(
              notesCtrl,
              'Notes & Treatment',
              Icons.note_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: DC.green,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  setState(
                    () => _diagnoses.insert(0, {
                      'title': titleCtrl.text.trim(),
                      'notes': notesCtrl.text.trim().isEmpty
                          ? 'No notes provided.'
                          : notesCtrl.text.trim(),
                      'date': _today(),
                    }),
                  );
                  Navigator.pop(context);
                },
                child: const Text(
                  'Save Diagnosis',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── X-RAY TAB ─────────────────────────────────────────────────
  Widget _buildXRayTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                '${_xrayImages.length} X-Ray images',
                style: const TextStyle(color: DC.textSub, fontSize: 12),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  FilePickerResult? result = await FilePicker.platform
                      .pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['jpg', 'png', 'jpeg', 'pdf'],
                        withData: true,
                      );

                  if (result == null) return;

                  final fileBytes = result.files.single.bytes!;
                  final fileName = result.files.single.name;

                  String? url = await uploadToCloudinaryWeb(
                    fileBytes,
                    fileName,
                  );

                  if (url != null) {
                    setState(() {
                      _xrayImages.add(url);
                    });

                    await FirebaseFirestore.instance.collection('xray').add({
                      'patientId': widget.name, // 🔥 مؤقتاً (إذا ما عندك auth)
                      'patientName': widget.name,
                      'fileUrl': url,
                      'createdAt': Timestamp.now(),
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: DC.greenGlow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: DC.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        color: DC.green,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Add X-Ray',
                        style: TextStyle(color: DC.green, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _xrayImages.isEmpty
              ? _emptyState(Icons.image_search_outlined, 'No X-Ray images yet')
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _xrayImages.length,
                  itemBuilder: (_, i) => GestureDetector(
                    onTap: () => _viewXRay(_xrayImages[i]),
                    child: Container(
                      decoration: DC.cardDecoration,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              _xrayImages[i],
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: DC.textMuted,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black87,
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                                child: Text(
                                  'X-Ray ${i + 1}',
                                  style: const TextStyle(
                                    color: DC.text,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Icon(
                                  Icons.zoom_in_rounded,
                                  color: DC.green,
                                  size: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }

  void _viewXRay(String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'X-Ray Viewer',
              style: TextStyle(color: Colors.white),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5.0,
              child: Image.network(
                url,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image, color: DC.textMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── APPOINTMENTS TAB ──────────────────────────────────────────
  Widget _buildAppointmentsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                '${_appointments.length} appointments',
                style: const TextStyle(color: DC.textSub, fontSize: 12),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddAppointmentScreen(patientName: widget.name),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: DC.greenGlow,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: DC.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded, color: DC.green, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Add Apt',
                        style: TextStyle(color: DC.green, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _appointments.isEmpty
              ? _emptyState(
                  Icons.calendar_today_outlined,
                  'No appointments yet',
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _appointments.length,
                  itemBuilder: (_, i) {
                    final a = _appointments[i];
                    final isUpcoming = a['status'] == 'Upcoming';
                    final color = isUpcoming ? DC.green : DC.textMuted;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: DC.cardDecoration,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.calendar_today_outlined,
                              color: color,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  a['type'],
                                  style: const TextStyle(
                                    color: DC.text,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${a['date']} · ${a['time']}',
                                  style: const TextStyle(
                                    color: DC.textSub,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: color.withOpacity(0.3)),
                            ),
                            child: Text(
                              a['status'],
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _emptyState(IconData icon, String msg) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: DC.textMuted, size: 48),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: DC.textSub)),
        ],
      ),
    );
  }

  Widget _sheetField(
    TextEditingController c,
    String label,
    IconData icon, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: c,
      maxLines: maxLines,
      style: const TextStyle(color: DC.text),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: DC.textSub),
        prefixIcon: Icon(icon, color: DC.green, size: 18),
        filled: true,
        fillColor: DC.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DC.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DC.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DC.green, width: 1.5),
        ),
      ),
    );
  }

  String _today() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }
}
