enum LoanStatus {
  pending('Menunggu Persetujuan'),
  approved('Disetujui / Dipinjam'),
  rejected('Ditolak'),
  returned('Sudah Dikembalikan');

  final String label;
  const LoanStatus(this.label);
}

class LoanRequest {
  final String id;
  final String borrowerName;
  final String equipmentId;
  final String equipmentName;
  final int quantity;
  final String purpose;
  final DateTime borrowDate;
  final DateTime returnDate;
  LoanStatus status;

  LoanRequest({
    required this.id,
    required this.borrowerName,
    required this.equipmentId,
    required this.equipmentName,
    required this.quantity,
    required this.purpose,
    required this.borrowDate,
    required this.returnDate,
    this.status = LoanStatus.pending,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'borrowerName': borrowerName,
        'equipmentId': equipmentId,
        'equipmentName': equipmentName,
        'quantity': quantity,
        'purpose': purpose,
        'borrowDate': borrowDate.toIso8601String(),
        'returnDate': returnDate.toIso8601String(),
        'status': status.name,
      };

  factory LoanRequest.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String?;

    return LoanRequest(
      id: json['id'] as String? ?? '',
      borrowerName: json['borrowerName'] as String? ?? '',
      equipmentId: json['equipmentId'] as String? ?? '',
      equipmentName: json['equipmentName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      purpose: json['purpose'] as String? ?? '-',
      borrowDate: DateTime.tryParse(json['borrowDate'] as String? ?? '') ??
          DateTime.now(),
      returnDate: DateTime.tryParse(json['returnDate'] as String? ?? '') ??
          DateTime.now().add(const Duration(days: 2)),
      status: LoanStatus.values.firstWhere(
        (e) => e.name == statusName,
        orElse: () => LoanStatus.pending,
      ),
    );
  }
}