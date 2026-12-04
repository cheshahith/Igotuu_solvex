import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/blurred_background_blobs.dart';
import '../../../widgets/frosted_glass.dart';
import '../../../widgets/persistent_shell.dart';
import '../../auth/data/auth_service.dart';
import '../../auth/presentation/login_screen.dart';
import '../data/job_dispatch_service.dart';
import '../domain/models/job_request_model.dart';
import 'widgets/slide_to_accept_widget.dart';

/// Admin / Worker Dashboard Screen for igotuu.
/// Features:
/// 1. Same high-end glassmorphic UI style with forest sage, soft pink, and checked pattern
/// 2. Interactive "Slide to Accept" and "Slide to Complete" controls
/// 3. "Previous works" history tab showing all past completed jobs with ratings & earnings
/// 4. "Who you are" trade selector (Plumber, Electrician, Carpenter, Mechanic)
/// 5. Standalone simulation and live customer request listener
class WorkerAdminScreen extends StatefulWidget {
  const WorkerAdminScreen({super.key});

  @override
  State<WorkerAdminScreen> createState() => _WorkerAdminScreenState();
}

class _WorkerAdminScreenState extends State<WorkerAdminScreen> {
  int _currentTabIndex = 0; // 0 = Live Dashboard, 1 = Previous Works
  String _selectedTradeFilter = 'All';

  static const List<Map<String, dynamic>> _tradeOptions = [
    {'name': 'Plumber', 'icon': Icons.plumbing_rounded},
    {'name': 'Electrician', 'icon': Icons.bolt_rounded},
    {'name': 'Carpenter', 'icon': Icons.carpenter_rounded},
    {'name': 'Mechanic', 'icon': Icons.build_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final authUser = AuthService.instance.currentUser;
    final workerName = authUser?.name ?? 'Murugan S.';
    final currentTrade = authUser?.trade ?? JobDispatchService.instance.workerTrade;
    final isOnline = authUser?.isOnline ?? true;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlurredBackgroundBlobs(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // 1. Top Worker Header
              _buildWorkerHeader(
                workerName: workerName,
                trade: currentTrade,
                isOnline: isOnline,
              ),

              const SizedBox(height: 10),

              // 2. Tab Switcher (Live Work vs Previous Works)
              _buildTabSelector(),

              const SizedBox(height: 12),

              // 3. Tab Body
              Expanded(
                child: _currentTabIndex == 0
                    ? _buildLiveDashboardTab(currentTrade: currentTrade, isOnline: isOnline)
                    : _buildPreviousWorksTab(),
              ),

              // 4. Floating Frosted Bottom Bar
              _buildBottomBar(),
            ],
          ),
        ),
      ),
    );
  }

  // --- Header ---
  Widget _buildWorkerHeader({
    required String workerName,
    required String trade,
    required bool isOnline,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: FrostedGlass(
        borderRadius: 24,
        blurSigma: 18,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        fillColor: Colors.white.withValues(alpha: 0.55),
        borderColor: Colors.white.withValues(alpha: 0.80),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.sageDark, Color(0xFF26332A)],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x203F5A3E),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  _getInitials(workerName),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Worker Name & Online Status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          workerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.headingSmall(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: AppColors.sageDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  // Online status indicator
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: isOnline
                              ? const Color(0xFF2E7D32)
                              : AppColors.textMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isOnline ? 'Active & Receiving Jobs' : 'Offline',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isOnline
                              ? const Color(0xFF2E7D32)
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Trade Pill Button ("Who you are")
            InkWell(
              onTap: _showTradeSelectionModal,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.sageDark.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      trade,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.sageDark,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_drop_down_rounded,
                      size: 18,
                      color: AppColors.sageDark,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(width: 6),

            // Logout / Switch button
            IconButton(
              icon: const Icon(
                Icons.logout_rounded,
                size: 20,
                color: AppColors.textDark,
              ),
              tooltip: 'Sign Out',
              onPressed: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  // --- Tab Selector ---
  Widget _buildTabSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: FrostedGlass(
        borderRadius: 20,
        blurSigma: 16,
        padding: const EdgeInsets.all(4),
        fillColor: Colors.white.withValues(alpha: 0.45),
        borderColor: Colors.white.withValues(alpha: 0.70),
        child: Row(
          children: [
            Expanded(
              child: _buildTabButton(
                index: 0,
                label: 'Live Dashboard',
                icon: Icons.flash_on_rounded,
              ),
            ),
            Expanded(
              child: _buildTabButton(
                index: 1,
                label: 'Previous Works',
                icon: Icons.history_edu_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required int index,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _currentTabIndex == index;
    return InkWell(
      onTap: () {
        setState(() {
          _currentTabIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.sageDark : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.sageDark.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textDark,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 1: Live Dashboard
  // ===========================================================================
  Widget _buildLiveDashboardTab({
    required String currentTrade,
    required bool isOnline,
  }) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Stats Row (Today's Earnings, Jobs, Rating)
          _buildStatsRow(),

          const SizedBox(height: 16),

          // 2. Active Job or Incoming Request or Idle state
          ValueListenableBuilder<JobRequestModel?>(
            valueListenable: JobDispatchService.instance.activeJobNotifier,
            builder: (context, activeJob, _) {
              if (activeJob != null) {
                return _buildActiveJobCard(activeJob);
              }

              return ValueListenableBuilder<JobRequestModel?>(
                valueListenable: JobDispatchService.instance.incomingRequestNotifier,
                builder: (context, incomingReq, _) {
                  if (incomingReq != null) {
                    return _buildIncomingRequestCard(incomingReq);
                  }

                  return _buildIdleStateCard(currentTrade: currentTrade);
                },
              );
            },
          ),

          const SizedBox(height: 20),

          // 3. "Who You Are" quick profession switcher
          _buildWhoYouAreCard(currentTrade: currentTrade),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return ValueListenableBuilder<List<JobRequestModel>>(
      valueListenable: JobDispatchService.instance.previousWorksNotifier,
      builder: (context, works, _) {
        final totalEarned = works.fold<int>(0, (sum, w) => sum + w.estimatedTotal);
        final completedCount = works.length;

        return Row(
          children: [
            Expanded(
              child: _buildStatItem(
                title: 'Earned',
                value: '₹$totalEarned',
                icon: Icons.currency_rupee_rounded,
                color: const Color(0xFF2E7D32),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatItem(
                title: 'Completed',
                value: '$completedCount',
                icon: Icons.check_circle_outline_rounded,
                color: AppColors.sageDark,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatItem(
                title: 'Rating',
                value: '4.9 ★',
                icon: Icons.star_rounded,
                color: AppColors.starAmber,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return FrostedGlass(
      borderRadius: 18,
      blurSigma: 16,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      fillColor: Colors.white.withValues(alpha: 0.50),
      borderColor: Colors.white.withValues(alpha: 0.75),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTypography.bodySmall(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              Icon(icon, size: 16, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.headingSmall(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  // --- Incoming Request Card with Slide To Accept ---
  Widget _buildIncomingRequestCard(JobRequestModel request) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.sageDark.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FrostedGlass(
        borderRadius: 28,
        blurSigma: 24,
        padding: const EdgeInsets.all(20),
        fillColor: Colors.white.withValues(alpha: 0.88),
        borderColor: AppColors.sageDark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Badge: "NEW JOB REQUEST"
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.sageDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notification_important_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'NEW ${request.trade.toUpperCase()} REQUEST',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  request.formattedDistance,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.sageDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Customer Name & Location
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.sage.withValues(alpha: 0.2),
                  child: Text(
                    _getInitials(request.customerName),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.sageDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.customerName,
                        style: AppTypography.headingSmall(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        request.customerAddress,
                        style: AppTypography.bodySmall(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Issue Description Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.sageDark.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Customer Reported Problem:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    request.issueDescription,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Fee Breakdown Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Visit: ${request.formattedVisitFee} • Rate: ${request.formattedHourlyRate}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  'Est: ${request.formattedEstimatedTotal}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.sageDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // REQUIREMENT 2: "show accept or not like slide for the workers to work"
            SlideToAcceptWidget(
              label: 'Slide to Accept Work',
              completedLabel: 'Accepted! Starting Work...',
              onSlideComplete: () {
                JobDispatchService.instance.acceptIncomingJob();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Job Accepted! Route & directions ready.'),
                    backgroundColor: AppColors.sageDark,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),

            const SizedBox(height: 10),

            // Decline option
            Center(
              child: TextButton(
                onPressed: () {
                  JobDispatchService.instance.declineIncomingJob();
                },
                child: const Text(
                  'Decline This Request',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.recordingRed,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Active Job In Progress Card with Slide To Complete ---
  Widget _buildActiveJobCard(JobRequestModel job) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E7D32).withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FrostedGlass(
        borderRadius: 28,
        blurSigma: 24,
        padding: const EdgeInsets.all(20),
        fillColor: Colors.white.withValues(alpha: 0.90),
        borderColor: const Color(0xFF2E7D32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.work_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'JOB IN PROGRESS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Earn: ${job.formattedEstimatedTotal}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Customer info
            Text(
              job.customerName,
              style: AppTypography.headingSmall(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              job.customerAddress,
              style: AppTypography.bodySmall(
                fontSize: 12.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Issue: ${job.issueDescription}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons (Call Customer & Map Navigation)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Calling customer ${job.customerPhone}...'),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.call_rounded, size: 18),
                    label: const Text('Call Client'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.sageDark,
                      side: const BorderSide(color: AppColors.sageDark),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Opening Google Maps navigation...'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(Icons.navigation_rounded, size: 18),
                    label: const Text('Navigate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageDark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // "Slide to Complete" slider
            SlideToAcceptWidget(
              label: 'Slide to Complete Work',
              completedLabel: 'Work Completed & Saved!',
              activeColor: const Color(0xFF2E7D32),
              thumbIcon: Icons.check_rounded,
              onSlideComplete: () {
                JobDispatchService.instance.completeActiveJob();
                _showCompletionCelebrationDialog(job);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- Idle Waiting State with Simulation Trigger ---
  Widget _buildIdleStateCard({required String currentTrade}) {
    return FrostedGlass(
      borderRadius: 24,
      blurSigma: 18,
      padding: const EdgeInsets.all(22),
      fillColor: Colors.white.withValues(alpha: 0.55),
      borderColor: Colors.white.withValues(alpha: 0.80),
      child: Column(
        children: [
          // Radar pulse icon
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.sageDark.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: const Center(
              child: Icon(
                Icons.radar_rounded,
                color: AppColors.sageDark,
                size: 36,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            'Ready as $currentTrade',
            style: AppTypography.headingSmall(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Customers near you looking for a $currentTrade will dispatch jobs directly to your screen with Slide to Accept.',
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
          ),

          const SizedBox(height: 18),

          // Standalone Simulation Trigger Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () {
                JobDispatchService.instance.simulateIncomingRequest(trade: currentTrade);
              },
              icon: const Icon(Icons.touch_app_rounded, size: 20),
              label: Text(
                'Simulate Incoming $currentTrade Request',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sageDark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- "Who You Are" 4 Options Card ---
  Widget _buildWhoYouAreCard({required String currentTrade}) {
    return FrostedGlass(
      borderRadius: 24,
      blurSigma: 18,
      padding: const EdgeInsets.all(18),
      fillColor: Colors.white.withValues(alpha: 0.50),
      borderColor: Colors.white.withValues(alpha: 0.75),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Who you are (Active Trade):',
                style: AppTypography.headingSmall(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sageDark,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  currentTrade,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 2x2 grid of the 4 options: Plumber, Electrician, Carpenter, Mechanic
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _tradeOptions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.3,
            ),
            itemBuilder: (context, index) {
              final trade = _tradeOptions[index];
              final isSelected = trade['name'] == currentTrade;
              return InkWell(
                onTap: () {
                  AuthService.instance.updateWorkerTrade(trade['name'] as String);
                  JobDispatchService.instance.setWorkerTrade(trade['name'] as String);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Switched profession! You are now a ${trade['name']}.'),
                      duration: const Duration(seconds: 1),
                      backgroundColor: AppColors.sageDark,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.sageDark
                        : Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.sageDark : Colors.white,
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        trade['icon'] as IconData,
                        color: isSelected ? Colors.white : AppColors.sageDark,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          trade['name'] as String,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : AppColors.textDark,
                          ),
                        ),
                      ),
                      if (isSelected)
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: Colors.white,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 2: Previous Works (Work History)
  // ===========================================================================
  Widget _buildPreviousWorksTab() {
    return ValueListenableBuilder<List<JobRequestModel>>(
      valueListenable: JobDispatchService.instance.previousWorksNotifier,
      builder: (context, allWorks, _) {
        final filteredWorks = _selectedTradeFilter == 'All'
            ? allWorks
            : allWorks.where((w) => w.trade == _selectedTradeFilter).toList();

        return Column(
          children: [
            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildTradeFilterChip('All'),
                    _buildTradeFilterChip('Plumber'),
                    _buildTradeFilterChip('Electrician'),
                    _buildTradeFilterChip('Carpenter'),
                    _buildTradeFilterChip('Mechanic'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Works list
            Expanded(
              child: filteredWorks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 48,
                            color: AppColors.textMuted.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No completed jobs yet for $_selectedTradeFilter',
                            style: AppTypography.bodySmall(
                              fontSize: 13,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                      itemCount: filteredWorks.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final work = filteredWorks[index];
                        return _buildPreviousWorkCard(work);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTradeFilterChip(String label) {
    final isSelected = _selectedTradeFilter == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedTradeFilter = label;
            });
          }
        },
        selectedColor: AppColors.sageDark,
        backgroundColor: Colors.white.withValues(alpha: 0.5),
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textDark,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? AppColors.sageDark : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildPreviousWorkCard(JobRequestModel work) {
    final dateStr = work.completedAt != null
        ? DateFormat('dd MMM yyyy • hh:mm a').format(work.completedAt!)
        : DateFormat('dd MMM yyyy').format(work.createdAt);

    return FrostedGlass(
      borderRadius: 22,
      blurSigma: 16,
      padding: const EdgeInsets.all(16),
      fillColor: Colors.white.withValues(alpha: 0.60),
      borderColor: Colors.white.withValues(alpha: 0.85),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top: Trade Badge, Client Name, and Fee
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.20),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.sageDark.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      work.trade,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.sageDark,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    work.customerName,
                    style: AppTypography.headingSmall(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Text(
                work.formattedEstimatedTotal,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2E7D32),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Issue description
          Text(
            work.issueDescription,
            style: AppTypography.bodySmall(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textDark,
            ),
          ),

          const SizedBox(height: 8),

          // Rating and Review (if present)
          if (work.rating != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.cream.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppColors.starAmber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${work.rating}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '"${work.review ?? ''}"',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Bottom Info Row: Date, Duration, Payment status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    dateStr,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (work.durationMinutes != null) ...[
                    Text(
                      ' • ${work.durationMinutes} mins',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  work.paymentMode,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Bottom Floating Navigation Bar ---
  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: FrostedGlass(
          borderRadius: 32,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          fillColor: Colors.white.withValues(alpha: 0.45),
          borderColor: Colors.white.withValues(alpha: 0.70),
          blurSigma: 22,
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Live Dashboard Tab
                _buildBottomTab(
                  icon: Icons.flash_on_rounded,
                  label: 'Dashboard',
                  isSelected: _currentTabIndex == 0,
                  onTap: () {
                    setState(() {
                      _currentTabIndex = 0;
                    });
                  },
                ),

                // Previous Works Tab
                _buildBottomTab(
                  icon: Icons.history_rounded,
                  label: 'Previous Works',
                  isSelected: _currentTabIndex == 1,
                  onTap: () {
                    setState(() {
                      _currentTabIndex = 1;
                    });
                  },
                ),

                // Customer Mode Switcher
                _buildBottomTab(
                  icon: Icons.person_search_rounded,
                  label: 'Customer App',
                  isSelected: false,
                  onTap: () {
                    // Switch into customer view seamlessly
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PersistentShell(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomTab({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    if (isSelected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.sage.withValues(alpha: 0.22),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.sage.withValues(alpha: 0.40),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.sageDark, size: 20),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.headingSmall(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.sageDark,
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: AppColors.textDark.withValues(alpha: 0.6),
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Modal for selecting trade ---
  void _showTradeSelectionModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FrostedGlass(
          borderRadius: 28,
          blurSigma: 24,
          padding: const EdgeInsets.all(20),
          fillColor: Colors.white.withValues(alpha: 0.95),
          borderColor: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textDark.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Who are you? (Select your trade)',
                style: AppTypography.headingSmall(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Switching changes the types of requests you receive on this mobile.',
                style: AppTypography.bodySmall(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              ..._tradeOptions.map((t) {
                final isCurrent = t['name'] == AuthService.instance.currentUser?.trade;
                return ListTile(
                  leading: Icon(
                    t['icon'] as IconData,
                    color: isCurrent ? AppColors.sageDark : AppColors.textDark,
                  ),
                  title: Text(
                    t['name'] as String,
                    style: TextStyle(
                      fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                      color: isCurrent ? AppColors.sageDark : AppColors.textDark,
                    ),
                  ),
                  trailing: isCurrent
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.sageDark)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  tileColor: isCurrent
                      ? AppColors.sage.withValues(alpha: 0.15)
                      : Colors.transparent,
                  onTap: () {
                    AuthService.instance.updateWorkerTrade(t['name'] as String);
                    JobDispatchService.instance.setWorkerTrade(t['name'] as String);
                    Navigator.of(context).pop();
                    setState(() {});
                  },
                );
              }),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  // --- Celebration Dialog on Job Completion ---
  void _showCompletionCelebrationDialog(JobRequestModel job) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: FrostedGlass(
            borderRadius: 28,
            blurSigma: 24,
            padding: const EdgeInsets.all(24),
            fillColor: Colors.white.withValues(alpha: 0.95),
            borderColor: const Color(0xFF2E7D32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2E7D32),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.check_rounded, color: Colors.white, size: 36),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Work Completed!',
                  style: AppTypography.headingSmall(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Job for ${job.customerName} marked complete. Payment of ${job.formattedEstimatedTotal} received via UPI.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageDark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'View in Previous Works',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleLogout() async {
    await AuthService.instance.logout();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'W';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
