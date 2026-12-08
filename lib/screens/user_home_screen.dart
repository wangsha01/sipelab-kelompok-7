import 'package:flutter/material.dart';
import '../data/sample_lab_data.dart';
import '../models/equipment.dart';
import '../models/lab_type.dart';
import '../models/loan_request.dart';
import '../services/lab_storage_service.dart';
import '../theme/sipelab_theme.dart';
import '../utils/loan_validation.dart';
import '../widgets/sipelab_widgets.dart';

class UserHomeScreen extends StatefulWidget {
  final String? borrowerName;
  final VoidCallback? onSwitchToAdmin;
  final VoidCallback? onLogout;

  const UserHomeScreen({
    super.key,
    this.borrowerName,
    this.onSwitchToAdmin,
    this.onLogout,
  });

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  LabCategory? _selectedCategory;
  LoanStatus? _selectedLoanStatus;
  String _equipmentQuery = '';
  String _loanQuery = '';

  late final TextEditingController _defaultBorrowerController =
      TextEditingController(
    text: (widget.borrowerName != null && widget.borrowerName!.isNotEmpty)
        ? widget.borrowerName!
        : 'Mahasiswa / Peneliti',
  );
  final TextEditingController _equipmentSearchController =
      TextEditingController();
  final TextEditingController _loanSearchController = TextEditingController();

  @override
  void dispose() {
    _defaultBorrowerController.dispose();
    _equipmentSearchController.dispose();
    _loanSearchController.dispose();
    super.dispose();
  }

  List<Equipment> get _filteredEquipments {
    final q = _equipmentQuery.trim().toLowerCase();
    return initialEquipments.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.labCategory == _selectedCategory;
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.code.toLowerCase().contains(q) ||
          item.labCategory.label.toLowerCase().contains(q) ||
          item.specs.values.any((v) => v.toLowerCase().contains(q));
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<LoanRequest> get _filteredLoans {
    final q = _loanQuery.trim().toLowerCase();
    return initialLoanRequests.where((req) {
      final matchesStatus =
          _selectedLoanStatus == null || req.status == _selectedLoanStatus;
      final matchesQuery = q.isEmpty ||
          req.equipmentName.toLowerCase().contains(q) ||
          req.borrowerName.toLowerCase().contains(q) ||
          req.purpose.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  void _confirmDeleteLoan(LoanRequest req) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Peminjaman'),
        content: Text(
          'Hapus riwayat pengajuan "${req.equipmentName}" (${req.quantity} unit)?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              setState(() {
                initialLoanRequests.remove(req);
              });
              await LabStorageService.saveAll();

              if (!dialogContext.mounted || !mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Data peminjaman dihapus.'),
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _openBorrowSheet(Equipment eq) {
    final nameController =
        TextEditingController(text: _defaultBorrowerController.text);
    final qtyController = TextEditingController(text: '1');
    final purposeController = TextEditingController();
    DateTime borrowDate = DateTime.now();
    DateTime returnDate = DateTime.now().add(const Duration(days: 2));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SipelabPalette.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LabCategoryBadge(category: eq.labCategory),
                const SizedBox(height: 8),
                Text(
                  'Pinjam Alat — ${eq.code}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SipelabPalette.primaryBlue,
                  ),
                ),
                Text(
                  eq.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: SipelabPalette.textDark,
                  ),
                ),
                Text(
                  'Stok tersedia: ${eq.availableStock} unit',
                  style: const TextStyle(
                    fontSize: 13,
                    color: SipelabPalette.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Peminjam / Prodi',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Pinjam (Maks. ${eq.availableStock})',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: purposeController,
                  decoration: const InputDecoration(
                    labelText: 'Keperluan Praktikum / Penelitian',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: borrowDate,
                            firstDate: DateTime(now.year, now.month, now.day),
                            lastDate: DateTime(now.year + 2),
                          );
                          if (picked != null) {
                            setSheetState(() {
                              borrowDate = picked;
                              if (returnDate.isBefore(borrowDate)) {
                                returnDate = borrowDate;
                              }
                            });
                          }
                        },
                        icon: const Icon(Icons.calendar_today, size: 16),
                        label: Text('Pinjam: ${formatShortDate(borrowDate)}'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: returnDate.isBefore(borrowDate)
                                ? borrowDate
                                : returnDate,
                            firstDate: DateTime(now.year, now.month, now.day),
                            lastDate: DateTime(now.year + 2),
                          );
                          if (picked != null) {
                            setSheetState(() => returnDate = picked);
                          }
                        },
                        icon: const Icon(Icons.event_available, size: 16),
                        label: Text('Kembali: ${formatShortDate(returnDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final borrower = nameController.text.trim();
                      final qty = int.tryParse(qtyController.text.trim()) ?? 0;

                      if (borrower.isEmpty ||
                          qty <= 0 ||
                          qty > eq.availableStock) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Isi nama peminjam dan jumlah sesuai stok yang tersedia.',
                            ),
                          ),
                        );
                        return;
                      }

                      final dateCheck = validateLoanDates(
                        borrowDate: borrowDate,
                        returnDate: returnDate,
                      );
                      if (!dateCheck.isValid) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(dateCheck.errorMessage!)),
                        );
                        return;
                      }

                      setState(() {
                        _defaultBorrowerController.text = borrower;
                        initialLoanRequests.insert(
                          0,
                          LoanRequest(
                            id: 'req-${DateTime.now().millisecondsSinceEpoch}',
                            borrowerName: borrower,
                            equipmentId: eq.id,
                            equipmentName: eq.name,
                            quantity: qty,
                            purpose: purposeController.text.trim().isEmpty
                                ? 'Keperluan laboratorium'
                                : purposeController.text.trim(),
                            borrowDate: borrowDate,
                            returnDate: returnDate,
                          ),
                        );
                      });
                      await LabStorageService.saveAll();

                      if (!sheetContext.mounted || !mounted) return;
                      Navigator.pop(sheetContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pengajuan terkirim! Cek status di tab "Pinjaman Saya".',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Kirim Pengajuan Peminjaman'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      nameController.dispose();
      qtyController.dispose();
      purposeController.dispose();
    });
  }

  Widget _buildSummaryCards() {
    final availableItems =
        initialEquipments.where((e) => e.availableStock > 0).length;
    final myLoansCount = initialLoanRequests.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;
        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: SipelabStatCard(
                  title: 'Alat Siap Dipinjam',
                  value: '$availableItems Jenis',
                  icon: Icons.check_circle_outline,
                  accentColor: SipelabPalette.primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SipelabStatCard(
                  title: 'Riwayat Pengajuan',
                  value: '$myLoansCount Data',
                  icon: Icons.receipt_long_outlined,
                  accentColor: SipelabPalette.accentSky,
                ),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: SipelabStatCard(
                title: 'Alat Siap',
                value: '$availableItems Jenis',
                icon: Icons.check_circle_outline,
                accentColor: SipelabPalette.primaryBlue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SipelabStatCard(
                title: 'Pinjaman',
                value: '$myLoansCount Data',
                icon: Icons.receipt_long_outlined,
                accentColor: SipelabPalette.accentSky,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredEquipments;
    final loans = _filteredLoans;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('SIPELAB'),
          actions: [
            if (widget.onSwitchToAdmin != null)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: widget.onSwitchToAdmin,
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text('Mode Admin'),
              ),
            if (widget.onLogout != null)
              IconButton(
                tooltip: 'Keluar / Ganti Akun',
                icon: const Icon(Icons.logout),
                onPressed: widget.onLogout,
              ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2), text: 'Katalog Lab'),
              Tab(icon: Icon(Icons.history), text: 'Pinjaman Saya'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: KATALOG PERALATAN
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryCards(),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _equipmentSearchController,
                    onChanged: (val) => setState(() => _equipmentQuery = val),
                    decoration: InputDecoration(
                      hintText:
                          'Cari nama, kode (KIM-001), atau spesifikasi alat...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _equipmentQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan pencarian',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _equipmentSearchController.clear();
                                setState(() => _equipmentQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: _selectedCategory == null,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = null),
                        ),
                        const SizedBox(width: 8),
                        ...LabCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(cat.label),
                              selected: _selectedCategory == cat,
                              onSelected: (_) =>
                                  setState(() => _selectedCategory = cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedCategory != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 2),
                      child: Text(
                        _selectedCategory!.description,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: SipelabPalette.textMuted,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(
                            child: Text(
                              'Alat tidak ditemukan sesuai kata kunci atau kategori.',
                            ),
                          )
                        : SipelabResponsiveGrid(
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final eq = items[index];
                              final isAvailable = eq.availableStock > 0;

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          LabCategoryBadge(
                                              category: eq.labCategory),
                                          ConditionBadge(
                                              condition: eq.condition),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            eq.code,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12,
                                              color: SipelabPalette.primaryBlue,
                                            ),
                                          ),
                                          Text(
                                            'Stok: ${eq.availableStock}/${eq.totalStock}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isAvailable
                                                  ? SipelabPalette.primaryNavy
                                                  : Colors.red.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        eq.name,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: SipelabPalette.textDark,
                                        ),
                                      ),
                                      if (eq.specs.isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        ...eq.specs.entries.map(
                                          (e) => Text(
                                            '• ${e.key}: ${e.value}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: SipelabPalette.textMuted,
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      SizedBox(
                                        width: double.infinity,
                                        child: FilledButton(
                                          onPressed: isAvailable
                                              ? () => _openBorrowSheet(eq)
                                              : null,
                                          child: Text(
                                            isAvailable
                                                ? 'Ajukan Pinjam'
                                                : 'Stok Habis',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),

            // TAB 2: RIWAYAT / STATUS PINJAMAN SAYA
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextField(
                    controller: _loanSearchController,
                    onChanged: (val) => setState(() => _loanQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Cari nama alat, peminjam, atau keperluan...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _loanQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Bersihkan pencarian',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _loanSearchController.clear();
                                setState(() => _loanQuery = '');
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Semua Status'),
                          selected: _selectedLoanStatus == null,
                          onSelected: (_) =>
                              setState(() => _selectedLoanStatus = null),
                        ),
                        const SizedBox(width: 8),
                        ...LoanStatus.values.map(
                          (st) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(st.label),
                              selected: _selectedLoanStatus == st,
                              onSelected: (_) =>
                                  setState(() => _selectedLoanStatus = st),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: loans.isEmpty
                        ? const Center(
                            child:
                                Text('Belum ada data peminjaman yang cocok.'),
                          )
                        : SipelabResponsiveGrid(
                            itemCount: loans.length,
                            itemBuilder: (context, index) {
                              final req = loans[index];
                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${req.equipmentName} (${req.quantity} unit)',
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: SipelabPalette.textDark,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          LoanStatusBadge(status: req.status),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Peminjam: ${req.borrowerName}',
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      Text(
                                        'Keperluan: ${req.purpose}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: SipelabPalette.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${formatShortDate(req.borrowDate)} – ${formatShortDate(req.returnDate)}',
                                            style: const TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Hapus Data',
                                            icon: Icon(
                                              Icons.delete_outline,
                                              color: Colors.red.shade700,
                                            ),
                                            onPressed: () =>
                                                _confirmDeleteLoan(req),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}