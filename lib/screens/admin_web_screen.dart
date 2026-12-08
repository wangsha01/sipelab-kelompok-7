import 'package:flutter/material.dart';
import '../data/sample_lab_data.dart';
import '../models/equipment.dart';
import '../models/lab_type.dart';
import '../models/loan_request.dart';
import '../services/lab_storage_service.dart';
import '../theme/sipelab_theme.dart';
import '../utils/loan_validation.dart';
import '../widgets/sipelab_widgets.dart';

class AdminWebScreen extends StatefulWidget {
  final VoidCallback? onSwitchToUser;
  final VoidCallback? onLogout;

  const AdminWebScreen({
    super.key,
    this.onSwitchToUser,
    this.onLogout,
  });

  @override
  State<AdminWebScreen> createState() => _AdminWebScreenState();
}

class _AdminWebScreenState extends State<AdminWebScreen> {
  LabCategory? _selectedCategory;
  LoanStatus? _selectedLoanStatus;
  String _equipmentQuery = '';
  String _loanQuery = '';

  final TextEditingController _equipmentSearchController =
      TextEditingController();
  final TextEditingController _loanSearchController = TextEditingController();

  @override
  void dispose() {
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
          item.condition.label.toLowerCase().contains(q) ||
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

  void _showAddEquipmentDialog() {
    final nameController = TextEditingController();
    final codeController = TextEditingController();
    final stockController = TextEditingController(text: '1');
    final labSpecController = TextEditingController();
    final noteController = TextEditingController();
    LabCategory selectedLab = _selectedCategory ?? LabCategory.kimia;
    EquipmentCondition selectedCondition = EquipmentCondition.baik;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Peralatan Laboratorium'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<LabCategory>(
                  initialValue: selectedLab,
                  decoration:
                      const InputDecoration(labelText: 'Jenis Laboratorium'),
                  items: LabCategory.values
                      .map(
                        (lab) => DropdownMenuItem(
                          value: lab,
                          child: Text(lab.label),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedLab = val);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameController,
                  decoration:
                      const InputDecoration(labelText: 'Nama Alat / Bahan'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: codeController,
                  decoration: InputDecoration(
                    labelText:
                        'Kode Alat (Opsional, contoh: ${selectedLab.codePrefix}-010)',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Jumlah Total Stok'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<EquipmentCondition>(
                  initialValue: selectedCondition,
                  decoration: const InputDecoration(labelText: 'Kondisi Alat'),
                  items: EquipmentCondition.values
                      .map(
                        (cond) => DropdownMenuItem(
                          value: cond,
                          child: Text(cond.label),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedCondition = val);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: labSpecController,
                  decoration: InputDecoration(
                    labelText: selectedLab.specFieldLabel,
                    hintText: selectedLab.specFieldHint,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Tambahan (Opsional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final totalStock =
                    int.tryParse(stockController.text.trim()) ?? 0;

                if (name.isEmpty || totalStock <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Nama alat wajib diisi dan stok minimal 1!'),
                    ),
                  );
                  return;
                }

                final rawCode = codeController.text.trim().toUpperCase();
                final generatedCode = rawCode.isNotEmpty
                    ? rawCode
                    : '${selectedLab.codePrefix}-${(initialEquipments.length + 1).toString().padLeft(3, '0')}';

                final specsMap = <String, String>{};
                final labSpec = labSpecController.text.trim();
                if (labSpec.isNotEmpty) {
                  specsMap[selectedLab.specMapKey] = labSpec;
                }
                final extraNote = noteController.text.trim();
                if (extraNote.isNotEmpty) {
                  specsMap['Catatan'] = extraNote;
                }
                if (specsMap.isEmpty) {
                  specsMap['Status'] = 'Terdaftar di katalog';
                }

                setState(() {
                  initialEquipments.add(
                    Equipment(
                      id: 'eq-${DateTime.now().millisecondsSinceEpoch}',
                      code: generatedCode,
                      name: name,
                      labCategory: selectedLab,
                      totalStock: totalStock,
                      availableStock: totalStock,
                      condition: selectedCondition,
                      specs: specsMap,
                    ),
                  );
                });
                await LabStorageService.saveAll();

                if (!dialogContext.mounted || !mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Alat "$name" berhasil ditambahkan.')),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      codeController.dispose();
      stockController.dispose();
      labSpecController.dispose();
      noteController.dispose();
    });
  }

  void _showEditEquipmentDialog(Equipment eq) {
    final nameController = TextEditingController(text: eq.name);
    final totalStockController =
        TextEditingController(text: eq.totalStock.toString());
    final availableStockController =
        TextEditingController(text: eq.availableStock.toString());
    final labSpecController = TextEditingController(
      text: eq.specs[eq.labCategory.specMapKey] ?? '',
    );
    EquipmentCondition selectedCondition = eq.condition;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Alat (${eq.code})'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Alat'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: totalStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total Stok'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: availableStockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stok Tersedia'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<EquipmentCondition>(
                  initialValue: selectedCondition,
                  decoration: const InputDecoration(labelText: 'Kondisi Alat'),
                  items: EquipmentCondition.values
                      .map(
                        (cond) => DropdownMenuItem(
                          value: cond,
                          child: Text(cond.label),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedCondition = val);
                    }
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: labSpecController,
                  decoration: InputDecoration(
                    labelText: eq.labCategory.specFieldLabel,
                    hintText: eq.labCategory.specFieldHint,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final newName = nameController.text.trim();
                final newTotal =
                    int.tryParse(totalStockController.text.trim()) ?? -1;
                final newAvail =
                    int.tryParse(availableStockController.text.trim()) ?? -1;

                if (newName.isEmpty ||
                    newTotal < 0 ||
                    newAvail < 0 ||
                    newAvail > newTotal) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Periksa input: nama tidak boleh kosong dan stok tersedia tidak boleh melebihi total stok.',
                      ),
                    ),
                  );
                  return;
                }

                final updatedSpecs = Map<String, String>.from(eq.specs);
                final specVal = labSpecController.text.trim();
                if (specVal.isNotEmpty) {
                  updatedSpecs[eq.labCategory.specMapKey] = specVal;
                } else {
                  updatedSpecs.remove(eq.labCategory.specMapKey);
                }

                setState(() {
                  final index =
                      initialEquipments.indexWhere((item) => item.id == eq.id);
                  if (index != -1) {
                    initialEquipments[index] = Equipment(
                      id: eq.id,
                      code: eq.code,
                      name: newName,
                      labCategory: eq.labCategory,
                      totalStock: newTotal,
                      availableStock: newAvail,
                      condition: selectedCondition,
                      specs: updatedSpecs,
                    );
                  }
                });
                await LabStorageService.saveAll();

                if (!dialogContext.mounted || !mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data alat berhasil diperbarui.')),
                );
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      totalStockController.dispose();
      availableStockController.dispose();
      labSpecController.dispose();
    });
  }

  void _confirmDeleteEquipment(Equipment eq) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Peralatan'),
        content: Text(
            'Yakin ingin menghapus "${eq.code} — ${eq.name}" dari katalog?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () async {
              setState(() {
                initialEquipments.removeWhere((item) => item.id == eq.id);
              });
              await LabStorageService.saveAll();

              if (!dialogContext.mounted || !mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('"${eq.name}" telah dihapus.')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteLoan(LoanRequest req) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Pengajuan'),
        content: Text(
          'Hapus pengajuan peminjaman "${req.equipmentName}" oleh ${req.borrowerName}?',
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
                if (req.status == LoanStatus.approved) {
                  final idx =
                      initialEquipments.indexWhere((e) => e.id == req.equipmentId);
                  if (idx >= 0) {
                    final eq = initialEquipments[idx];
                    eq.availableStock =
                        (eq.availableStock + req.quantity).clamp(0, eq.totalStock);
                  }
                }
                initialLoanRequests.remove(req);
              });
              await LabStorageService.saveAll();

              if (!dialogContext.mounted || !mounted) return;
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengajuan dihapus.')),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showBorrowDialog(Equipment eq) {
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final purposeController = TextEditingController();
    DateTime borrowDate = DateTime.now();
    DateTime returnDate = DateTime.now().add(const Duration(days: 2));

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Ajukan Pinjam: ${eq.name}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Peminjam'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah (Tersedia: ${eq.availableStock})',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: purposeController,
                  decoration: const InputDecoration(labelText: 'Keperluan'),
                ),
                const SizedBox(height: 10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal Pinjam'),
                  subtitle: Text(formatShortDate(borrowDate)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: borrowDate,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: DateTime(now.year + 2),
                    );
                    if (picked != null) {
                      setDialogState(() {
                        borrowDate = picked;
                        if (returnDate.isBefore(borrowDate)) {
                          returnDate = borrowDate;
                        }
                      });
                    }
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tanggal Kembali'),
                  subtitle: Text(formatShortDate(returnDate)),
                  trailing: const Icon(Icons.event_available),
                  onTap: () async {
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
                      setDialogState(() => returnDate = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final qty = int.tryParse(qtyController.text) ?? 0;
                if (nameController.text.trim().isEmpty ||
                    qty <= 0 ||
                    qty > eq.availableStock) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content:
                          Text('Nama wajib diisi & jumlah harus sesuai stok!'),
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
                  initialLoanRequests.insert(
                    0,
                    LoanRequest(
                      id: 'req-${DateTime.now().millisecondsSinceEpoch}',
                      borrowerName: nameController.text.trim(),
                      equipmentId: eq.id,
                      equipmentName: eq.name,
                      quantity: qty,
                      purpose: purposeController.text.trim().isEmpty
                          ? '-'
                          : purposeController.text.trim(),
                      borrowDate: borrowDate,
                      returnDate: returnDate,
                    ),
                  );
                });
                await LabStorageService.saveAll();

                if (!dialogContext.mounted || !mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Pengajuan peminjaman dikirim!')),
                );
              },
              child: const Text('Kirim Pengajuan'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameController.dispose();
      qtyController.dispose();
      purposeController.dispose();
    });
  }

  Future<void> _approveLoan(LoanRequest req) async {
    final eqIndex =
        initialEquipments.indexWhere((e) => e.id == req.equipmentId);
    if (eqIndex == -1) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Data alat sudah tidak tersedia di katalog.')),
      );
      return;
    }
    final eq = initialEquipments[eqIndex];
    if (eq.availableStock < req.quantity) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Stok tidak mencukupi untuk disetujui!')),
      );
      return;
    }
    setState(() {
      eq.availableStock -= req.quantity;
      req.status = LoanStatus.approved;
    });
    await LabStorageService.saveAll();
  }

  Future<void> _rejectLoan(LoanRequest req) async {
    setState(() {
      req.status = LoanStatus.rejected;
    });
    await LabStorageService.saveAll();
  }

  Future<void> _returnLoan(LoanRequest req) async {
    final eqIndex =
        initialEquipments.indexWhere((e) => e.id == req.equipmentId);
    setState(() {
      if (eqIndex != -1) {
        final eq = initialEquipments[eqIndex];
        eq.availableStock =
            (eq.availableStock + req.quantity).clamp(0, eq.totalStock);
      }
      req.status = LoanStatus.returned;
    });
    await LabStorageService.saveAll();
  }

  Widget _buildStatsRow() {
    final totalJenis = initialEquipments.length;
    final totalStokTersedia = initialEquipments.fold<int>(
      0,
      (sum, item) => sum + item.availableStock,
    );
    final pendingLoans = initialLoanRequests
        .where((r) => r.status == LoanStatus.pending)
        .length;
    final activeLoans = initialLoanRequests
        .where((r) => r.status == LoanStatus.approved)
        .length;

    final cards = [
      SipelabStatCard(
        title: 'Jenis Alat',
        value: '$totalJenis Item',
        icon: Icons.science_outlined,
        accentColor: SipelabPalette.primaryNavy,
      ),
      SipelabStatCard(
        title: 'Stok Tersedia',
        value: '$totalStokTersedia Unit',
        icon: Icons.inventory_2_outlined,
        accentColor: SipelabPalette.primaryBlue,
      ),
      SipelabStatCard(
        title: 'Menunggu ACC',
        value: '$pendingLoans Ajuan',
        icon: Icons.pending_actions_outlined,
        accentColor: const Color(0xFFD97706),
      ),
      SipelabStatCard(
        title: 'Sedang Dipinjam',
        value: '$activeLoans Aktif',
        icon: Icons.assignment_turned_in_outlined,
        accentColor: SipelabPalette.accentSky,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 1000
            ? 4
            : constraints.maxWidth >= 600
                ? 2
                : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 82,
          ),
          itemBuilder: (_, idx) => cards[idx],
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
          title: const Text('SIPELAB — Panel Admin (Web)'),
          actions: [
            if (widget.onSwitchToUser != null)
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: widget.onSwitchToUser,
                icon: const Icon(Icons.smartphone),
                label: const Text('Mode Pengguna'),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: SipelabPalette.primaryNavy,
                ),
                onPressed: _showAddEquipmentDialog,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Alat'),
              ),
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
              Tab(icon: Icon(Icons.science), text: 'Katalog Peralatan'),
              Tab(icon: Icon(Icons.assignment), text: 'Kelola Peminjaman'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildStatsRow(),
              const SizedBox(height: 14),
              Expanded(
                child: TabBarView(
                  children: [
                    // TAB 1: KATALOG PERALATAN + CRUD
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _equipmentSearchController,
                          onChanged: (val) =>
                              setState(() => _equipmentQuery = val),
                          decoration: InputDecoration(
                            hintText:
                                'Cari berdasarkan nama alat, kode (KIM-, FIS-, BIO-, KOM-), kondisi, atau spesifikasi...',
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
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('Semua Lab'),
                                selected: _selectedCategory == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = null),
                              ),
                              const SizedBox(width: 8),
                              ...LabCategory.values.map(
                                (category) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ChoiceChip(
                                    label: Text(category.label),
                                    selected: _selectedCategory == category,
                                    onSelected: (_) => setState(
                                        () => _selectedCategory = category),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: items.isEmpty
                              ? const Center(
                                  child: Text(
                                    'Tidak ada peralatan yang sesuai dengan pencarian/filter.',
                                  ),
                                )
                              : SipelabResponsiveGrid(
                                  itemCount: items.length,
                                  itemBuilder: (context, index) {
                                    final eq = items[index];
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
                                            Text(
                                              '${eq.code} — ${eq.name}',
                                              style: const TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w700,
                                                color: SipelabPalette.textDark,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Stok Tersedia: ${eq.availableStock} / ${eq.totalStock}',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: eq.availableStock > 0
                                                    ? SipelabPalette.primaryBlue
                                                    : Colors.red.shade700,
                                              ),
                                            ),
                                            if (eq.specs.isNotEmpty) ...[
                                              const SizedBox(height: 8),
                                              ...eq.specs.entries.map(
                                                (entry) => Text(
                                                  '• ${entry.key}: ${entry.value}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: SipelabPalette
                                                        .textMuted,
                                                  ),
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              alignment: WrapAlignment.end,
                                              children: [
                                                FilledButton.tonal(
                                                  onPressed:
                                                      eq.availableStock > 0
                                                          ? () =>
                                                              _showBorrowDialog(
                                                                  eq)
                                                          : null,
                                                  child: const Text(
                                                      'Ajukan Pinjam'),
                                                ),
                                                OutlinedButton.icon(
                                                  onPressed: () =>
                                                      _showEditEquipmentDialog(
                                                          eq),
                                                  icon: const Icon(Icons.edit,
                                                      size: 16),
                                                  label: const Text('Edit'),
                                                ),
                                                IconButton(
                                                  tooltip: 'Hapus Alat',
                                                  icon: Icon(
                                                    Icons.delete_outline,
                                                    color: Colors.red.shade700,
                                                  ),
                                                  onPressed: () =>
                                                      _confirmDeleteEquipment(
                                                          eq),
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

                    // TAB 2: KELOLA PEMINJAMAN
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _loanSearchController,
                          onChanged: (val) => setState(() => _loanQuery = val),
                          decoration: InputDecoration(
                            hintText:
                                'Cari nama peminjam, nama alat, atau keperluan...',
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
                        const SizedBox(height: 12),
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
                                    onSelected: (_) => setState(
                                        () => _selectedLoanStatus = st),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Expanded(
                          child: loans.isEmpty
                              ? const Center(
                                  child: Text('Belum ada data peminjaman.'),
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
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          SipelabPalette.textDark,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                LoanStatusBadge(
                                                    status: req.status),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Peminjam: ${req.borrowerName}',
                                              style: const TextStyle(
                                                  fontSize: 13),
                                            ),
                                            Text(
                                              'Keperluan: ${req.purpose}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: SipelabPalette.textMuted,
                                              ),
                                            ),
                                            Text(
                                              'Periode: ${formatShortDate(req.borrowDate)} – ${formatShortDate(req.returnDate)}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 6,
                                              children: [
                                                if (req.status ==
                                                    LoanStatus.pending) ...[
                                                  FilledButton.tonalIcon(
                                                    onPressed: () =>
                                                        _approveLoan(req),
                                                    icon: const Icon(Icons.check,
                                                        size: 16),
                                                    label: const Text('Setujui'),
                                                  ),
                                                  OutlinedButton.icon(
                                                    onPressed: () =>
                                                        _rejectLoan(req),
                                                    icon: const Icon(Icons.close,
                                                        size: 16),
                                                    label: const Text('Tolak'),
                                                  ),
                                                ],
                                                if (req.status ==
                                                    LoanStatus.approved)
                                                  FilledButton.icon(
                                                    onPressed: () =>
                                                        _returnLoan(req),
                                                    icon: const Icon(
                                                        Icons.assignment_return,
                                                        size: 16),
                                                    label: const Text(
                                                        'Tandai Kembali'),
                                                  ),
                                                IconButton(
                                                  tooltip: 'Hapus Pengajuan',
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}