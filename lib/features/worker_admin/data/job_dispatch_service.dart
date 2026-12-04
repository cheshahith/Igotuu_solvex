import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../domain/models/job_request_model.dart';

/// Global Dispatch & Work History Service.
/// Handles:
/// 1. Incoming user job requests
/// 2. Worker Slide-to-Accept / Decline
/// 3. In-progress jobs and Slide-to-Complete
/// 4. Historical "Previous works" done by the worker
/// 5. Optional peer LAN broadcast for 2-phone real-time demo on the same Wi-Fi
class JobDispatchService {
  JobDispatchService._() {
    _initSamplePreviousWorks();
    _startLocalNetworkListener();
  }

  static final JobDispatchService instance = JobDispatchService._();

  // Active incoming request awaiting worker action (Slide to Accept)
  final ValueNotifier<JobRequestModel?> incomingRequestNotifier =
      ValueNotifier<JobRequestModel?>(null);

  // Active accepted job currently in progress
  final ValueNotifier<JobRequestModel?> activeJobNotifier =
      ValueNotifier<JobRequestModel?>(null);

  // Previous completed works history
  final ValueNotifier<List<JobRequestModel>> previousWorksNotifier =
      ValueNotifier<List<JobRequestModel>>([]);

  // Stream controller to notify customer's NearbyController in real time
  final StreamController<JobRequestModel> _jobStatusEvents =
      StreamController<JobRequestModel>.broadcast();
  Stream<JobRequestModel> get jobStatusEvents => _jobStatusEvents.stream;

  // Active trade of the logged-in worker
  String _workerTrade = 'Plumber';
  String get workerTrade => _workerTrade;

  void setWorkerTrade(String trade) {
    _workerTrade = trade;
  }

  // Local LAN peer-to-peer sync (Port 8089)
  HttpServer? _localServer;
  static const int _lanPort = 8089;

  /// Send a job request from Customer to Worker
  Future<JobRequestModel> dispatchRequestFromUser({
    required String customerName,
    required String trade,
    required String issueDescription,
    required String customerAddress,
    double distanceKm = 0.8,
    int visitFee = 99,
    int hourlyRate = 349,
  }) async {
    final now = DateTime.now();
    final request = JobRequestModel(
      id: 'job-req-${now.millisecondsSinceEpoch}',
      customerName: customerName,
      customerPhone: '+91 97902 44321',
      customerAddress: customerAddress,
      trade: trade,
      issueDescription: issueDescription,
      distanceKm: distanceKm,
      visitFee: visitFee,
      hourlyRate: hourlyRate,
      estimatedTotal: visitFee + hourlyRate,
      status: JobRequestStatus.pending,
      createdAt: now,
    );

    // Set local in-memory incoming request
    incomingRequestNotifier.value = request;

    // Also attempt LAN broadcast to any other device on same Wi-Fi
    _broadcastToLanPeers(request);

    return request;
  }

  /// Worker slides "Slide to Accept"
  void acceptIncomingJob() {
    final req = incomingRequestNotifier.value;
    if (req == null) return;

    final accepted = req.copyWith(status: JobRequestStatus.inProgress);
    incomingRequestNotifier.value = null;
    activeJobNotifier.value = accepted;

    _jobStatusEvents.add(accepted);
    _broadcastStatusUpdate(accepted);
  }

  /// Worker declines request
  void declineIncomingJob() {
    final req = incomingRequestNotifier.value;
    if (req == null) return;

    final declined = req.copyWith(status: JobRequestStatus.declined);
    incomingRequestNotifier.value = null;

    _jobStatusEvents.add(declined);
    _broadcastStatusUpdate(declined);
  }

  /// Worker marks active job as completed
  void completeActiveJob({
    double rating = 5.0,
    String review = 'Job completed with high quality and tested thoroughly.',
  }) {
    final active = activeJobNotifier.value;
    if (active == null) return;

    final now = DateTime.now();
    final duration = math.max(15, now.difference(active.createdAt).inMinutes);

    final completed = active.copyWith(
      status: JobRequestStatus.completed,
      completedAt: now,
      durationMinutes: duration,
      rating: rating,
      review: review,
      paymentMode: 'Paid via UPI',
    );

    activeJobNotifier.value = null;

    // Add to top of Previous Works list
    final updatedList = List<JobRequestModel>.from(previousWorksNotifier.value)
      ..insert(0, completed);
    previousWorksNotifier.value = updatedList;

    _jobStatusEvents.add(completed);
    _broadcastStatusUpdate(completed);
  }

  /// Trigger a realistic simulated request for testing worker dashboard
  void simulateIncomingRequest({String? trade}) {
    final selectedTrade = trade ?? _workerTrade;
    final samples = _simulatedJobsForTrade[selectedTrade] ?? _simulatedJobsForTrade['Plumber']!;
    final sample = samples[math.Random().nextInt(samples.length)];

    final req = JobRequestModel(
      id: 'job-sim-${DateTime.now().millisecondsSinceEpoch}',
      customerName: sample['name'] as String,
      customerPhone: sample['phone'] as String,
      customerAddress: sample['address'] as String,
      trade: selectedTrade,
      issueDescription: sample['issue'] as String,
      distanceKm: (sample['distance'] as num).toDouble(),
      visitFee: sample['visit'] as int,
      hourlyRate: sample['rate'] as int,
      estimatedTotal: (sample['visit'] as int) + (sample['rate'] as int),
      status: JobRequestStatus.pending,
      createdAt: DateTime.now(),
    );

    incomingRequestNotifier.value = req;
  }

  void cancelIncomingRequest() {
    incomingRequestNotifier.value = null;
  }

  // --- Sample Historical "Previous Works" for Initial State ---
  void _initSamplePreviousWorks() {
    final now = DateTime.now();

    final history = <JobRequestModel>[
      JobRequestModel(
        id: 'hist-001',
        customerName: 'Ananya Sharma',
        customerPhone: '+91 98421 12345',
        customerAddress: '42, Cross Cut Road, Gandhipuram',
        trade: 'Plumber',
        issueDescription: 'Bathroom overhead shower valve replacement & seal leak fix',
        distanceKm: 1.2,
        visitFee: 99,
        hourlyRate: 350,
        estimatedTotal: 449,
        status: JobRequestStatus.completed,
        createdAt: now.subtract(const Duration(hours: 3, minutes: 20)),
        completedAt: now.subtract(const Duration(hours: 2, minutes: 30)),
        durationMinutes: 50,
        rating: 5.0,
        review: 'Super fast arrival and solved the pressure issue cleanly. Very polite!',
        paymentMode: 'Paid via UPI (₹449)',
      ),
      JobRequestModel(
        id: 'hist-002',
        customerName: 'Karthik Raja',
        customerPhone: '+91 97902 67890',
        customerAddress: '15, DB Road, RS Puram',
        trade: 'Plumber',
        issueDescription: 'Kitchen RO water purifier drain line block clearing',
        distanceKm: 2.1,
        visitFee: 99,
        hourlyRate: 320,
        estimatedTotal: 419,
        status: JobRequestStatus.completed,
        createdAt: now.subtract(const Duration(days: 1, hours: 4)),
        completedAt: now.subtract(const Duration(days: 1, hours: 3)),
        durationMinutes: 60,
        rating: 4.8,
        review: 'Great work. Had all the replacement parts with him.',
        paymentMode: 'Paid via Cash (₹420)',
      ),
      JobRequestModel(
        id: 'hist-003',
        customerName: 'Sundaram Meenakshi',
        customerPhone: '+91 94432 99881',
        customerAddress: '88, Race Course Road',
        trade: 'Electrician',
        issueDescription: 'Main MCB panel tripping upon starting washing machine',
        distanceKm: 0.9,
        visitFee: 149,
        hourlyRate: 399,
        estimatedTotal: 548,
        status: JobRequestStatus.completed,
        createdAt: now.subtract(const Duration(days: 2, hours: 6)),
        completedAt: now.subtract(const Duration(days: 2, hours: 4, minutes: 30)),
        durationMinutes: 90,
        rating: 5.0,
        review: 'Identified the neutral wire fault in 10 minutes. Extremely knowledgeable.',
        paymentMode: 'Paid via UPI (₹550)',
      ),
      JobRequestModel(
        id: 'hist-004',
        customerName: 'Praveen V.',
        customerPhone: '+91 98401 33221',
        customerAddress: '102, Avinashi Road, Peelamedu',
        trade: 'Carpenter',
        issueDescription: 'Teakwood master wardrobe sliding door alignment and soft-close track fix',
        distanceKm: 2.8,
        visitFee: 149,
        hourlyRate: 380,
        estimatedTotal: 529,
        status: JobRequestStatus.completed,
        createdAt: now.subtract(const Duration(days: 3, hours: 2)),
        completedAt: now.subtract(const Duration(days: 3)),
        durationMinutes: 120,
        rating: 4.9,
        review: 'Smooth sliding now. Excellent craftsmanship.',
        paymentMode: 'Paid via UPI (₹530)',
      ),
      JobRequestModel(
        id: 'hist-005',
        customerName: 'Dr. Subramanian',
        customerPhone: '+91 94422 77665',
        customerAddress: '7A, Trichy Road, Ramanathapuram',
        trade: 'Mechanic',
        issueDescription: 'Scooter carburetor cleaning, battery check & front disc brake bleeding',
        distanceKm: 1.5,
        visitFee: 149,
        hourlyRate: 420,
        estimatedTotal: 569,
        status: JobRequestStatus.completed,
        createdAt: now.subtract(const Duration(days: 5, hours: 5)),
        completedAt: now.subtract(const Duration(days: 5, hours: 3)),
        durationMinutes: 75,
        rating: 5.0,
        review: 'Quick doorstep breakdown assistance. Bike is running very smooth now.',
        paymentMode: 'Paid via UPI (₹570)',
      ),
    ];

    previousWorksNotifier.value = history;
  }

  // Pre-configured simulated jobs per trade for instant realistic testing
  static const Map<String, List<Map<String, dynamic>>> _simulatedJobsForTrade = {
    'Plumber': [
      {
        'name': 'Priya Raman',
        'phone': '+91 98402 11223',
        'address': '24, Cross Cut Road, Gandhipuram',
        'issue': 'Kitchen tap leaking continuously and basin drain pipe clogged',
        'distance': 0.7,
        'visit': 99,
        'rate': 349,
      },
      {
        'name': 'Gautham Krishnan',
        'phone': '+91 97911 44556',
        'address': '18, Diwan Bahadur Road, RS Puram',
        'issue': 'Bathroom concealed pipeline leakage causing wall dampness',
        'distance': 1.1,
        'visit': 99,
        'rate': 399,
      },
      {
        'name': 'Meera Balaji',
        'phone': '+91 94433 77889',
        'address': '55, Race Course Avenue',
        'issue': 'Overhead tank float ballcock stuck, water overflowing',
        'distance': 1.4,
        'visit': 99,
        'rate': 320,
      },
    ],
    'Electrician': [
      {
        'name': 'Rajesh Chandran',
        'phone': '+91 98422 33445',
        'address': '12, 100 Feet Road, Tatabad',
        'issue': 'Living room inverter connection tripped and burning smell from socket',
        'distance': 0.8,
        'visit': 149,
        'rate': 399,
      },
      {
        'name': 'Sowmya Narayan',
        'phone': '+91 97901 88990',
        'address': '6, TVS Nagar, Thadagam Road',
        'issue': 'Geyser switch spark and MCB auto cut-off inspection',
        'distance': 1.6,
        'visit': 99,
        'rate': 349,
      },
    ],
    'Carpenter': [
      {
        'name': 'Dinesh Karthik',
        'phone': '+91 94425 66778',
        'address': '72, Bharathi Park Road, Saibaba Colony',
        'issue': 'Modular kitchen hydraulic hinge replacement and drawer track lock',
        'distance': 1.3,
        'visit': 149,
        'rate': 420,
      },
    ],
    'Mechanic': [
      {
        'name': 'Vikram Seth',
        'phone': '+91 98410 55667',
        'address': '31, Nava India, Peelamedu',
        'issue': 'Car engine coolant leakage warning light and starter motor check',
        'distance': 1.0,
        'visit': 149,
        'rate': 450,
      },
    ],
  };

  // --- Optional Peer-to-Peer Wi-Fi Sync (Zero database required) ---
  void _startLocalNetworkListener() async {
    try {
      _localServer = await HttpServer.bind(
        InternetAddress.anyIPv4,
        _lanPort,
        shared: true,
      );
      _localServer!.listen((HttpRequest req) async {
        if (req.method == 'POST') {
          final body = await utf8.decoder.bind(req).join();
          final map = jsonDecode(body) as Map<String, dynamic>;
          final type = map['type'] as String?;

          if (type == 'request') {
            final jobReq = JobRequestModel(
              id: map['id'] as String,
              customerName: map['customerName'] as String,
              customerPhone: map['customerPhone'] as String? ?? '+91 97902 44321',
              customerAddress: map['customerAddress'] as String,
              trade: map['trade'] as String,
              issueDescription: map['issueDescription'] as String,
              distanceKm: (map['distanceKm'] as num).toDouble(),
              visitFee: map['visitFee'] as int,
              hourlyRate: map['hourlyRate'] as int,
              estimatedTotal: map['estimatedTotal'] as int,
              status: JobRequestStatus.pending,
              createdAt: DateTime.now(),
            );
            // If matches active worker trade, notify worker!
            if (jobReq.trade.toLowerCase() == _workerTrade.toLowerCase()) {
              incomingRequestNotifier.value = jobReq;
            }
            req.response.statusCode = HttpStatus.ok;
            req.response.write('{"status":"received"}');
            await req.response.close();
          } else if (type == 'status_update') {
            final statusStr = map['status'] as String?;
            final jobId = map['id'] as String?;
            if (statusStr == 'inProgress' || statusStr == 'accepted') {
              if (incomingRequestNotifier.value?.id == jobId) {
                acceptIncomingJob();
              }
            }
            req.response.statusCode = HttpStatus.ok;
            await req.response.close();
          }
        }
      });
    } catch (_) {
      // Local port bind notice - completely harmless in single-device or sandboxed run
    }
  }

  void _broadcastToLanPeers(JobRequestModel req) async {
    // Attempt subnet broadcast ping across common local network addresses
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          final parts = addr.address.split('.');
          if (parts.length == 4) {
            final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';
            // Ping common IPs or broadcast
            _sendHttpToIp('$subnet.255', req);
          }
        }
      }
    } catch (_) {}
  }

  void _broadcastStatusUpdate(JobRequestModel req) {}

  void _sendHttpToIp(String ip, JobRequestModel req) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 350);
      final request = await client.post(ip, _lanPort, '/dispatch');
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({
        'type': 'request',
        'id': req.id,
        'customerName': req.customerName,
        'customerAddress': req.customerAddress,
        'trade': req.trade,
        'issueDescription': req.issueDescription,
        'distanceKm': req.distanceKm,
        'visitFee': req.visitFee,
        'hourlyRate': req.hourlyRate,
        'estimatedTotal': req.estimatedTotal,
      }));
      await request.close();
    } catch (_) {}
  }
}
