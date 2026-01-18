/// KisanForge AI - Crop Disease Database
/// Comprehensive database of crop diseases, symptoms, and treatments

class CropDiseaseDatabase {
  static final CropDiseaseDatabase _instance = CropDiseaseDatabase._internal();
  factory CropDiseaseDatabase() => _instance;
  CropDiseaseDatabase._internal();

  /// Get all diseases for a specific crop
  List<DiseaseInfo> getDiseasesForCrop(String cropName) {
    return _diseaseDatabase
        .where((d) => d.affectedCrops.contains(cropName.toLowerCase()))
        .toList();
  }

  /// Search diseases by symptoms
  List<DiseaseInfo> searchBySymptoms(List<String> symptoms) {
    return _diseaseDatabase.where((disease) {
      return symptoms.any((symptom) => 
        disease.symptoms.any((s) => 
          s.toLowerCase().contains(symptom.toLowerCase())
        )
      );
    }).toList();
  }

  /// Get disease by name
  DiseaseInfo? getDiseaseByName(String name) {
    try {
      return _diseaseDatabase.firstWhere(
        (d) => d.name.toLowerCase() == name.toLowerCase() ||
               d.nameLocal.toLowerCase() == name.toLowerCase()
      );
    } catch (e) {
      return null;
    }
  }

  /// Get all available crops
  List<String> getAvailableCrops() {
    final crops = <String>{};
    for (var disease in _diseaseDatabase) {
      crops.addAll(disease.affectedCrops);
    }
    return crops.toList()..sort();
  }

  // Comprehensive disease database
  static final List<DiseaseInfo> _diseaseDatabase = [
    // Rice Diseases
    DiseaseInfo(
      name: 'Rice Blast',
      nameLocal: 'तांदूळ ब्लास्ट',
      category: DiseaseCategory.fungal,
      affectedCrops: ['rice', 'paddy'],
      symptoms: [
        'Diamond-shaped lesions on leaves',
        'White to gray-green lesions with dark borders',
        'Neck rot causing panicle to break',
        'Nodes may turn black and break',
      ],
      symptomsLocal: [
        'पानांवर हिरा आकाराचे डाग',
        'गडद किनारी असलेले पांढरे ते राखाडी-हिरवे डाग',
        'कणसाला तुटवणारा गळा कुजणे',
        'नोड्स काळे पडू शकतात आणि तुटू शकतात',
      ],
      treatments: [
        Treatment(
          name: 'Tricyclazole 75% WP',
          dosage: '0.6g per liter of water',
          frequency: 'Spray at 15-day intervals',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Carbendazim 50% WP',
          dosage: '1g per liter of water',
          frequency: 'Spray when symptoms appear',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Neem oil spray',
          dosage: '5ml per liter of water',
          frequency: 'Weekly preventive spray',
          type: TreatmentType.organic,
        ),
      ],
      preventiveMeasures: [
        'Use resistant varieties',
        'Avoid excess nitrogen fertilizer',
        'Maintain proper water management',
        'Remove infected crop residues',
      ],
      severity: DiseaseSeverity.high,
      spreadRiskDays: 7,
      yieldLossPercent: 30,
    ),

    DiseaseInfo(
      name: 'Bacterial Leaf Blight',
      nameLocal: 'बॅक्टेरियल पानांचा करपा',
      category: DiseaseCategory.bacterial,
      affectedCrops: ['rice', 'paddy'],
      symptoms: [
        'Water-soaked lesions on leaf margins',
        'Yellow to white lesions along veins',
        'Leaves dry from tip to base',
        'Milky bacterial ooze in morning',
      ],
      symptomsLocal: [
        'पानाच्या कडांवर पाण्याने भिजलेले डाग',
        'शिरांसोबत पिवळे ते पांढरे डाग',
        'पाने टोकापासून पायापर्यंत सुकतात',
        'सकाळी दुधाळ बॅक्टेरियल स्त्राव',
      ],
      treatments: [
        Treatment(
          name: 'Streptomycin sulphate',
          dosage: '0.5g + Copper oxychloride 3g per liter',
          frequency: 'Spray at 10-day intervals',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Copper hydroxide',
          dosage: '2g per liter of water',
          frequency: 'Preventive spray before monsoon',
          type: TreatmentType.chemical,
        ),
      ],
      preventiveMeasures: [
        'Use certified disease-free seeds',
        'Avoid clipping of seedlings before transplanting',
        'Balanced fertilization',
        'Proper drainage',
      ],
      severity: DiseaseSeverity.high,
      spreadRiskDays: 5,
      yieldLossPercent: 25,
    ),

    // Cotton Diseases
    DiseaseInfo(
      name: 'Cotton Leaf Curl Virus',
      nameLocal: 'कापूस पान कुरळे विषाणू',
      category: DiseaseCategory.viral,
      affectedCrops: ['cotton'],
      symptoms: [
        'Upward curling of leaves',
        'Leaf veins become thickened',
        'Small enations on leaf undersurface',
        'Stunted plant growth',
        'Reduced boll formation',
      ],
      symptomsLocal: [
        'पाने वरच्या बाजूला कुरळे होणे',
        'पानांच्या शिरा जाड होणे',
        'पानाच्या खालच्या भागावर छोटे उंचवटे',
        'झाडाची वाढ खुंटणे',
        'बोंड कमी तयार होणे',
      ],
      treatments: [
        Treatment(
          name: 'Imidacloprid 17.8 SL',
          dosage: '0.5ml per liter (for whitefly control)',
          frequency: 'Spray when vector population is high',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Yellow sticky traps',
          dosage: '20 traps per acre',
          frequency: 'Install throughout season',
          type: TreatmentType.cultural,
        ),
      ],
      preventiveMeasures: [
        'Use virus-resistant Bt cotton varieties',
        'Remove and destroy infected plants',
        'Control whitefly population',
        'Avoid late sowing',
        'Maintain clean field borders',
      ],
      severity: DiseaseSeverity.critical,
      spreadRiskDays: 14,
      yieldLossPercent: 50,
    ),

    // Wheat Diseases
    DiseaseInfo(
      name: 'Wheat Rust (Brown)',
      nameLocal: 'गहू तांबेरा (तपकिरी)',
      category: DiseaseCategory.fungal,
      affectedCrops: ['wheat'],
      symptoms: [
        'Orange-brown pustules on leaves',
        'Pustules scattered randomly on leaf surface',
        'Reduced grain filling',
        'Premature drying of leaves',
      ],
      symptomsLocal: [
        'पानांवर नारिंगी-तपकिरी फोड',
        'पानाच्या पृष्ठभागावर फोड विखुरलेले',
        'दाणे भरणे कमी',
        'पाने अकाली वाळणे',
      ],
      treatments: [
        Treatment(
          name: 'Propiconazole 25 EC',
          dosage: '1ml per liter of water',
          frequency: 'Spray at first sign of infection',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Mancozeb 75 WP',
          dosage: '2.5g per liter of water',
          frequency: 'Preventive spray, repeat after 15 days',
          type: TreatmentType.chemical,
        ),
      ],
      preventiveMeasures: [
        'Grow rust-resistant varieties',
        'Early sowing to escape disease',
        'Balanced nitrogen application',
        'Remove volunteer wheat plants',
      ],
      severity: DiseaseSeverity.high,
      spreadRiskDays: 10,
      yieldLossPercent: 35,
    ),

    // Soybean Diseases
    DiseaseInfo(
      name: 'Soybean Yellow Mosaic',
      nameLocal: 'सोयाबीन पिवळा मोझॅक',
      category: DiseaseCategory.viral,
      affectedCrops: ['soybean'],
      symptoms: [
        'Yellow and green patches on leaves',
        'Leaf puckering and curling',
        'Stunted plant growth',
        'Reduced pod formation',
        'Delayed maturity',
      ],
      symptomsLocal: [
        'पानांवर पिवळे आणि हिरवे ठिपके',
        'पाने सुरकुटणे आणि कुरळे होणे',
        'झाडाची वाढ खुंटणे',
        'शेंगा कमी तयार होणे',
        'उशीरा पिकणे',
      ],
      treatments: [
        Treatment(
          name: 'Thiamethoxam 25 WG',
          dosage: '0.2g per liter (for aphid control)',
          frequency: 'Spray when vector activity is high',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Neem-based pesticides',
          dosage: '5ml per liter of water',
          frequency: 'Weekly spray',
          type: TreatmentType.organic,
        ),
      ],
      preventiveMeasures: [
        'Use virus-free certified seeds',
        'Early sowing',
        'Control aphid and whitefly vectors',
        'Remove infected plants immediately',
        'Maintain field hygiene',
      ],
      severity: DiseaseSeverity.medium,
      spreadRiskDays: 21,
      yieldLossPercent: 25,
    ),

    // Tomato Diseases
    DiseaseInfo(
      name: 'Late Blight',
      nameLocal: 'उशिरा करपा',
      category: DiseaseCategory.fungal,
      affectedCrops: ['tomato', 'potato'],
      symptoms: [
        'Water-soaked lesions on leaves',
        'White fungal growth on leaf underside',
        'Brown to black lesions on stems',
        'Fruit rot with firm brown lesions',
        'Rapid spread in cool, wet weather',
      ],
      symptomsLocal: [
        'पानांवर पाण्याने भिजलेले डाग',
        'पानाच्या खालच्या बाजूला पांढरी बुरशी',
        'देठांवर तपकिरी ते काळे डाग',
        'कठीण तपकिरी डाग असलेले फळ कुजणे',
        'थंड, ओल्या हवामानात जलद पसरणे',
      ],
      treatments: [
        Treatment(
          name: 'Metalaxyl + Mancozeb',
          dosage: '2.5g per liter of water',
          frequency: 'Spray every 7-10 days during risk period',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Copper oxychloride 50 WP',
          dosage: '3g per liter of water',
          frequency: 'Preventive spray before monsoon',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Bordeaux mixture',
          dosage: '1% solution',
          frequency: 'Spray at 10-day intervals',
          type: TreatmentType.organic,
        ),
      ],
      preventiveMeasures: [
        'Use resistant varieties',
        'Proper plant spacing for air circulation',
        'Avoid overhead irrigation',
        'Remove and destroy infected plants',
        'Crop rotation with non-solanaceous crops',
      ],
      severity: DiseaseSeverity.critical,
      spreadRiskDays: 3,
      yieldLossPercent: 80,
    ),

    // Maize Diseases
    DiseaseInfo(
      name: 'Fall Armyworm',
      nameLocal: 'लष्करी अळी',
      category: DiseaseCategory.pest,
      affectedCrops: ['maize', 'corn', 'sorghum'],
      symptoms: [
        'Holes in leaves with ragged edges',
        'Sawdust-like frass in leaf whorls',
        'Damaged growing points',
        'Larvae feeding inside cobs',
        'Windowing of leaves',
      ],
      symptomsLocal: [
        'पानांवर असमान कडा असलेली छिद्रे',
        'पानाच्या गाभ्यात भुसा सारखी विष्ठा',
        'खराब झालेले वाढीचे बिंदू',
        'कणसात खाणाऱ्या अळ्या',
        'पानांवर खिडक्या सारखी छिद्रे',
      ],
      treatments: [
        Treatment(
          name: 'Spinetoram 11.7 SC',
          dosage: '0.5ml per liter of water',
          frequency: 'Spray when larvae are young (1-2 instar)',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Emamectin benzoate 5 SG',
          dosage: '0.4g per liter of water',
          frequency: 'Spray targeting whorls',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Bacillus thuringiensis (Bt)',
          dosage: '2g per liter of water',
          frequency: 'Spray on young larvae',
          type: TreatmentType.biological,
        ),
        Treatment(
          name: 'Sand + lime mixture',
          dosage: 'Apply in leaf whorls',
          frequency: 'Early morning application',
          type: TreatmentType.cultural,
        ),
      ],
      preventiveMeasures: [
        'Early sowing to escape peak infestation',
        'Install pheromone traps (5 per acre)',
        'Encourage natural predators like birds',
        'Inter-cropping with legumes',
        'Scout fields regularly for egg masses',
      ],
      severity: DiseaseSeverity.high,
      spreadRiskDays: 7,
      yieldLossPercent: 40,
    ),

    // Sugarcane Diseases
    DiseaseInfo(
      name: 'Red Rot',
      nameLocal: 'लाल कुज',
      category: DiseaseCategory.fungal,
      affectedCrops: ['sugarcane'],
      symptoms: [
        'Yellowing and drying of third and fourth leaves',
        'Red discoloration in internal tissues',
        'White patches in red tissue when split',
        'Alcoholic smell from infected canes',
        'Hollow and shriveled canes',
      ],
      symptomsLocal: [
        'तिसऱ्या आणि चौथ्या पानांचे पिवळे पडणे आणि सुकणे',
        'अंतर्गत ऊतींमध्ये लाल रंग',
        'फाटल्यावर लाल ऊतींमध्ये पांढरे ठिपके',
        'संक्रमित उसातून दारूचा वास',
        'पोकळ आणि सुकलेले ऊस',
      ],
      treatments: [
        Treatment(
          name: 'Carbendazim 50 WP',
          dosage: 'Sett treatment at 0.1% for 15 minutes',
          frequency: 'Before planting',
          type: TreatmentType.chemical,
        ),
        Treatment(
          name: 'Hot water treatment',
          dosage: '52°C for 30 minutes',
          frequency: 'Before planting',
          type: TreatmentType.cultural,
        ),
      ],
      preventiveMeasures: [
        'Use disease-free setts from healthy fields',
        'Avoid water stagnation',
        'Destroy infected ratoon crops',
        'Rotate with non-susceptible crops',
        'Use resistant varieties',
      ],
      severity: DiseaseSeverity.high,
      spreadRiskDays: 30,
      yieldLossPercent: 50,
    ),
  ];
}

// Data classes
enum DiseaseCategory {
  fungal,
  bacterial,
  viral,
  pest,
  nutritional,
}

enum DiseaseSeverity {
  low,
  medium,
  high,
  critical,
}

enum TreatmentType {
  chemical,
  organic,
  biological,
  cultural,
}

class DiseaseInfo {
  final String name;
  final String nameLocal;
  final DiseaseCategory category;
  final List<String> affectedCrops;
  final List<String> symptoms;
  final List<String> symptomsLocal;
  final List<Treatment> treatments;
  final List<String> preventiveMeasures;
  final DiseaseSeverity severity;
  final int spreadRiskDays;
  final int yieldLossPercent;

  DiseaseInfo({
    required this.name,
    required this.nameLocal,
    required this.category,
    required this.affectedCrops,
    required this.symptoms,
    required this.symptomsLocal,
    required this.treatments,
    required this.preventiveMeasures,
    required this.severity,
    required this.spreadRiskDays,
    required this.yieldLossPercent,
  });
}

class Treatment {
  final String name;
  final String dosage;
  final String frequency;
  final TreatmentType type;

  Treatment({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.type,
  });
}
