import '../models/equipment.dart';
import '../models/lab_type.dart';
import '../models/loan_request.dart';

final List<Equipment> _defaultEquipments = [
  Equipment(
    id: 'eq-kim-001',
    code: 'KIM-001',
    name: 'Gelas Ukur 250 mL Borosilikat',
    labCategory: LabCategory.kimia,
    totalStock: 12,
    availableStock: 12,
    condition: EquipmentCondition.baik,
    specs: {
      'Bahaya & Kalibrasi': 'Tahan Panas / Kalibrasi Kelas A Valid',
      'Material': 'Kaca Borosilikat 3.3',
    },
  ),
  Equipment(
    id: 'eq-fis-001',
    code: 'FIS-001',
    name: 'Osiloskop Digital 100 MHz',
    labCategory: LabCategory.fisika,
    totalStock: 5,
    availableStock: 5,
    condition: EquipmentCondition.perluKalibrasi,
    specs: {
      'Bahaya & Kalibrasi': 'Tegangan Input Maks 300V / Jadwal Kalibrasi Dekat',
      'Kanal': '2 Channel + Probe',
    },
  ),
  Equipment(
    id: 'eq-bio-001',
    code: 'BIO-001',
    name: 'Mikroskop Binokuler 1000x',
    labCategory: LabCategory.biologiMikrobiologi,
    totalStock: 6,
    availableStock: 6,
    condition: EquipmentCondition.baik,
    specs: {
      'Biosafety & Suhu': 'BSL-1 / Penyimpanan Ruangan Kering & Sejuk',
      'Lensa Objektif': '4x, 10x, 40x, 100x (Oil Immersion)',
    },
  ),
  Equipment(
    id: 'eq-kom-001',
    code: 'KOM-001',
    name: 'Switch Managed 24-Port Gigabit',
    labCategory: LabCategory.komputer,
    totalStock: 4,
    availableStock: 4,
    condition: EquipmentCondition.baik,
    specs: {
      'Spek PC & Jaringan': '24x 1Gbps RJ45 + 4x SFP, VLAN & QoS Support',
      'Rak': 'Rackmount 19 inci',
    },
  ),
];

List<Equipment> _cloneDefaultEquipments() {
  return _defaultEquipments
      .map((item) => Equipment.fromJson(item.toJson()))
      .toList();
}

final List<Equipment> initialEquipments = _cloneDefaultEquipments();

final List<LoanRequest> initialLoanRequests = [];

void restoreDefaultData() {
  initialEquipments
    ..clear()
    ..addAll(_cloneDefaultEquipments());
  initialLoanRequests.clear();
}