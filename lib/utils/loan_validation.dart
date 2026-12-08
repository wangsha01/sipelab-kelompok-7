class LoanDateValidationResult {
  final bool isValid;
  final String? errorMessage;

  const LoanDateValidationResult._(this.isValid, this.errorMessage);

  const LoanDateValidationResult.ok() : this._(true, null);

  const LoanDateValidationResult.error(String message) : this._(false, message);
}

DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

String formatShortDate(DateTime dt) {
  final d = dt.day.toString().padLeft(2, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final y = dt.year.toString();
  return '$d/$m/$y';
}

LoanDateValidationResult validateLoanDates({
  required DateTime borrowDate,
  required DateTime returnDate,
}) {
  final today = _dateOnly(DateTime.now());
  final start = _dateOnly(borrowDate);
  final end = _dateOnly(returnDate);

  if (start.isBefore(today)) {
    return const LoanDateValidationResult.error(
      'Tanggal pinjam tidak boleh lebih awal dari hari ini.',
    );
  }

  if (end.isBefore(start)) {
    return const LoanDateValidationResult.error(
      'Tanggal kembali tidak boleh lebih awal dari tanggal pinjam.',
    );
  }

  return const LoanDateValidationResult.ok();
}