import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> generateAndDownloadPDF() async {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  // جلب بيانات المريض
  final userDoc = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .get();
  final userData = userDoc.data()!;

  // جلب الحجوزات
  final appointmentsSnap = await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('appointments')
      .orderBy('date', descending: true)
      .get();

  // إنشاء ملف PDF
  final pdf = pw.Document();

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (context) => [
        // العنوان
        pw.Header(
          level: 0,
          child: pw.Text(
            'DocLine - Medical Report',
            style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
          ),
        ),
        pw.SizedBox(height: 20),

        // بيانات المريض
        pw.Text(
          'Patient Information',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Name: ${userData['firstName']} ${userData['lastName']}'),
        pw.Text('Email: ${userData['email']}'),
        pw.Text('Phone: ${userData['phone'] ?? '-'}'),
        pw.SizedBox(height: 20),

        // جدول الحجوزات
        pw.Text(
          'Appointments History',
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 10),

        pw.Table.fromTextArray(
          headers: ['Date', 'Doctor', 'Specialty', 'Status'],
          data: appointmentsSnap.docs.map((doc) {
            final d = doc.data();
            final date = (d['date'] as Timestamp).toDate();
            return [
              '${date.day}/${date.month}/${date.year}',
              d['doctorName'] ?? '-',
              d['specialty'] ?? '-',
              d['status'] ?? '-',
            ];
          }).toList(),
        ),
      ],
    ),
  );

  // تحميل أو طباعة PDF
  await Printing.layoutPdf(onLayout: (format) async => pdf.save());
}
