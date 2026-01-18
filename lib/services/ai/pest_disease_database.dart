/// KisanForge AI - Pest & Disease Database
/// Comprehensive database of crop pests and diseases with treatments

class PestDiseaseDatabase {
  static final PestDiseaseDatabase _instance = PestDiseaseDatabase._internal();
  factory PestDiseaseDatabase() => _instance;
  PestDiseaseDatabase._internal();

  /// Search for pest or disease
  List<PestDiseaseInfo> searchPestDisease(String query) {
    final lower = query.toLowerCase();
    return _database.where((item) {
      return item.name.toLowerCase().contains(lower) ||
          item.nameHindi.contains(query) ||
          item.affectedCrops.any((c) => lower.contains(c.toLowerCase())) ||
          item.symptoms.any((s) => s.toLowerCase().contains(lower)) ||
          item.keywords.any((k) => lower.contains(k.toLowerCase()));
    }).toList();
  }

  /// Get diseases for a specific crop
  List<PestDiseaseInfo> getForCrop(String cropName) {
    final lower = cropName.toLowerCase();
    return _database.where((item) {
      return item.affectedCrops.any((c) => c.toLowerCase() == lower);
    }).toList();
  }

  /// Get by type
  List<PestDiseaseInfo> getByType(PestDiseaseType type) {
    return _database.where((item) => item.type == type).toList();
  }

  // ============ DATABASE ============

  static final List<PestDiseaseInfo> _database = [
    // ======== PESTS ========

    PestDiseaseInfo(
      name: 'Aphids',
      nameHindi: 'माहू / चेपा',
      type: PestDiseaseType.pest,
      affectedCrops: ['Wheat', 'Mustard', 'Cotton', 'Vegetables', 'Pulses'],
      symptoms: [
        'Tiny green/black insects on leaves and stems',
        'Curling and yellowing of leaves',
        'Sticky honeydew on leaves',
        'Black sooty mold growth',
        'Stunted plant growth',
      ],
      causes: [
        'Dry weather conditions',
        'Excess nitrogen fertilizer',
        'Lack of natural predators',
      ],
      chemicalTreatment: [
        'Imidacloprid 17.8 SL - 0.5 ml/litre',
        'Thiamethoxam 25 WG - 0.3 gm/litre',
        'Dimethoate 30 EC - 2 ml/litre',
      ],
      organicTreatment: [
        'Neem oil 5 ml/litre spray',
        'Soap solution spray (10 gm soap in 1 litre water)',
        'Release ladybird beetles (natural predators)',
        'Spray garlic-chilli extract',
      ],
      prevention: [
        'Avoid excess nitrogen',
        'Remove affected leaves early',
        'Encourage natural predators',
        'Use yellow sticky traps',
      ],
      severity: Severity.medium,
      keywords: [
        'mahu',
        'chepa',
        'sucking pest',
        'black insects',
        'curling leaves'
      ],
    ),

    PestDiseaseInfo(
      name: 'Bollworm',
      nameHindi: 'गुलाबी सुंडी',
      type: PestDiseaseType.pest,
      affectedCrops: ['Cotton', 'Chickpea', 'Pigeon pea', 'Tomato'],
      symptoms: [
        'Bore holes in bolls/fruits/pods',
        'Larvae inside bolls',
        'Shedding of flowers and bolls',
        'Reduced yield significantly',
        'Damaged seeds visible',
      ],
      causes: [
        'Monocropping of cotton',
        'Late sowing',
        'Warm and humid conditions',
      ],
      chemicalTreatment: [
        'Profenofos 50 EC - 2 ml/litre',
        'Emamectin benzoate 5 SG - 0.4 gm/litre',
        'Spinosad 45 SC - 0.3 ml/litre',
      ],
      organicTreatment: [
        'Bt spray - 2 gm/litre',
        'HNPV (Nuclear Polyhedrosis Virus) - 250 LE/ha',
        'Neem seed kernel extract 5%',
        'Pheromone traps for monitoring',
        'Release Trichogramma egg parasites',
      ],
      prevention: [
        'Install pheromone traps at 5/acre',
        'Early sowing recommended',
        'Destroy crop residues',
        'Practice crop rotation',
        'Use Bt cotton varieties',
      ],
      severity: Severity.high,
      keywords: [
        'bollworm',
        'pink bollworm',
        'sundi',
        'boll damage',
        'pod borer'
      ],
    ),

    PestDiseaseInfo(
      name: 'Stem Borer',
      nameHindi: 'तना छेदक',
      type: PestDiseaseType.pest,
      affectedCrops: ['Rice', 'Sugarcane', 'Maize', 'Sorghum'],
      symptoms: [
        'Dead heart in young plants',
        'White ear heads (empty panicles)',
        'Bore holes in stem',
        'Wilting of central shoot',
        'Sawdust-like frass near holes',
      ],
      causes: [
        'Stubbles left in field',
        'Continuous cropping',
        'Late transplanting',
      ],
      chemicalTreatment: [
        'Cartap hydrochloride 4G - 10 kg/acre granules',
        'Chlorantraniliprole 0.4 GR - 4 kg/acre',
        'Fipronil 0.3 G - 10 kg/acre',
      ],
      organicTreatment: [
        'Release Trichogramma japonicum - 50,000/acre',
        'Pheromone traps for monitoring',
        'Neem cake application in nursery',
        'Light traps for adult moths',
      ],
      prevention: [
        'Remove and destroy stubbles',
        'Early planting/transplanting',
        'Balanced fertilizer use',
        'Avoid ratooning infested crops',
        'Maintain field sanitation',
      ],
      severity: Severity.high,
      keywords: [
        'dead heart',
        'white ear',
        'tana chhedak',
        'borer',
        'stem damage'
      ],
    ),

    PestDiseaseInfo(
      name: 'Whitefly',
      nameHindi: 'सफ़ेद मक्खी',
      type: PestDiseaseType.pest,
      affectedCrops: ['Cotton', 'Tomato', 'Brinjal', 'Chilli', 'Okra'],
      symptoms: [
        'Tiny white flying insects under leaves',
        'Yellow mosaic pattern on leaves',
        'Leaf curling and distortion',
        'Sooty mold on honeydew',
        'Premature leaf drop',
        'Virus transmission',
      ],
      causes: [
        'Hot and dry weather',
        'Weedy fields',
        'Continuous vegetable cropping',
      ],
      chemicalTreatment: [
        'Diafenthiuron 50 WP - 1 gm/litre',
        'Pyriproxyfen 10 EC - 1 ml/litre',
        'Spiromesifen 22.9 SC - 0.5 ml/litre',
      ],
      organicTreatment: [
        'Yellow sticky traps - 20/acre',
        'Neem oil 2-3 ml/litre',
        'Spray with soap solution',
        'Verticillium lecanii biocontrol',
      ],
      prevention: [
        'Remove weeds regularly',
        'Avoid summer vegetables near cotton',
        'Use reflective mulches',
        'Install yellow sticky traps',
        'Crop-free period between seasons',
      ],
      severity: Severity.high,
      keywords: ['safed makhi', 'white fly', 'leaf curl', 'virus', 'mosaic'],
    ),

    PestDiseaseInfo(
      name: 'Fruit Borer',
      nameHindi: 'फल छेदक',
      type: PestDiseaseType.pest,
      affectedCrops: ['Tomato', 'Brinjal', 'Capsicum', 'Okra'],
      symptoms: [
        'Holes in fruits',
        'Larvae inside fruits',
        'Fruit rotting',
        'Early fruit drop',
        'Damaged fruits unfit for sale',
      ],
      causes: [
        'Previous season infestation',
        'Nearby infested fields',
        'Lack of monitoring',
      ],
      chemicalTreatment: [
        'Indoxacarb 14.5 SC - 0.5 ml/litre',
        'Chlorantraniliprole 18.5 SC - 0.3 ml/litre',
        'Lambda cyhalothrin 5 EC - 0.5 ml/litre',
      ],
      organicTreatment: [
        'Bt spray 2 gm/litre weekly',
        'HNPV for Helicoverpa',
        'Pheromone traps 5/acre',
        'Neem oil spray 5 ml/litre',
        'Hand picking of affected fruits',
      ],
      prevention: [
        'Install pheromone traps at transplanting',
        'Regular monitoring of fruits',
        'Remove and destroy damaged fruits',
        'Grow marigold as trap crop',
        'Practice crop rotation',
      ],
      severity: Severity.high,
      keywords: ['fruit damage', 'bore hole', 'fal chhedak', 'tomato borer'],
    ),

    PestDiseaseInfo(
      name: 'Thrips',
      nameHindi: 'थ्रिप्स',
      type: PestDiseaseType.pest,
      affectedCrops: ['Onion', 'Chilli', 'Cotton', 'Groundnut', 'Grapes'],
      symptoms: [
        'Silvery streaks on leaves',
        'Curling of leaf tips',
        'White patches on leaves',
        'Stunted growth',
        'Flower and fruit drop',
      ],
      causes: [
        'Dry hot weather',
        'Water stress',
        'Dense planting',
      ],
      chemicalTreatment: [
        'Fipronil 5 SC - 1.5 ml/litre',
        'Spinosad 45 SC - 0.3 ml/litre',
        'Acetamiprid 20 SP - 0.3 gm/litre',
      ],
      organicTreatment: [
        'Blue sticky traps - 20/acre',
        'Neem oil 3 ml/litre',
        'Beauveria bassiana spray',
        'Spray tobacco decoction',
      ],
      prevention: [
        'Maintain adequate moisture',
        'Avoid water stress',
        'Remove plant debris',
        'Install blue sticky traps early',
        'Mulching to maintain moisture',
      ],
      severity: Severity.medium,
      keywords: ['thrips', 'silver streaks', 'onion pest', 'chilli pest'],
    ),

    // ======== DISEASES ========

    PestDiseaseInfo(
      name: 'Rust (Wheat/Grams)',
      nameHindi: 'गेरुआ रोग',
      type: PestDiseaseType.disease,
      affectedCrops: ['Wheat', 'Chickpea', 'Groundnut', 'Soybean'],
      symptoms: [
        'Orange-brown pustules on leaves',
        'Powdery spores when touched',
        'Yellowing of infected leaves',
        'Premature drying of plants',
        'Reduced grain filling',
      ],
      causes: [
        'Cool and humid weather',
        'Dew on leaves',
        'Susceptible varieties',
        'Wind-borne spores',
      ],
      chemicalTreatment: [
        'Propiconazole 25 EC - 1 ml/litre',
        'Tebuconazole 25.9 EC - 1 ml/litre',
        'Mancozeb 75 WP - 2.5 gm/litre',
      ],
      organicTreatment: [
        'Spray milk solution 1:10',
        'Trichoderma viride spray',
        'Remove infected plant parts',
        'Sulphur dusting 25 kg/ha',
      ],
      prevention: [
        'Use resistant varieties',
        'Early sowing',
        'Avoid excess nitrogen',
        'Destroy volunteer plants',
        'Spray preventively if humid',
      ],
      severity: Severity.high,
      keywords: [
        'gerua',
        'rust',
        'orange spots',
        'brown pustules',
        'wheat disease'
      ],
    ),

    PestDiseaseInfo(
      name: 'Blast (Rice)',
      nameHindi: 'झुलसा रोग',
      type: PestDiseaseType.disease,
      affectedCrops: ['Rice', 'Finger millet'],
      symptoms: [
        'Diamond-shaped spots on leaves',
        'Grey center with brown border',
        'Node/neck blackening',
        'Panicle blast - empty grains',
        'Complete drying of leaves',
      ],
      causes: [
        'Excess nitrogen use',
        'High humidity >90%',
        'Temperature 25-28°C',
        'Water stress',
      ],
      chemicalTreatment: [
        'Tricyclazole 75 WP - 0.6 gm/litre',
        'Isoprothiolane 40 EC - 1.5 ml/litre',
        'Carbendazim 50 WP - 1 gm/litre',
      ],
      organicTreatment: [
        'Pseudomonas fluorescens spray',
        'Trichoderma seed treatment',
        'Silicon application for resistance',
        'Avoid excess nitrogen',
      ],
      prevention: [
        'Use resistant varieties',
        'Balanced fertilizer - avoid excess N',
        'Maintain proper water level',
        'Treat seeds before sowing',
        'Remove infected stubbles',
      ],
      severity: Severity.high,
      keywords: [
        'blast',
        'jhulsa',
        'rice disease',
        'diamond spots',
        'neck blast'
      ],
    ),

    PestDiseaseInfo(
      name: 'Wilt (Fusarium/Bacterial)',
      nameHindi: 'मुरझान / उकटा रोग',
      type: PestDiseaseType.disease,
      affectedCrops: ['Cotton', 'Chickpea', 'Pigeon pea', 'Tomato', 'Brinjal'],
      symptoms: [
        'Sudden wilting of plants',
        'Yellowing of lower leaves first',
        'Browning of vascular tissue',
        'Plant dies while green',
        'One-sided wilting initially',
      ],
      causes: [
        'Soil-borne fungus/bacteria',
        'Waterlogged conditions',
        'Infected seeds',
        'Continuous cropping',
      ],
      chemicalTreatment: [
        'Carbendazim 50 WP - 1 gm/litre drench',
        'Copper oxychloride 50 WP - 2.5 gm/litre',
        'Captan 50 WP seed treatment',
      ],
      organicTreatment: [
        'Trichoderma viride 4 gm/kg seed treatment',
        'Pseudomonas fluorescens drench',
        'Neem cake 250 kg/ha',
        'Add organic matter to soil',
      ],
      prevention: [
        'Use resistant varieties',
        'Crop rotation with cereals',
        'Treat seeds before sowing',
        'Improve drainage',
        'Apply lime if soil is acidic',
        'Avoid waterlogging',
      ],
      severity: Severity.high,
      keywords: [
        'wilt',
        'murjhan',
        'ukta',
        'wilting',
        'dying plant',
        'fusarium'
      ],
    ),

    PestDiseaseInfo(
      name: 'Powdery Mildew',
      nameHindi: 'भभूतिया रोग',
      type: PestDiseaseType.disease,
      affectedCrops: ['Cucurbits', 'Grapes', 'Mango', 'Wheat', 'Peas'],
      symptoms: [
        'White powdery coating on leaves',
        'Powder spreads to stems and fruits',
        'Leaf curling and distortion',
        'Premature leaf drop',
        'Reduced fruit quality',
      ],
      causes: [
        'High humidity with dry leaves',
        'Shaded conditions',
        'Dense planting',
        'Temperature 20-25°C',
      ],
      chemicalTreatment: [
        'Sulfur 80 WP - 2.5 gm/litre',
        'Karathane 48 EC - 0.5 ml/litre',
        'Hexaconazole 5 EC - 1 ml/litre',
      ],
      organicTreatment: [
        'Milk spray 1:10 ratio weekly',
        'Baking soda 5 gm/litre + soap',
        'Sulphur dusting 25 kg/ha',
        'Neem oil 2 ml/litre',
      ],
      prevention: [
        'Proper plant spacing',
        'Avoid overhead irrigation',
        'Improve air circulation',
        'Remove affected leaves',
        'Grow resistant varieties',
      ],
      severity: Severity.medium,
      keywords: ['powdery', 'bhabhutiya', 'white powder', 'mildew', 'fungus'],
    ),

    PestDiseaseInfo(
      name: 'Late Blight',
      nameHindi: 'झुलसा / पछेती अंगमारी',
      type: PestDiseaseType.disease,
      affectedCrops: ['Potato', 'Tomato'],
      symptoms: [
        'Water-soaked lesions on leaves',
        'Brown-black spots spreading fast',
        'White fungal growth under leaves',
        'Rapid death of foliage',
        'Tuber rotting in potato',
      ],
      causes: [
        'Cool humid weather (15-20°C)',
        'Rain and fog',
        'Infected seed tubers',
        'Wind-spread spores',
      ],
      chemicalTreatment: [
        'Mancozeb 75 WP - 2.5 gm/litre',
        'Metalaxyl + Mancozeb - 2.5 gm/litre',
        'Cymoxanil + Mancozeb - 2 gm/litre',
        'Chlorothalonil 75 WP - 2 gm/litre',
      ],
      organicTreatment: [
        'Bordeaux mixture 1%',
        'Copper hydroxide spray',
        'Remove infected plants immediately',
        'Good airflow with proper spacing',
      ],
      prevention: [
        'Use certified disease-free seed',
        'Plant resistant varieties',
        'Avoid overhead irrigation',
        'Spray preventively in humid weather',
        'Destroy infected plant debris',
        'Maintain good drainage',
      ],
      severity: Severity.critical,
      keywords: [
        'blight',
        'jhulsa',
        'potato disease',
        'tomato disease',
        'black spots'
      ],
    ),

    PestDiseaseInfo(
      name: 'Yellow Mosaic Virus',
      nameHindi: 'पीला मोज़ेक विषाणु',
      type: PestDiseaseType.disease,
      affectedCrops: ['Soybean', 'Moong', 'Urad', 'French bean'],
      symptoms: [
        'Yellow patches on leaves',
        'Mosaic pattern - green and yellow',
        'Leaf puckering and curling',
        'Stunted growth',
        'Poor pod formation',
        'Reduced seed size',
      ],
      causes: [
        'Transmitted by whitefly',
        'Infected seeds',
        'Weed hosts nearby',
      ],
      chemicalTreatment: [
        'Control whitefly vector:',
        'Imidacloprid 17.8 SL - 0.5 ml/litre',
        'Thiamethoxam 25 WG - 0.3 gm/litre',
        'No direct cure for virus',
      ],
      organicTreatment: [
        'Yellow sticky traps for whitefly',
        'Neem oil 3 ml/litre spray',
        'Remove infected plants',
        'Grow barrier crops',
      ],
      prevention: [
        'Use virus-resistant varieties',
        'Control whitefly population',
        'Remove and destroy infected plants',
        'Avoid continuous legume cropping',
        'Weed management important',
        'Use certified seeds',
      ],
      severity: Severity.high,
      keywords: ['yellow mosaic', 'peela rog', 'virus', 'yellow spots', 'YMV'],
    ),

    PestDiseaseInfo(
      name: 'Downy Mildew',
      nameHindi: 'मृदुरोमिल आसिता',
      type: PestDiseaseType.disease,
      affectedCrops: ['Grapes', 'Cucurbits', 'Bajra', 'Maize'],
      symptoms: [
        'Yellow patches on upper leaf surface',
        'White-grey fungal growth under leaf',
        'Angular spots limited by veins',
        'Leaf browning and death',
        'Poor fruit development',
      ],
      causes: [
        'High humidity >80%',
        'Wet weather',
        'Cool nights with warm days',
        'Poor air circulation',
      ],
      chemicalTreatment: [
        'Metalaxyl 35 WS - seed treatment',
        'Mancozeb 75 WP - 2.5 gm/litre',
        'Copper oxychloride - 2.5 gm/litre',
        'Fosetyl-Al 80 WP - 2 gm/litre',
      ],
      organicTreatment: [
        'Bordeaux mixture 1%',
        'Copper-based fungicides',
        'Improve air circulation',
        'Remove infected leaves',
      ],
      prevention: [
        'Resistant varieties',
        'Proper spacing for air flow',
        'Avoid evening irrigation',
        'Destroy crop residue',
        'Seed treatment before sowing',
      ],
      severity: Severity.medium,
      keywords: [
        'downy',
        'mildew',
        'grey growth',
        'cucumber disease',
        'grape disease'
      ],
    ),
  ];
}

/// Pest/Disease information model
class PestDiseaseInfo {
  final String name;
  final String nameHindi;
  final PestDiseaseType type;
  final List<String> affectedCrops;
  final List<String> symptoms;
  final List<String> causes;
  final List<String> chemicalTreatment;
  final List<String> organicTreatment;
  final List<String> prevention;
  final Severity severity;
  final List<String> keywords;

  PestDiseaseInfo({
    required this.name,
    required this.nameHindi,
    required this.type,
    required this.affectedCrops,
    required this.symptoms,
    required this.causes,
    required this.chemicalTreatment,
    required this.organicTreatment,
    required this.prevention,
    required this.severity,
    required this.keywords,
  });

  String toDetailedString() {
    final typeIcon = type == PestDiseaseType.pest ? '🐛' : '🦠';
    final severityIcon = severity == Severity.critical
        ? '🔴'
        : severity == Severity.high
            ? '🟠'
            : severity == Severity.medium
                ? '🟡'
                : '🟢';

    return '''
$typeIcon **$name**
_${nameHindi}_

$severityIcon **Severity:** ${severity.name.toUpperCase()}

**Affected Crops:** ${affectedCrops.join(', ')}

**🔍 Symptoms:**
${symptoms.map((s) => '• $s').join('\n')}

**📋 Causes:**
${causes.map((c) => '• $c').join('\n')}

**💊 Chemical Treatment:**
${chemicalTreatment.map((t) => '• $t').join('\n')}

**🌿 Organic Treatment:**
${organicTreatment.map((t) => '• $t').join('\n')}

**🛡️ Prevention:**
${prevention.map((p) => '• $p').join('\n')}

_Always follow label instructions for chemical use. Prefer organic methods when possible._
''';
  }
}

enum PestDiseaseType {
  pest,
  disease,
}

enum Severity {
  low,
  medium,
  high,
  critical,
}
