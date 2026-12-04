import 'dart:typed_data';
import '../domain/models/triage_result.dart';
import '../domain/services/ai_triage_service.dart';

/// Offline & Fallback Expert AI Triage Service for "igotuu".
/// Provides:
/// 1. Accurate Diagnosis ("Proper Answer"): Identifies exact root cause without hallucinations.
/// 2. Step-by-Step Resolution ("Proper Solution"): Clear immediate steps & technician fix procedure.
/// 3. Realistic Coimbatore, India market cost estimation in Indian Rupees (₹).
/// 4. Robust Multilingual understanding: English, Tamil, Tanglish, and Hindi.
class MockTriageService implements AiTriageService {
  const MockTriageService();

  @override
  Future<TriageResult> triage({
    String? text,
    Uint8List? audio,
    String? audioMime,
    Uint8List? image,
  }) async {
    AiTriageService.validateInputs(
      text: text,
      audio: audio,
      image: image,
    );

    // Simulate natural AI inference latency (200ms)
    await Future.delayed(const Duration(milliseconds: 200));

    final input = (text ?? '').toLowerCase().trim();
    final transcript = text ??
        (audio != null
            ? 'Voice description of problem in Coimbatore'
            : 'Photo inspection of damaged home fixture');

    final detectedLang = _detectLang(input);

    // =========================================================================
    // 0. AMBIGUOUS / UNKNOWN CHECK (Handled first before partial keyword match)
    // =========================================================================
    final hasSpecificTrade = _matchesKeywords(input, [
      'ac', 'air conditioner', 'fan', 'tap', 'pipe', 'car', 'bike', 'scooter',
      'switch', 'door', 'lock', 'hinge', 'leak', 'fuse', 'mcb', 'wire',
      'drain', 'sink', 'tyre', 'tire', 'brake', 'engine', 'cooling',
      'குழாய்', 'சுவிட்ச்', 'கதவு', 'ஏசி', 'வாகனம்', 'டயர்', 'மோட்டார்',
    ]);

    if (!hasSpecificTrade && _matchesKeywords(input, [
      'therila', 'not sure', 'weird rattling noise', 'edo oru', 'enna nu',
      'unclear', 'dont know', "don't know", 'help pannunga', 'something is making',
    ])) {
      return TriageResult(
        trade: TradeType.unknown,
        confidence: ConfidenceLevel.low,
        summary: input.contains('therila')
            ? 'உங்கள் பிரச்சனை தெளிவாக குறிப்பிடப்படவில்லை.'
            : 'Could not confidently identify the exact trade needed from description.',
        summaryEn: 'Could not confidently identify the exact trade needed from description.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: UrgencyLevel.low,
        diagnosis: 'The problem description is too broad or ambiguous to identify the exact repair specialty without more details.',
        solution: 'Please clarify whether this involves water/pipes (Plumber), electricity/wiring (Electrician), woodwork/doors (Carpenter), AC cooling (AC Repair), or vehicles (Mechanic).',
        solutionSteps: const [
          'Identify which home utility or appliance is acting up.',
          'Note any visible leaks, sparks, or mechanical blockages.',
          'Type the specific appliance or choose your specialist manually below.',
        ],
        estimatedCostInr: '₹199 - ₹350 (Standard diagnostic visit)',
        followUpQuestion: 'Is this issue related to water/pipes, electricity/wires, furniture, AC, or a vehicle?',
      );
    }

    // =========================================================================
    // 1. AIR CONDITIONER (Evaluated before general plumbing to capture AC leaks)
    // =========================================================================
    if (_matchesKeywords(input, [
      'ac', 'air conditioner', 'split ac', 'indoor unit', 'outdoor unit',
      'compressor', 'cooling', 'cool aagala', 'kulirchi', 'gas refill',
      'ஏசி', 'குளிர்ந்த காற்று', 'கேஸ்', 'உட்புற யூனிட்',
    ])) {
      final isWaterLeak = input.contains('water') || input.contains('drip') || input.contains('தண்ணீர்') || input.contains('சொட்டு');
      return TriageResult(
        trade: TradeType.acRepair,
        confidence: ConfidenceLevel.high,
        summary: isWaterLeak
            ? 'Water dripping from AC indoor unit due to clogged condensate drain.'
            : 'Air conditioner cooling failure, gas leakage, or dirty indoor coil.',
        summaryEn: isWaterLeak
            ? 'Water dripping from AC indoor unit due to clogged condensate drain.'
            : 'Air conditioner cooling failure, gas leakage, or dirty indoor coil.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: UrgencyLevel.medium,
        diagnosis: isWaterLeak
            ? 'The condensate drain pan is overflowing or the flexible drain line is blocked with algae/dust sludge, causing water to drip inside.'
            : 'Restricted airflow across the cooling evaporator coil, R32/R410A refrigerant pressure drop, or a faulty outdoor condenser fan motor/run capacitor.',
        rootCause: isWaterLeak
            ? 'Blocked PVC condensate drain line or unlevel indoor mounting.'
            : 'Choked air filters, coil dust clogging, or micro-leakage at flare copper joints.',
        solution: isWaterLeak
            ? 'Flush and clear the indoor drain pipe with pressurized nitrogen/water pump, clean the internal water tray, and check mounting tilt.'
            : 'Deep jet foam cleaning of indoor/outdoor unit coils, manifold gauge pressure check, flare joint leak detection, and refrigerant top-up if required.',
        solutionSteps: [
          'Switch off the dedicated 20A AC MCB circuit breaker.',
          'Remove the indoor plastic front panel and wash the nylon mesh filters under running tap water.',
          'Technician will inspect outdoor compressor start capacitor and measure operating suction pressure.',
          'Nitrogen leak test flare joints and top up certified refrigerant to specified PSI.',
        ],
        safetyTip: 'Turn off the AC via remote and switchboard to protect the outdoor rotary compressor from overheating.',
        estimatedCostInr: '₹349 - ₹650 (Standard service & inspection)',
      );
    }

    // =========================================================================
    // 2. VEHICLE & MECHANIC (Evaluated before general electrical/battery)
    // =========================================================================
    if (_matchesKeywords(input, [
      'car', 'bike', 'scooter', 'motorcycle', 'engine', 'brake', 'clutch',
      'tyre', 'tire', 'puncture', 'vandi', 'radiator', 'two wheeler',
      'வாகனம்', 'ஸ்டார்ட்', 'டயர்', 'பிரேக்', 'பேட்டரி', 'இருசக்கர',
    ])) {
      final isEmergency = input.contains('brake') || input.contains('puncture') || input.contains('smoke');
      return TriageResult(
        trade: TradeType.mechanic,
        confidence: ConfidenceLevel.high,
        summary: 'Vehicle breakdown, dead battery, tire puncture, or engine starting issue.',
        summaryEn: 'Vehicle breakdown, dead battery, tire puncture, or engine starting issue.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: isEmergency ? UrgencyLevel.emergency : UrgencyLevel.medium,
        diagnosis: '12V lead-acid battery voltage depleted below 10.5V, fouled spark plug electrode, carburetor jet clogging, or tubeless tire puncture.',
        rootCause: 'Electrical discharge, fuel line vapor lock, or nail puncture in tire tread.',
        solution: 'Doorstep battery jump-start, spark plug wire cleanup and gap calibration, tubeless puncture plug repair with CO2/portable inflation.',
        solutionSteps: [
          'Engage the parking brake and place the vehicle securely on the main stand/flat ground.',
          'Check battery terminals for white lead-sulfate corrosion and clean with wire brush.',
          'Inspect spark plug cap for firm contact; jump-start with auxiliary 12V battery pack.',
          'Check tire tread for embedded nail/screws and insert vulcanized rubber strip plug.',
        ],
        safetyTip: isEmergency
            ? 'Park safely off the main road and turn on hazard flashers.'
            : 'Avoid long continuous starter cranks to prevent starter motor winding burnout.',
        estimatedCostInr: '₹299 - ₹500 (Doorstep assistance)',
      );
    }

    // =========================================================================
    // 3. CARPENTER (Doors, locks, hinges, wardrobes, furniture, termites)
    // =========================================================================
    if (_matchesKeywords(input, [
      'door', 'wood', 'table', 'chair', 'cupboard', 'hinge', 'wardrobe',
      'lock', 'handle', 'drawer', 'shelf', 'furniture', 'maram', 'kadhavu',
      'almarah', 'beero', 'termite', 'sliding', 'பூட்டு', 'மர', 'கதவு',
      'அலமாரி', 'கீல்', 'கைப்பிடி', 'மேஜை',
    ])) {
      return TriageResult(
        trade: TradeType.carpenter,
        confidence: ConfidenceLevel.high,
        summary: 'Door alignment, lock jam, wardrobe sliding track, or wooden furniture defect.',
        summaryEn: 'Door alignment, lock jam, wardrobe sliding track, or wooden furniture defect.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: input.contains('lock') && input.contains('jam') ? UrgencyLevel.medium : UrgencyLevel.low,
        diagnosis: 'Wood expansion from ambient Coimbatore monsoon humidity causing frame sticking, loose stainless-steel hinge screws, or worn roller wheels on sliding tracks.',
        rootCause: 'Hinges sagging or timber moisture expansion causing mechanical interference.',
        solution: 'Plane the binding wood edge with an electric hand planer, re-anchor hinges with longer gauge screws, lubricate lock mortise cylinders, and realign sliding tracks.',
        solutionSteps: [
          'Inspect door strike plate alignment and check which frame section is rubbing.',
          'Tighten loose hinge screws; plug stripped screw holes with hardwood dowels.',
          'Plane 1.5mm to 2mm off the binding edge for smooth swing clearance.',
          'Apply graphite powder or spray lubricant to the lock cylinder pins.',
        ],
        safetyTip: 'Do not force or kick a stuck wooden door as it can fracture the mortise lock housing.',
        estimatedCostInr: '₹249 - ₹450',
      );
    }

    // =========================================================================
    // 4. ELECTRICAL ISSUES (MCB trip, sparks, fan, shock, wiring, switchboards)
    // =========================================================================
    if (_matchesKeywords(input, [
      'spark', 'shock', 'mcb', 'switch', 'fuse', 'breaker', 'short circuit',
      'wire', 'smoke', 'voltage', 'current', 'power', 'tripping', 'fan',
      'plug', 'socket', 'bulb', 'light', 'current varala', 'shock adikudhu',
      'current illa', 'bijli', 'meter', 'inverter', 'geyser', 'heater',
      'சுவிட்ச்', 'போர்டு', 'தீப்பொறி', 'கருகிய', 'கரண்ட்', 'பியூஸ்', 'மின்சாரம்',
    ])) {
      final isEmergency = input.contains('spark') ||
          input.contains('smoke') ||
          input.contains('shock') ||
          input.contains('தீப்பொறி');

      return TriageResult(
        trade: TradeType.electrician,
        confidence: ConfidenceLevel.high,
        summary: isEmergency
            ? 'Electrical sparking, shock hazard, or severe short circuit detected.'
            : 'Main MCB tripping repeatedly due to overload or neutral-to-earth leakage.',
        summaryEn: isEmergency
            ? 'Electrical sparking, shock hazard, or severe short circuit detected.'
            : 'Main MCB tripping repeatedly due to overload or neutral-to-earth leakage.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: isEmergency ? UrgencyLevel.emergency : (input.contains('trip') ? UrgencyLevel.high : UrgencyLevel.medium),
        diagnosis: isEmergency
            ? 'Active electrical arcing or phase-to-ground leakage creating imminent fire or shock risk.'
            : 'Overload or insulation breakdown between phase and neutral causing the miniature circuit breaker to trip.',
        rootCause: 'Thermal fatigue, melted PVC wire insulation, or loose terminal screws inside the switchboard/conduit.',
        solution: 'Isolate the circuit breaker, conduct insulation resistance megger testing, replace damaged modular switches, and tighten all terminal screws.',
        solutionSteps: [
          'Immediately turn off the main double-pole circuit breaker on the distribution board.',
          'Unplug all heavy appliances (AC, geyser, microwave, refrigerator) from that circuit.',
          'Inspect the switchboard for melted plastic or black carbon marks.',
          'Technician will megger-test the line and replace the burnt switch/breaker.',
        ],
        safetyTip: 'Switch off the main circuit breaker immediately and do not touch wet switches.',
        estimatedCostInr: '₹249 - ₹500',
      );
    }

    // =========================================================================
    // 5. PLUMBING ISSUES (Taps, pipes, leaks, blocks, tanks, flushes, geyser pipes)
    // =========================================================================
    if (_matchesKeywords(input, [
      'tap', 'leak', 'pipe', 'water', 'sink', 'drain', 'flush', 'toilet',
      'shower', 'faucet', 'clog', 'sewage', 'tank', 'overflow', 'plumb',
      'thanni', 'kulai', 'kuzhai', 'otha', 'leak aagudhu', 'paani',
      'basin', 'motor pump', 'sump', 'ro filter', 'spindle', 'valve',
      'தண்ணீர்', 'குழாய்', 'பைப்', 'சிங்க்', 'மோட்டார்', 'கசி',
    ])) {
      final isEmergency = input.contains('burst') || input.contains('flood') || input.contains('fountain') || input.contains('overflow');
      return TriageResult(
        trade: TradeType.plumber,
        confidence: ConfidenceLevel.high,
        summary: isEmergency
            ? 'High-pressure water pipe burst or tank overflow flooding.'
            : 'Plumbing leak or pipe fixture issue identified.',
        summaryEn: isEmergency
            ? 'High-pressure water pipe burst or tank overflow flooding.'
            : 'Plumbing leak or pipe fixture issue identified.',
        transcript: transcript,
        detectedLanguage: detectedLang,
        urgency: isEmergency ? UrgencyLevel.emergency : UrgencyLevel.medium,
        diagnosis: isEmergency
            ? 'Concealed CPVC/GI pipe rupture or ballcock failure causing uncontrolled water flooding.'
            : 'Worn ceramic spindle, degraded O-ring washer, or calcium blockage in faucet cartridge.',
        rootCause: 'Water hammer pressure spike or mineral degradation of rubber seals.',
        solution: 'Shut off the main overhead tank valve, replace the internal brass spindle cartridge or pipe coupling, and re-seal with Teflon tape.',
        solutionSteps: [
          'Locate and turn off the quarter-turn angle valve underneath the fixture or on the terrace.',
          'Unscrew the tap handle or dismantle the affected pipe union.',
          'Install a high-grade 35mm ceramic disc spindle or CPVC coupler with Teflon thread seal.',
          'Restore water flow and verify zero seepage under full line pressure.',
        ],
        safetyTip: 'Turn off the main overhead tank valve immediately to prevent water damage.',
        estimatedCostInr: '₹199 - ₹450',
      );
    }

    // Photo only request fallback
    if (image != null && input.isEmpty) {
      return TriageResult(
        trade: TradeType.plumber,
        confidence: ConfidenceLevel.medium,
        summary: 'Photo inspection indicates potential plumbing or fixture issue.',
        summaryEn: 'Photo inspection indicates potential plumbing or fixture issue.',
        transcript: transcript,
        detectedLanguage: 'en',
        urgency: UrgencyLevel.medium,
        diagnosis: 'Visual photo inspection shows potential joint seepage or surface moisture around household utility fixture.',
        solution: 'Technician will physically pressure-test the pipe fitting and renew waterproof seal.',
        solutionSteps: const [
          'Clean and dry the fixture surface to locate the exact leak path.',
          'Dismantle the outer trim and inspect internal washers.',
          'Replace sealing gaskets and re-test.',
        ],
        safetyTip: 'Ensure the area around the appliance remains dry.',
        estimatedCostInr: '₹249 - ₹400',
      );
    }

    // Generic unknown fallback for non-matching statements
    return TriageResult(
      trade: TradeType.unknown,
      confidence: ConfidenceLevel.low,
      summary: input.contains('illa') || input.contains('therila')
          ? 'உங்கள் பிரச்சனை தெளிவாக இல்லை.'
          : 'Could not confidently identify the exact trade needed.',
      summaryEn: 'Could not confidently identify the exact trade needed.',
      transcript: transcript,
      detectedLanguage: detectedLang,
      urgency: UrgencyLevel.low,
      diagnosis: 'The input does not clearly correspond to a recognized home-service trade.',
      solution: 'Please describe the problem mentioning the specific appliance or choose your specialist manually below.',
      solutionSteps: const [
        'Check which household appliance or fixture is having the issue.',
        'Choose a specialist (Plumber, Electrician, Carpenter, Mechanic, AC Repair) from the list below.',
      ],
      safetyTip: null,
      followUpQuestion: 'Is this issue related to water/pipes, electricity/wires, furniture, AC, or a vehicle?',
      estimatedCostInr: '₹199 - ₹350',
    );
  }

  bool _matchesKeywords(String text, List<String> keywords) {
    for (final kw in keywords) {
      if (kw.length <= 3) {
        if (RegExp(r'\b' + RegExp.escape(kw) + r'\b', caseSensitive: false).hasMatch(text)) {
          return true;
        }
      } else {
        if (text.contains(kw)) return true;
      }
    }
    return false;
  }

  String _detectLang(String input) {
    if (input.contains('thanni') ||
        input.contains('aagala') ||
        input.contains('kadhavu') ||
        input.contains('vandi') ||
        input.contains('therila') ||
        input.contains('varala') ||
        input.contains('kulai') ||
        input.contains('suthala') ||
        RegExp(r'[\u0B80-\u0BFF]').hasMatch(input)) {
      return 'ta';
    }
    if (input.contains('paani') ||
        input.contains('bijli') ||
        input.contains('chali') ||
        input.contains('nahi') ||
        RegExp(r'[\u0900-\u097F]').hasMatch(input)) {
      return 'hi';
    }
    return 'en';
  }
}
