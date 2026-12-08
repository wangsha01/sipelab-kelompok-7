enum LabCategory {
  kimia(
    'Laboratorium Kimia',
    'Dilengkapi lemari asam, reagen, dan alat ukur presisi untuk menganalisis komposisi, sifat, serta reaksi zat kimia.',
  ),
  fisika(
    'Laboratorium Fisika',
    'Berfokus pada pengukuran dan pengujian fenomena fisik seperti mekanika, kelistrikan, optik, dan termodinamika.',
  ),
  biologiMikrobiologi(
    'Laboratorium Biologi & Mikrobiologi',
    'Digunakan untuk mengamati organisme hidup, struktur sel, mikroorganisme (bakteri, virus, jamur), serta kultur jaringan.',
  ),
  komputer(
    'Laboratorium Komputer',
    'Digunakan untuk praktik pemrograman, jaringan komputer, dan analisis data.',
  );

  final String label;
  final String description;

  const LabCategory(this.label, this.description);

  String get codePrefix {
    switch (this) {
      case LabCategory.kimia:
        return 'KIM';
      case LabCategory.fisika:
        return 'FIS';
      case LabCategory.biologiMikrobiologi:
        return 'BIO';
      case LabCategory.komputer:
        return 'KOM';
    }
  }
}

extension LabCategorySpecExtension on LabCategory {
  String get specFieldLabel {
    switch (this) {
      case LabCategory.kimia:
      case LabCategory.fisika:
        return 'Tingkat Bahaya / Status Kalibrasi';
      case LabCategory.biologiMikrobiologi:
        return 'Biosafety / Suhu Penyimpanan';
      case LabCategory.komputer:
        return 'Spesifikasi PC / Jaringan';
    }
  }

  String get specFieldHint {
    switch (this) {
      case LabCategory.kimia:
        return 'Contoh: Reagen Korosif / Kalibrasi Neraca Valid';
      case LabCategory.fisika:
        return 'Contoh: Tegangan 220V / Kalibrasi Osiloskop OK';
      case LabCategory.biologiMikrobiologi:
        return 'Contoh: BSL-2 / Penyimpanan 4°C atau 37°C';
      case LabCategory.komputer:
        return 'Contoh: Core i7, RAM 16GB, Switch Gigabit / RJ45';
    }
  }

  String get specMapKey {
    switch (this) {
      case LabCategory.kimia:
      case LabCategory.fisika:
        return 'Bahaya & Kalibrasi';
      case LabCategory.biologiMikrobiologi:
        return 'Biosafety & Suhu';
      case LabCategory.komputer:
        return 'Spek PC & Jaringan';
    }
  }
}