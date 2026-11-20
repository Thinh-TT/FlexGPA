import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/domain/models/gpa_calculation_results.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/subtle_brand_footer.dart';
import 'package:material_ui/material_ui.dart';

/// Template 3: Gacha Quest Card (RPG collectible card with glowing rank border & stat blocks).
class GachaQuestTemplate extends StatelessWidget {
  const GachaQuestTemplate({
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

  @override
  Widget build(BuildContext context) {
    final GachaRank rank = payload.gachaRank;
    final bool isSquare = aspectRatio == StudioAspectRatio.post1_1;
    final String school = payload.universityName.trim();

    return Container(
      decoration: BoxDecoration(
        color: palette.cardBackground,
        gradient: palette.cardGradient,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: rank.primaryColor,
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: rank.primaryColor.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        isSquare ? 14 : 18,
        16,
        isSquare ? 14 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. TOP QUEST BADGE & STARS
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: rank.gradientColors),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${rank.label} CARD • ${_buildStars(rank.starCount)}',
                    style: const TextStyle(
                      fontFamily: AppConstants.fontFamily,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: palette.summaryBackground,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'QUEST ACTIVE ⚔️',
                    style: TextStyle(
                      fontFamily: AppConstants.fontFamily,
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: palette.accentPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // 2. HEADER: SCHOOL & QUEST TITLE
          if (school.isNotEmpty) ...[
            Text(
              school.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
          ],
          Text(
            _resolveQuestTitle(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: isSquare ? 16 : 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
              color: palette.textPrimary,
            ),
          ),
          const SizedBox(height: 8),

          // 3. RPG STAT BLOCKS (3 Columns)
          _buildRpgStatBlocks(rank),
          const SizedBox(height: 10),

          // 4. QUEST OBJECTIVES / SKILL TREE
          _buildQuestObjectives(isSquare),
          const Spacer(),

          // 5. BRAND FOOTER
          SubtleBrandFooter(palette: palette, isCompact: isSquare),
        ],
      ),
    );
  }

  String _buildStars(int count) {
    return List.filled(count, '★').join();
  }

  String _resolveQuestTitle() {
    switch (payload) {
      case final SemesterResultPayload sem:
        return 'NHIỆM VỤ HỌC KỲ ${sem.semesterLabel}';
      case final RetakeCampaignPayload _:
        return 'CHIẾN DỊCH PHỤC THÙ ĐIỂM SỐ';
      case final TargetStrategyPayload target:
        return 'THẺ ĐẶT CỌC MỤC TIÊU ${target.targetGpa.toStringAsFixed(2)}';
    }
  }

  Widget _buildRpgStatBlocks(GachaRank rank) {
    final String stat1Label;
    final String stat1Val;
    final String stat2Label;
    final String stat2Val;
    final String stat3Label;
    final String stat3Val;

    switch (payload) {
      case final SemesterResultPayload sem:
        stat1Label = 'GPA KỲ NÀY';
        stat1Val = sem.termGpa.toStringAsFixed(2);
        stat2Label = 'TÍN CHỈ';
        stat2Val = '${sem.termCredits} TC';
        stat3Label = 'TÍCH LŨY';
        stat3Val = hideCumulative
            ? '****'
            : sem.newCumulativeGpa.toStringAsFixed(2);

      case final RetakeCampaignPayload retake:
        stat1Label = 'GPA HIỆN TẠI';
        stat1Val = retake.currentGpa.toStringAsFixed(2);
        stat2Label = 'MÔN CẢI THIỆN';
        stat2Val = '${retake.retakeItems.length} Môn';
        stat3Label = 'BUFF DỰ KIẾN';
        stat3Val = '+${retake.totalDeltaGpa.toStringAsFixed(2)}';

      case final TargetStrategyPayload target:
        stat1Label = 'MỤC TIÊU';
        stat1Val = target.targetGpa.toStringAsFixed(2);
        stat2Label = 'TÍN KỲ MỚI';
        stat2Val = '${target.nextTermCredits} TC';
        stat3Label = 'ĐỘ KHẢ THI';
        stat3Val = target.feasibility.labelVi;
    }

    return Row(
      children: [
        Expanded(child: _buildRpgStatBox(stat1Label, stat1Val, isMain: true)),
        const SizedBox(width: 6),
        Expanded(child: _buildRpgStatBox(stat2Label, stat2Val)),
        const SizedBox(width: 6),
        Expanded(child: _buildRpgStatBox(stat3Label, stat3Val)),
      ],
    );
  }

  Widget _buildRpgStatBox(String label, String value, {bool isMain = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: isMain
            ? palette.accentPrimary.withValues(alpha: 0.12)
            : palette.heroBoxBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isMain
              ? palette.accentPrimary.withValues(alpha: 0.4)
              : palette.dividerColor,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 7.5,
              fontWeight: FontWeight.w700,
              color: isMain ? palette.accentPrimary : palette.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: isMain ? 15 : 13,
              fontWeight: FontWeight.w900,
              color: palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestObjectives(bool isSquare) {
    final int maxItems = isSquare ? 3 : 5;
    final List<Widget> items = [];

    switch (payload) {
      case final SemesterResultPayload sem:
        final int count = sem.courses.length;
        final int display = count > maxItems ? maxItems : count;
        for (int i = 0; i < display; i++) {
          final StudioCourseSnapshot c = sem.courses[i];
          items.add(_buildObjectiveRow(
            '⚔️ ${c.name}',
            '${c.letterGrade} • ${c.credits} TC',
          ));
        }
        if (count > maxItems) {
          items.add(_buildObjectiveRow(
            '🛡️ +${count - maxItems} học phần hoàn thành khác',
            'ĐÃ ĐẠT',
          ));
        }

      case final RetakeCampaignPayload retake:
        final int count = retake.retakeItems.length;
        final int display = count > maxItems ? maxItems : count;
        for (int i = 0; i < display; i++) {
          final StudioRetakeSnapshot item = retake.retakeItems[i];
          items.add(_buildObjectiveRow(
            '🎯 Cải thiện ${item.name}',
            '${item.currentLetter} ➔ ${item.targetLetter}',
          ));
        }

      case final TargetStrategyPayload target:
        final int count = target.recommendedPlans.length;
        final int display = count > maxItems ? maxItems : count;
        for (int i = 0; i < display; i++) {
          final StrategyPlan plan = target.recommendedPlans[i];
          final String planSummary =
              plan.buckets.map((b) => b.formattedSummary).join(' + ');
          items.add(_buildObjectiveRow(
            '📜 ${plan.title}',
            planSummary,
          ));
        }
        if (count == 0) {
          items.add(_buildObjectiveRow(
            '🎯 Nhiệm vụ đạt GPA',
            'Cần GPA kỳ ${target.requiredTermGpa.toStringAsFixed(2)}',
          ));
        }
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.summaryBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'MỤC TIÊU NHIỆM VỤ (QUEST OBJECTIVES)',
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 7.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: palette.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          ...items,
        ],
      ),
    );
  }

  Widget _buildObjectiveRow(String title, String badge) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: palette.cardBackground,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: palette.dividerColor,
                  width: 0.8,
                ),
              ),
              child: Text(
                badge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: 8.5,
                  fontWeight: FontWeight.w700,
                  color: palette.accentPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
