import 'package:cloud_firestore/cloud_firestore.dart';

class StudentModel {
  final String id;
  final String rollNo;
  final String name;
  final String email;
  final String phone;
  final String aadhaar; // NEW (replaces state)
  final DateTime? dateOfBirth; // NEW (replaces place)
  final String batchId;
  final String batchName;
  final String instructorId; // moved here from BatchModel - varies per student
  final String instructorName; // moved here from BatchModel - varies per student
  final String companyId;
  final String companyName;
  final String status; // "Active", "Completed", "Dropped"
  final DateTime? enrollmentDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  // Profile photo URL (Cloudinary). Empty when no photo is set.
  // Saved only through StudentPhotoService, never through toMap(), so an
  // edit or bulk import can never wipe a photo that was uploaded meanwhile.
  final String photoUrl;
  final String egcaNumber;
  final String rpcNumber;
  final String model; // drone model

  StudentModel({
    required this.id,
    required this.rollNo,
    required this.name,
    required this.email,
    required this.phone,
    required this.aadhaar, // NEW
    this.dateOfBirth, // NEW
    required this.batchId,
    required this.batchName,
    this.instructorId = '',
    this.instructorName = '',
    required this.companyId,
    required this.companyName,
    required this.status,
    this.enrollmentDate,
    required this.createdAt,
    this.updatedAt,
    this.photoUrl = '',
    this.egcaNumber = '',
    this.rpcNumber = '',
    this.model = '',
  });

  factory StudentModel.fromMap(Map<String, dynamic> map, String documentId) {
    return StudentModel(
      id: documentId,
      rollNo: map['rollNo'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      aadhaar: map['aadhaar'] ?? '', // NEW
      dateOfBirth: map['dateOfBirth'] != null
          ? (map['dateOfBirth'] as Timestamp).toDate()
          : null, // NEW
      batchId: map['batchId'] ?? '',
      batchName: map['batchName'] ?? '',
      instructorId: map['instructorId'] ?? '',
      instructorName: map['instructorName'] ?? '',
      companyId: map['companyId'] ?? '',
      companyName: map['companyName'] ?? '',
      status: map['status'] ?? 'Active',
      enrollmentDate: map['enrollmentDate'] != null
          ? (map['enrollmentDate'] as Timestamp).toDate()
          : null,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      photoUrl: map['photoUrl'] ?? '',
      egcaNumber: map['egcaNumber'] ?? '',
      rpcNumber: map['rpcNumber'] ?? '',
      model: map['model'] ?? '',
    );
  }

  factory StudentModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentModel.fromMap(data, doc.id);
  }

  Map<String, dynamic> toMap() {
    return {
      'rollNo': rollNo,
      'name': name,
      'email': email,
      'phone': phone,
      'aadhaar': aadhaar, // NEW
      'dateOfBirth':
      dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null, // NEW
      'egcaNumber': egcaNumber,
      'rpcNumber': rpcNumber,
      'model': model,
      'batchId': batchId,
      'batchName': batchName,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'companyId': companyId,
      'companyName': companyName,
      'status': status,
      'enrollmentDate': enrollmentDate != null ? Timestamp.fromDate(enrollmentDate!) : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }

  StudentModel copyWith({
    String? rollNo,
    String? name,
    String? email,
    String? phone,
    String? aadhaar, // NEW
    DateTime? dateOfBirth, // NEW
    String? batchId,
    String? batchName,
    String? instructorId,
    String? instructorName,
    String? companyId,
    String? companyName,
    String? status,
    DateTime? enrollmentDate,
    DateTime? updatedAt,
    String? photoUrl,
    String? egcaNumber,
    String? rpcNumber,
    String? model,
  }) {
    return StudentModel(
      id: id,
      rollNo: rollNo ?? this.rollNo,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      aadhaar: aadhaar ?? this.aadhaar, // NEW
      dateOfBirth: dateOfBirth ?? this.dateOfBirth, // NEW
      batchId: batchId ?? this.batchId,
      batchName: batchName ?? this.batchName,
      instructorId: instructorId ?? this.instructorId,
      instructorName: instructorName ?? this.instructorName,
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      status: status ?? this.status,
      enrollmentDate: enrollmentDate ?? this.enrollmentDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photoUrl: photoUrl ?? this.photoUrl,
      egcaNumber: egcaNumber ?? this.egcaNumber,
      rpcNumber: rpcNumber ?? this.rpcNumber,
      model: model ?? this.model,
    );
  }

  /// Compares two roll numbers for ascending sort order.
  /// Numeric roll numbers (e.g. "1", "02", "13") are compared as numbers so
  /// "2" sorts before "10". Non-numeric roll numbers (e.g. "A12") fall back
  /// to a case-insensitive alphabetical comparison. Blank roll numbers are
  /// always pushed to the end of the list.
  static int compareRollNo(StudentModel a, StudentModel b) {
    final aRoll = a.rollNo.trim();
    final bRoll = b.rollNo.trim();
    if (aRoll.isEmpty && bRoll.isEmpty) return 0;
    if (aRoll.isEmpty) return 1;
    if (bRoll.isEmpty) return -1;

    final aNum = num.tryParse(aRoll);
    final bNum = num.tryParse(bRoll);
    if (aNum != null && bNum != null) return aNum.compareTo(bNum);

    return aRoll.toLowerCase().compareTo(bRoll.toLowerCase());
  }
}