import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/subtle_brand_footer.dart';
import 'package:material_ui/material_ui.dart';

/// Serrated edge clipper creating realistic paper receipt sawtooth cuts top and bottom.
class SawtoothClipper extends CustomClipper<Path> {
  const SawtoothClipper({
    this.toothWidth = 12.0,
    this.toothHeight = 6.0,
  });

  final double toothWidth;
  final double toothHeight;

  @override
  Path getClip(Size size) {
    final Path path = Path();
    final double w = size.width;
    final double h = size.height;

    // Top sawtooth: left to right
    path.moveTo(0, toothHeight);
    final int teethCount = (w / toothWidth).ceil();
    final double actualToothWidth = w / teethCount;

    for (int i = 0; i < teethCount; i++) {
      final double startX = i * actualToothWidth;
      final double midX = startX + actualToothWidth / 2;
      final double endX = startX + actualToothWidth;
      path.lineTo(midX, 0);
      path.lineTo(endX, toothHeight);
    }

    // Right edge down
    path.lineTo(w, h - toothHeight);

    // Bottom sawtooth: right to left
    for (int i = teethCount; i > 0; i--) {
      final double startX = i * actualToothWidth;
      final double midX = startX - actualToothWidth / 2;
      final double endX = startX - actualToothWidth;
      path.lineTo(midX, h);
      path.lineTo(endX, h - toothHeight);
    }

    // Left edge up
    path.lineTo(0, toothHeight);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant SawtoothClipper oldClipper) =>
      oldClipper.toothWidth != toothWidth ||
      oldClipper.toothHeight != toothHeight;
}

/// Template 1: Receiptify GPA (Paper receipt with serrated teeth, dots filler, 2-col hero).
class ReceiptifyTemplate extends StatelessWidget {
  const ReceiptifyTemplate({
    super.key,
    required this.payload,
    required this.palette,
    required this.aspectRatio,
    this.hideCumulative = false,
  });

  final StudioPayload payload;
  final StudioColorPalette palette;
  final StudioAspectRatio aspectRatio;
  final bool hideCumulative;

  bool get isSquare => aspectRatio == StudioAspectRatio.post1_1;

  @override
  Widget build(BuildContext context) {
    final GachaRank rank = payload.gachaRank;
    final bool isSquare = aspectRatio == StudioAspectRatio.post1_1;
    final int maxCourses = isSquare ? 2 : 6;

    return ClipPath(
      clipper: const SawtoothClipper(toothWidth: 10, toothHeight: 6),
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardBackground,
          gradient: palette.cardGradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(
          14,
          isSquare ? 6 : 18,
          14,
          isSquare ? 6 : 18,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 1. RECEIPT HEADER
            _buildHeader(),
            SizedBox(height: isSquare ? 3 : 8),

            // 2. TEAR / CUT LINE
            _buildCutLine(),
            SizedBox(height: isSquare ? 3 : 8),

            // 3. 2-COLUMN HERO STATS
            _buildHeroStats(rank),
            SizedBox(height: isSquare ? 4 : 10),

            // 4. LINE ITEMS TABLE
            _buildCoursesTable(maxCourses),
            SizedBox(height: isSquare ? 4 : 10),

            // 5. SUMMARY BOX
            _buildSummaryBox(),
            if (!isSquare) const Spacer() else const SizedBox(height: 2),

            // 6. BRAND FOOTER
            SubtleBrandFooter(palette: palette, isCompact: isSquare),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final String school = payload.universityName.trim();
    final String faculty = payload.facultyName.trim();
    final String studentId = payload.maskedStudentId.trim();

    return Column(
      children: [
        Text(
          payload.defaultCardTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppConstants.fontFamily,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: palette.accentPrimary,
          ),
        ),
        if (school.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            school.toUpperCase(),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: palette.textPrimary,
            ),
          ),
        ],
        if (faculty.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            faculty,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: palette.textSecondary,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: palette.summaryBackground,
            borderRadius: BorderRadius.circular(6),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  studentId.isNotEmpty ? 'MSSV: $studentId' : 'MSSV: 218060****',
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  payload.semesterLabel,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'BILL #9821',
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: palette.accentPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCutLine() {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: palette.dividerColor,
            thickness: 1,
            height: 1,
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '- - - ✂ CẮT TẠI ĐÂY NẾU MUỐN GIẤU BA MẸ - - -',
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: palette.textSecondary.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: palette.dividerColor,
            thickness: 1,
            height: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildHeroStats(GachaRank rank) {
    final String leftLabel;
    final String leftVal;
    final String rightLabel;
    final String rightVal;
    final String rightBadge;

    switch (payload) {
      case final SemesterResultPayload sem:
        leftLabel = 'GPA KỲ NÀY';
        leftVal = sem.termGpa.toStringAsFixed(2);
        rightLabel = 'GPA TÍCH LŨY';
        rightVal = sem.newCumulativeGpa.toStringAsFixed(2);
        final double delta = sem.deltaCumulativeGpa;
        rightBadge = delta >= 0
            ? '📈 +${delta.toStringAsFixed(2)} Vượt KPI'
            : '📉 ${delta.toStringAsFixed(2)} Cần gỡ';

      case final RetakeCampaignPayload retake:
        leftLabel = 'GPA SAU GỠ';
        leftVal = retake.projectedGpa.toStringAsFixed(2);
        rightLabel = 'GPA TRƯỚC GỠ';
        rightVal = retake.currentGpa.toStringAsFixed(2);
        rightBadge = '🚀 +${retake.totalDeltaGpa.toStringAsFixed(2)} Bật mạnh';

      case final TargetStrategyPayload target:
        leftLabel = 'MỤC TIÊU KỲ TỚI';
        leftVal = target.targetGpa.toStringAsFixed(2);
        rightLabel = 'GPA HIỆN TẠI';
        rightVal = target.currentGpa.toStringAsFixed(2);
        rightBadge = target.feasibility.labelVi;
    }

    return Row(
      children: [
        // Left Column: Main score + Gacha Rank badge
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: isSquare ? 5 : 8),
            decoration: BoxDecoration(
              color: palette.heroBoxBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  leftLabel,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: palette.accentPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        leftVal,
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: isSquare ? 20 : 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '/ 4.0',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: rank.gradientColors),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${rank.label} ${rank.title}',
                      style: const TextStyle(
                        fontFamily: AppConstants.fontFamily,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Right Column: Cumulative or Current GPA
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: isSquare ? 5 : 8),
            decoration: BoxDecoration(
              color: palette.heroBoxBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  rightLabel,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: palette.accentSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                if (hideCumulative) ...[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '****',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: isSquare ? 20 : 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '/ 4.0',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '🔒 Đã ẩn nhân phẩm',
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          rightVal,
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: isSquare ? 20 : 24,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '/ 4.0',
                          style: TextStyle(
                            fontFamily: AppConstants.fontFamily,
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accentSecondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        rightBadge,
                        style: TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: palette.accentSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCoursesTable(int maxCourses) {
    final List<Widget> rows = [];

    switch (payload) {
      case final SemesterResultPayload sem:
        // Prioritize highest GPA/credit courses when truncated in compact aspect ratios.
        final List<StudioCourseSnapshot> ordered =
            List<StudioCourseSnapshot>.of(sem.courses)..sort(
              (StudioCourseSnapshot a, StudioCourseSnapshot b) {
                final int gpaCmp = b.gpa4.compareTo(a.gpa4);
                if (gpaCmp != 0) return gpaCmp;
                return b.credits.compareTo(a.credits);
              },
            );
        final int total = ordered.length;
        final int displayCount = total > maxCourses ? maxCourses : total;
        for (int i = 0; i < displayCount; i++) {
          final StudioCourseSnapshot c = ordered[i];
          rows.add(_buildReceiptRow(
            '${c.name} (${c.credits} TC)',
            '${c.letterGrade} (${c.gpa4.toStringAsFixed(1)})',
            isHighlight: c.letterGrade.startsWith('A'),
          ));
        }
        if (total > maxCourses) {
          rows.add(_buildReceiptRow(
            '... và +${total - maxCourses} học phần khác',
            'ĐÃ ĐẠT',
            isMuted: true,
          ));
        }

      case final RetakeCampaignPayload retake:
        final int total = retake.retakeItems.length;
        final int displayCount = total > maxCourses ? maxCourses : total;
        for (int i = 0; i < displayCount; i++) {
          final StudioRetakeSnapshot item = retake.retakeItems[i];
          rows.add(_buildReceiptRow(
            '${item.name} (${item.credits} TC)',
            '${item.currentLetter} ➔ ${item.targetLetter} (+${item.deltaGpa.toStringAsFixed(2)})',
            isHighlight: true,
          ));
        }
        if (total > maxCourses) {
          rows.add(_buildReceiptRow(
            '... và +${total - maxCourses} môn cần cải thiện khác',
            'ROI CAO',
            isMuted: true,
          ));
        }

      case final TargetStrategyPayload target:
        final int total = target.recommendedPlans.length;
        final int displayCount = total > maxCourses ? maxCourses : total;
        for (int i = 0; i < displayCount; i++) {
          final StrategyPlan plan = target.recommendedPlans[i];
          final String planSummary =
              plan.buckets.map((b) => b.formattedSummary).join(' + ');
          rows.add(_buildReceiptRow(
            plan.title,
            planSummary,
            isHighlight: i == 0,
          ));
        }
        if (total == 0) {
          rows.add(_buildReceiptRow(
            'Mục tiêu ${target.nextTermCredits} tín chỉ',
            'Cần GPA kỳ ${target.requiredTermGpa.toStringAsFixed(2)}',
          ));
        }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'HỌC PHẦN (TÍN CHỈ)',
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: palette.textSecondary,
              ),
            ),
            Text(
              'KẾT QUẢ',
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ...rows,
      ],
    );
  }

  Widget _buildReceiptRow(
    String title,
    String value, {
    bool isHighlight = false,
    bool isMuted = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isSquare ? 1.5 : 2.5),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 10,
                fontWeight: isHighlight ? FontWeight.w700 : FontWeight.w500,
                color: isMuted ? palette.textSecondary : palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '.......',
            style: TextStyle(
              fontSize: 9,
              letterSpacing: 2,
              color: palette.dividerColor,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
              decoration: BoxDecoration(
                color: isHighlight
                    ? palette.accentPrimary.withValues(alpha: 0.12)
                    : palette.summaryBackground,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: isHighlight ? palette.accentPrimary : palette.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBox() {
    final String labelLeft;
    final String valLeft;
    final String labelRight;
    final String valRight;

    switch (payload) {
      case final SemesterResultPayload sem:
        labelLeft = 'TỔNG TÍN KỲ NÀY';
        valLeft = '${sem.termCredits} TÍN CHỈ';
        labelRight = 'ĐIỂM QUY ĐỔI';
        valRight = '${(sem.termGpa * sem.termCredits).toStringAsFixed(1)} ĐIỂM';

      case final RetakeCampaignPayload retake:
        labelLeft = 'SỐ MÔN CẢI THIỆN';
        valLeft = '${retake.retakeItems.length} HỌC PHẦN';
        labelRight = 'TỔNG ĐỘ BẬT';
        valRight = '+${retake.totalDeltaGpa.toStringAsFixed(2)} GPA';

      case final TargetStrategyPayload target:
        labelLeft = 'TÍN CHỈ KỲ TỚI';
        valLeft = '${target.nextTermCredits} TÍN CHỈ';
        labelRight = 'ĐỘ KHẢ THI';
        valRight = target.feasibility.labelVi.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.summaryBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  labelLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 7.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                Text(
                  valLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  labelRight,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 7.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                Text(
                  valRight,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: palette.accentPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
