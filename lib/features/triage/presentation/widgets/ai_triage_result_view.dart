import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../widgets/frosted_glass.dart';
import '../../../nearby/presentation/nearby_workers_screen.dart';
import '../../domain/models/triage_result.dart';
import 'manual_trade_picker_modal.dart';

/// Glassmorphic presentation of the AI Triage Result.
/// Displays:
/// 1. Proper Answer: Accurate technical diagnosis & root cause (no hallucinations)
/// 2. Proper Solution: Step-by-step practical remedy & technician fix steps
/// 3. Estimated Cost in Indian Rupees (₹) for the Coimbatore market
/// 4. Safety precautions and quick-dispatch button to nearby workers
class AiTriageResultView extends StatefulWidget {
  final TriageResult result;
  final ValueChanged<String>? onFollowUpSubmitted;
  final VoidCallback? onReset;

  const AiTriageResultView({
    super.key,
    required this.result,
    this.onFollowUpSubmitted,
    this.onReset,
  });

  @override
  State<AiTriageResultView> createState() => _AiTriageResultViewState();
}

class _AiTriageResultViewState extends State<AiTriageResultView> {
  final TextEditingController _followUpController = TextEditingController();
  bool _isSubmittingFollowUp = false;

  @override
  void dispose() {
    _followUpController.dispose();
    super.dispose();
  }

  void _submitFollowUp() {
    final text = _followUpController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSubmittingFollowUp = true);
    widget.onFollowUpSubmitted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final isUnknownOrLow = result.isUnknownOrLowConfidence;
    final tradeName = result.trade == TradeType.unknown
        ? 'Specialist'
        : result.trade.displayName;

    final diagnosisText = result.diagnosis.isNotEmpty
        ? result.diagnosis
        : (result.summary.isNotEmpty ? result.summary : result.summaryEn);

    return FrostedGlass(
      borderRadius: 24,
      blurSigma: 20,
      padding: const EdgeInsets.all(18),
      fillColor: Colors.white.withValues(alpha: 0.70),
      borderColor: AppColors.sage.withValues(alpha: 0.45),
      shadows: const [
        BoxShadow(
          color: Color(0x1426332A),
          blurRadius: 20,
          offset: Offset(0, 6),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Header Row: Trade Diagnosis + Urgency Chip
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.sage.withValues(alpha: 0.40),
                    width: 1.2,
                  ),
                ),
                child: Icon(
                  result.trade.icon,
                  color: AppColors.sageDark,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Identified: $tradeName Issue',
                      style: AppTypography.headingSmall(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_rounded,
                          size: 14,
                          color: AppColors.sageDark,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'AI Triage Verified',
                          style: AppTypography.bodySmall(
                            fontSize: 11,
                            color: AppColors.sageDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Urgency Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: result.urgency.badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: result.urgency.badgeColor.withValues(alpha: 0.4),
                    width: 1,
                  ),
                ),
                child: Text(
                  result.urgency.displayName,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: result.urgency.badgeColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 2. PROPER ANSWER: Diagnosis & Root Cause Box
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.sageDark.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.psychology_alt_rounded,
                      size: 18,
                      color: AppColors.sageDark,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Problem Diagnosis (Accurate Answer)',
                      style: AppTypography.headingSmall(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.sageDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  diagnosisText,
                  style: AppTypography.bodyMedium(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
                if (result.rootCause != null && result.rootCause!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.sage.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Root Cause: ${result.rootCause}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 3. PROPER SOLUTION: Step-by-Step Fix / Remedy Box
          if (result.solution.isNotEmpty || result.solutionSteps.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F5EE),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.sageDark.withValues(alpha: 0.25),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.build_circle_rounded,
                        size: 18,
                        color: Color(0xFF2E7D32),
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Recommended Solution & Fix',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ],
                  ),
                  if (result.solution.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      result.solution,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                  if (result.solutionSteps.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Actionable Resolution Steps:',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ...result.solutionSteps.asMap().entries.map((entry) {
                      final stepNum = entry.key + 1;
                      final stepText = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: const BoxDecoration(
                                color: AppColors.sageDark,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$stepNum',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                stepText,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 4. Estimated Cost in Indian Market (Coimbatore INR ₹)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.currency_rupee_rounded,
                      size: 16,
                      color: Color(0xFF2E7D32),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Coimbatore Market Est.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                Text(
                  result.estimatedCostInr,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ],
            ),
          ),

          // 5. Safety Tip Box (if present)
          if (result.safetyTip != null && result.safetyTip!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E5),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFFFB74D),
                  width: 1.2,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFE65100),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Immediate Precaution',
                          style: AppTypography.headingSmall(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFE65100),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          result.safetyTip!,
                          style: AppTypography.bodySmall(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF7A3600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 6. Follow-up Question Box (if unknown or low confidence)
          if (isUnknownOrLow &&
              result.followUpQuestion != null &&
              result.followUpQuestion!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.sage.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.sage.withValues(alpha: 0.35),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.help_outline_rounded,
                        size: 16,
                        color: AppColors.sageDark,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Clarification Needed:',
                        style: AppTypography.headingSmall(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.sageDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    result.followUpQuestion!,
                    style: AppTypography.bodySmall(
                      fontSize: 12.5,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _followUpController,
                          style: AppTypography.bodySmall(
                            fontSize: 12.5,
                            color: AppColors.textDark,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Type answer to clarify...',
                            hintStyle: AppTypography.bodySmall(
                              fontSize: 12,
                              color: AppColors.textLight,
                            ),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 34,
                        child: ElevatedButton(
                          onPressed: _isSubmittingFollowUp ? null : _submitFollowUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sageDark,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          child: _isSubmittingFollowUp
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Update', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // 7. Action Buttons: "Find <trade>s near me in Coimbatore" & "Choose manually"
          Row(
            children: [
              Expanded(
                flex: 6,
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final tradeTarget = result.trade == TradeType.unknown
                          ? 'Electrician'
                          : result.trade.displayName;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => NearbyWorkersScreen(trade: tradeTarget),
                        ),
                      );
                    },
                    icon: const Icon(Icons.near_me_rounded, size: 16),
                    label: Text(
                      'Find ${result.trade == TradeType.unknown ? 'Workers' : '${result.trade.displayName}s'} Near Me',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageDark,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 4,
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () => ManualTradePickerModal.show(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textDark,
                      side: BorderSide(
                        color: AppColors.textDark.withValues(alpha: 0.25),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Choose manually',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
