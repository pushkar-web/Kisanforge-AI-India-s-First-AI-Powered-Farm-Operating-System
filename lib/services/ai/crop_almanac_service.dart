/// KisanForge AI - Crop Almanac Service
/// Comprehensive database of Indian crops with cultivation information

class CropAlmanacService {
  static final CropAlmanacService _instance = CropAlmanacService._internal();
  factory CropAlmanacService() => _instance;
  CropAlmanacService._internal();

  /// Get crop information by name
  CropInfo? getCropInfo(String cropName) {
    final lower = cropName.toLowerCase();
    return _cropDatabase[lower];
  }

  /// Get all crops for a season
  List<CropInfo> getCropsBySeason(String season) {
    return _cropDatabase.values
        .where((c) => c.season.toLowerCase() == season.toLowerCase())
        .toList();
  }

  /// Search crops
  List<CropInfo> searchCrops(String query) {
    final lower = query.toLowerCase();
    return _cropDatabase.values.where((c) {
      return c.name.toLowerCase().contains(lower) ||
          c.nameHindi.contains(query) ||
          c.nameMarathi.contains(query) ||
          c.aliases.any((a) => a.toLowerCase().contains(lower));
    }).toList();
  }

  /// Get crops suitable for a soil type
  List<CropInfo> getCropsBySoil(String soilType) {
    final lower = soilType.toLowerCase();
    return _cropDatabase.values
        .where(
            (c) => c.suitableSoils.any((s) => s.toLowerCase().contains(lower)))
        .toList();
  }

  // ============ CROP DATABASE ============

  static final Map<String, CropInfo> _cropDatabase = {
    'wheat': CropInfo(
      name: 'Wheat',
      nameHindi: 'गेहूं',
      nameMarathi: 'गहू',
      aliases: ['gehun', 'gahu', 'gehu'],
      season: 'Rabi',
      category: CropCategory.cereal,
      sowingMonths: ['October', 'November', 'December'],
      harvestMonths: ['March', 'April'],
      durationDays: 120,
      seedRate: '40-45 kg/acre',
      spacing: 'Row: 20-22.5 cm',
      suitableSoils: ['Loamy', 'Clay loam', 'Well-drained'],
      waterRequirement: '4-5 irrigations',
      irrigationSchedule: [
        'Crown root stage: 21 days',
        'Tillering: 40 days',
        'Jointing: 60 days',
        'Flowering: 80 days',
        'Grain filling: 100 days',
      ],
      fertilizerSchedule: [
        'Basal: DAP 50kg + MOP 25kg/acre',
        '21 days: Urea 55kg/acre',
        '45 days: Urea 55kg/acre',
      ],
      majorVarieties: ['HD-3086', 'HD-2967', 'PBW-343', 'Lokwan', 'Sharbati'],
      expectedYield: '18-22 quintals/acre',
      mspPrice: 2275,
      commonDiseases: ['Rust', 'Loose smut', 'Karnal bunt'],
      commonPests: ['Aphids', 'Termites', 'Army worm'],
      organicTips: [
        'Use neem cake 100kg/acre',
        'Spray Trichoderma for disease prevention',
        'Add vermicompost 2 tons/acre',
      ],
    ),
    'rice': CropInfo(
      name: 'Rice',
      nameHindi: 'धान',
      nameMarathi: 'भात',
      aliases: ['dhan', 'paddy', 'chawal', 'bhat'],
      season: 'Kharif',
      category: CropCategory.cereal,
      sowingMonths: ['June', 'July'],
      harvestMonths: ['October', 'November'],
      durationDays: 130,
      seedRate: '8-10 kg/acre (SRI), 20-25 kg/acre (Transplanting)',
      spacing: '20x15 cm or 25x25 cm (SRI)',
      suitableSoils: ['Clay', 'Clay loam', 'Waterlogged'],
      waterRequirement: 'Continuous flooding 5cm',
      irrigationSchedule: [
        'Puddling: Standing water',
        'Transplanting to tillering: 5cm water',
        'Panicle initiation: Critical stage',
        'Flowering: 5cm water',
        'Drain 15 days before harvest',
      ],
      fertilizerSchedule: [
        'Basal: DAP 50kg + MOP 30kg/acre',
        '21 days: Urea 35kg/acre',
        '42 days: Urea 35kg/acre',
      ],
      majorVarieties: ['Basmati 1121', 'Pusa 1509', 'IR-64', 'Samba Mahsuri'],
      expectedYield: '20-25 quintals/acre',
      mspPrice: 2203,
      commonDiseases: ['Blast', 'Brown spot', 'Bacterial leaf blight'],
      commonPests: ['Stem borer', 'Brown plant hopper', 'Leaf folder'],
      organicTips: [
        'SRI method saves 40% water',
        'Use Azolla as green manure',
        'Spray Pseudomonas for blast',
      ],
    ),
    'cotton': CropInfo(
      name: 'Cotton',
      nameHindi: 'कपास',
      nameMarathi: 'कापूस',
      aliases: ['kapas', 'kaapus', 'narma'],
      season: 'Kharif',
      category: CropCategory.fiber,
      sowingMonths: ['May', 'June'],
      harvestMonths: ['October', 'November', 'December'],
      durationDays: 180,
      seedRate: '2-2.5 kg/acre (Bt), 4-5 kg/acre (Desi)',
      spacing: '90x60 cm or 120x45 cm',
      suitableSoils: ['Black cotton soil', 'Deep loamy'],
      waterRequirement: '6-8 irrigations',
      irrigationSchedule: [
        'Sowing irrigation',
        'Vegetative: Every 15-20 days',
        'Flowering: Critical - every 10-12 days',
        'Boll formation: Every 12-15 days',
      ],
      fertilizerSchedule: [
        'Basal: 10:26:26 - 50kg/acre',
        '30 days: Urea 30kg/acre',
        '60 days: Urea 30kg + MOP 25kg/acre',
        '90 days: Urea 20kg/acre',
      ],
      majorVarieties: ['Bt Cotton varieties', 'RCH-2', 'Bunny', 'Bioseed'],
      expectedYield: '8-12 quintals/acre',
      mspPrice: 6620,
      commonDiseases: ['Wilt', 'Root rot', 'Grey mildew'],
      commonPests: ['Bollworm', 'Whitefly', 'Thrips', 'Aphids'],
      organicTips: [
        'Yellow sticky traps for whitefly',
        'Neem oil spray every 15 days',
        'Pheromone traps for bollworm',
      ],
    ),
    'soybean': CropInfo(
      name: 'Soybean',
      nameHindi: 'सोयाबीन',
      nameMarathi: 'सोयाबीन',
      aliases: ['soya', 'soyabean'],
      season: 'Kharif',
      category: CropCategory.pulse,
      sowingMonths: ['June', 'July'],
      harvestMonths: ['September', 'October'],
      durationDays: 100,
      seedRate: '28-32 kg/acre',
      spacing: '45x5 cm or 30x10 cm',
      suitableSoils: ['Loamy', 'Clay loam', 'Well-drained'],
      waterRequirement: '2-3 irrigations (if no rain)',
      irrigationSchedule: [
        'Flowering stage: Critical',
        'Pod filling: Critical',
      ],
      fertilizerSchedule: [
        'Basal: DAP 100kg/acre',
        'No nitrogen needed (legume)',
        'Rhizobium seed treatment essential',
      ],
      majorVarieties: ['JS-335', 'JS-9305', 'MAUS-71', 'NRC-86'],
      expectedYield: '8-12 quintals/acre',
      mspPrice: 4892,
      commonDiseases: ['Yellow mosaic', 'Anthracnose', 'Pod blight'],
      commonPests: ['Girdle beetle', 'Stem fly', 'Leaf miner'],
      organicTips: [
        'Seed treatment with Trichoderma',
        'Rhizobium inoculation mandatory',
        'Neem oil for pest control',
      ],
    ),
    'sugarcane': CropInfo(
      name: 'Sugarcane',
      nameHindi: 'गन्ना',
      nameMarathi: 'ऊस',
      aliases: ['ganna', 'oos', 'us'],
      season: 'Year-round',
      category: CropCategory.commercial,
      sowingMonths: ['February', 'March', 'October'],
      harvestMonths: ['December', 'January', 'February', 'March'],
      durationDays: 365,
      seedRate: '25000-30000 setts/acre',
      spacing: '90-120 cm rows',
      suitableSoils: ['Deep loamy', 'Clay loam', 'Well-drained'],
      waterRequirement: '8-10 irrigations',
      irrigationSchedule: [
        'Germination: Every 8-10 days',
        'Tillering: Every 10-12 days',
        'Grand growth: Every 10-15 days',
        'Maturity: Reduce irrigation',
      ],
      fertilizerSchedule: [
        'Basal: 10:26:26 - 100kg + Urea 50kg/acre',
        '45 days: Urea 75kg/acre',
        '90 days: Urea 75kg/acre',
        'Earthing up with fertilizer',
      ],
      majorVarieties: ['Co-86032', 'CoM-0265', 'Co-0238', 'VSI-434'],
      expectedYield: '400-500 quintals/acre',
      mspPrice: 315,
      commonDiseases: ['Red rot', 'Smut', 'Wilt'],
      commonPests: ['Early shoot borer', 'Top borer', 'Woolly aphid'],
      organicTips: [
        'Trash mulching for moisture',
        'Release Trichogramma for borers',
        'Use bio-fertilizers',
      ],
    ),
    'tomato': CropInfo(
      name: 'Tomato',
      nameHindi: 'टमाटर',
      nameMarathi: 'टोमॅटो',
      aliases: ['tamatar'],
      season: 'All seasons',
      category: CropCategory.vegetable,
      sowingMonths: ['June-July', 'September-October', 'January-February'],
      harvestMonths: ['After 60-70 days of transplanting'],
      durationDays: 120,
      seedRate: '150-200 gm/acre',
      spacing: '60x45 cm or 75x60 cm',
      suitableSoils: ['Sandy loam', 'Red soil', 'Well-drained'],
      waterRequirement: 'Every 4-5 days',
      irrigationSchedule: [
        'Regular irrigation needed',
        'Critical during flowering',
        'Avoid waterlogging',
      ],
      fertilizerSchedule: [
        'FYM: 10 tons/acre',
        'Basal: 19:19:19 - 50kg/acre',
        '20 days: Urea 25kg/acre',
        '40 days: 12:32:16 - 25kg/acre',
      ],
      majorVarieties: ['Pusa Ruby', 'Arka Vikas', 'PKM-1', 'Hybrid varieties'],
      expectedYield: '100-150 quintals/acre',
      mspPrice: 0,
      commonDiseases: [
        'Early blight',
        'Late blight',
        'Bacterial wilt',
        'Leaf curl'
      ],
      commonPests: ['Fruit borer', 'Whitefly', 'Leaf miner', 'Thrips'],
      organicTips: [
        'Mulching to prevent diseases',
        'Stake plants for better yield',
        'Neem oil for pest management',
      ],
    ),
    'onion': CropInfo(
      name: 'Onion',
      nameHindi: 'प्याज',
      nameMarathi: 'कांदा',
      aliases: ['pyaz', 'kanda', 'pyaaz'],
      season: 'Rabi/Kharif',
      category: CropCategory.vegetable,
      sowingMonths: ['October-November (Rabi)', 'June-July (Kharif)'],
      harvestMonths: ['March-April (Rabi)', 'October-November (Kharif)'],
      durationDays: 120,
      seedRate: '4-5 kg/acre',
      spacing: '15x10 cm',
      suitableSoils: ['Loamy', 'Sandy loam', 'Well-drained'],
      waterRequirement: 'Every 7-10 days',
      irrigationSchedule: [
        'Light frequent irrigation',
        'Stop 10-15 days before harvest',
        'Avoid waterlogging',
      ],
      fertilizerSchedule: [
        'FYM: 8-10 tons/acre',
        'Basal: 10:26:26 - 100kg/acre',
        '30 days: Urea 30kg/acre',
        '45 days: MOP 20kg/acre',
      ],
      majorVarieties: ['N-53', 'Agrifound Light Red', 'NHRDF Red', 'Nasik Red'],
      expectedYield: '80-120 quintals/acre',
      mspPrice: 0,
      commonDiseases: ['Purple blotch', 'Stemphylium blight', 'Basal rot'],
      commonPests: ['Thrips', 'Onion fly', 'Mites'],
      organicTips: [
        'Crop rotation essential',
        'Trichoderma for disease control',
        'Blue sticky traps for thrips',
      ],
    ),
    'potato': CropInfo(
      name: 'Potato',
      nameHindi: 'आलू',
      nameMarathi: 'बटाटा',
      aliases: ['aloo', 'batata', 'aaloo'],
      season: 'Rabi',
      category: CropCategory.vegetable,
      sowingMonths: ['October', 'November'],
      harvestMonths: ['February', 'March'],
      durationDays: 100,
      seedRate: '500-600 kg/acre (tubers)',
      spacing: '60x20 cm',
      suitableSoils: ['Sandy loam', 'Loamy', 'Well-drained'],
      waterRequirement: '8-10 irrigations',
      irrigationSchedule: [
        'After planting: Light irrigation',
        'Tuber initiation: Critical',
        'Bulking: Every 7-10 days',
        'Stop before harvest',
      ],
      fertilizerSchedule: [
        'FYM: 10 tons/acre',
        'Basal: DAP 100kg + MOP 50kg/acre',
        '30 days: Urea 55kg/acre (with earthing)',
        '50 days: Urea 55kg/acre',
      ],
      majorVarieties: ['Kufri Pukhraj', 'Kufri Jyoti', 'Kufri Chipsona'],
      expectedYield: '80-100 quintals/acre',
      mspPrice: 0,
      commonDiseases: ['Late blight', 'Early blight', 'Black scurf'],
      commonPests: ['Aphids', 'Cutworm', 'Potato tuber moth'],
      organicTips: [
        'Use certified seed potatoes',
        'Earthing up for quality',
        'Bordeaux mixture for blight',
      ],
    ),
    'chana': CropInfo(
      name: 'Chickpea',
      nameHindi: 'चना',
      nameMarathi: 'हरभरा',
      aliases: ['gram', 'channa', 'harbhara', 'bengal gram'],
      season: 'Rabi',
      category: CropCategory.pulse,
      sowingMonths: ['October', 'November'],
      harvestMonths: ['February', 'March'],
      durationDays: 110,
      seedRate: '30-35 kg/acre (Desi), 40-45 kg/acre (Kabuli)',
      spacing: '30x10 cm',
      suitableSoils: ['Loamy', 'Clay loam', 'Well-drained'],
      waterRequirement: '1-2 irrigations',
      irrigationSchedule: [
        'Pre-sowing irrigation',
        'Flowering stage (if needed)',
        'Avoid excess water',
      ],
      fertilizerSchedule: [
        'Basal: DAP 50kg/acre',
        'No nitrogen needed (legume)',
        'Rhizobium seed treatment',
      ],
      majorVarieties: ['JG-11', 'JG-16', 'Vijay', 'JAKI-9218', 'Kabuli Chana'],
      expectedYield: '8-10 quintals/acre',
      mspPrice: 5440,
      commonDiseases: ['Wilt', 'Root rot', 'Ascochyta blight'],
      commonPests: ['Pod borer', 'Cut worm', 'Aphids'],
      organicTips: [
        'Trichoderma seed treatment',
        'HNPV for pod borer',
        'Crop rotation with cereals',
      ],
    ),
    'groundnut': CropInfo(
      name: 'Groundnut',
      nameHindi: 'मूंगफली',
      nameMarathi: 'शेंगदाणा',
      aliases: ['peanut', 'mungfali', 'shengdana', 'moongfali'],
      season: 'Kharif/Summer',
      category: CropCategory.oilseed,
      sowingMonths: ['June-July (Kharif)', 'January-February (Summer)'],
      harvestMonths: ['October-November', 'May-June'],
      durationDays: 120,
      seedRate: '50-60 kg/acre',
      spacing: '30x10 cm',
      suitableSoils: ['Sandy loam', 'Light soils', 'Well-drained'],
      waterRequirement: '5-6 irrigations (Summer)',
      irrigationSchedule: [
        'Sowing irrigation',
        'Flowering: Critical stage',
        'Pegging: Critical stage',
        'Pod development',
      ],
      fertilizerSchedule: [
        'Gypsum: 200kg/acre at flowering',
        'Basal: SSP 100kg/acre',
        'Rhizobium seed treatment',
      ],
      majorVarieties: ['TAG-24', 'TG-37A', 'GG-20', 'ICGV-91114'],
      expectedYield: '8-10 quintals/acre',
      mspPrice: 6377,
      commonDiseases: ['Tikka disease', 'Collar rot', 'Stem rot'],
      commonPests: ['Leaf miner', 'Aphids', 'White grub'],
      organicTips: [
        'Gypsum essential for pod filling',
        'Seed treatment with Trichoderma',
        'Crop rotation recommended',
      ],
    ),
  };
}

/// Crop information model
class CropInfo {
  final String name;
  final String nameHindi;
  final String nameMarathi;
  final List<String> aliases;
  final String season;
  final CropCategory category;
  final List<String> sowingMonths;
  final List<String> harvestMonths;
  final int durationDays;
  final String seedRate;
  final String spacing;
  final List<String> suitableSoils;
  final String waterRequirement;
  final List<String> irrigationSchedule;
  final List<String> fertilizerSchedule;
  final List<String> majorVarieties;
  final String expectedYield;
  final double mspPrice;
  final List<String> commonDiseases;
  final List<String> commonPests;
  final List<String> organicTips;

  CropInfo({
    required this.name,
    required this.nameHindi,
    required this.nameMarathi,
    required this.aliases,
    required this.season,
    required this.category,
    required this.sowingMonths,
    required this.harvestMonths,
    required this.durationDays,
    required this.seedRate,
    required this.spacing,
    required this.suitableSoils,
    required this.waterRequirement,
    required this.irrigationSchedule,
    required this.fertilizerSchedule,
    required this.majorVarieties,
    required this.expectedYield,
    required this.mspPrice,
    required this.commonDiseases,
    required this.commonPests,
    required this.organicTips,
  });

  String toContextString() {
    return '''
Season: $season | Duration: $durationDays days
Sowing: ${sowingMonths.join(', ')}
Seed Rate: $seedRate
Varieties: ${majorVarieties.take(3).join(', ')}
Yield: $expectedYield
MSP: ₹$mspPrice/quintal
''';
  }

  String toDetailedString() {
    return '''
🌱 **$name Cultivation Guide**
_${nameHindi} / ${nameMarathi}_

**📅 Season:** $season
**⏱️ Duration:** $durationDays days
**🌡️ Sowing:** ${sowingMonths.join(', ')}
**🌾 Harvest:** ${harvestMonths.join(', ')}

**🌿 Seed Rate:** $seedRate
**📏 Spacing:** $spacing

**🏜️ Suitable Soils:**
${suitableSoils.map((s) => '• $s').join('\n')}

**💧 Irrigation:**
${irrigationSchedule.map((i) => '• $i').join('\n')}

**🧪 Fertilizer Schedule:**
${fertilizerSchedule.map((f) => '• $f').join('\n')}

**🌾 Popular Varieties:**
${majorVarieties.map((v) => '• $v').join('\n')}

**📊 Expected Yield:** $expectedYield
${mspPrice > 0 ? '**💰 MSP:** ₹$mspPrice/quintal' : ''}

**🐛 Common Pests:** ${commonPests.join(', ')}
**🦠 Common Diseases:** ${commonDiseases.join(', ')}

**🌿 Organic Tips:**
${organicTips.map((t) => '• $t').join('\n')}
''';
  }
}

enum CropCategory {
  cereal,
  pulse,
  oilseed,
  vegetable,
  fruit,
  fiber,
  spice,
  commercial,
}
