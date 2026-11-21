import 'package:flexgpa/core/constants/app_constants.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_models.dart';
import 'package:flexgpa/features/flex_studio/domain/studio_payload.dart';
import 'package:flexgpa/features/flex_studio/presentation/widgets/subtle_brand_footer.dart';
import 'package:material_ui/material_ui.dart';

/// Template 2: GPA Wrapped (Spotify Wrapped inspired, giant typography, vibrant gradients).
class GpaWrappedTemplate extends StatelessWidget {
  const GpaWrappedTemplate({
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
    final String school = payload.universityName.trim();

    return Container(
      decoration: BoxDecoration(
        color: palette.cardBackground,
        gradient: palette.cardGradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.cardBackground,
                palette.heroBoxBackground,
              ],
            ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: palette.accentPrimary.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        isSquare ? 16 : 22,
        18,
        isSquare ? 16 : 22,
      ),
      child: Stack(
        children: [
          // Ambient decorative circles
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    palette.accentPrimary.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -40,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    palette.accentSecondary.withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. TOP BRANDING PILL
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accentPrimary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🌈', style: TextStyle(fontSize: 10)),
                          const SizedBox(width: 4),
                          Text(
                            'GPA WRAPPED • ${payload.semesterLabel}',
                            style: TextStyle(
                              fontFamily: AppConstants.fontFamily,
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: palette.accentPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: rank.gradientColors),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${rank.label} RANK',
                        style: const TextStyle(
                          fontFamily: AppConstants.fontFamily,
                          fontSize: 8.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 2. MONIKER / TITLE
              if (school.isNotEmpty) ...[
                Text(
                  school.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                _resolveMoniker(),
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: isSquare ? 18 : 22,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  height: 1.15,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 8),

              // 3. GIANT HERO NUMBER
              _buildGiantHero(rank, isSquare),
              SizedBox(height: isSquare ? 6 : 12),

              // 4. METRIC CARDS GRID
              _buildMetricsGrid(rank, isSquare),
              if (!isSquare) const Spacer() else const SizedBox(height: 4),

              // 5. BRAND FOOTER
              SubtleBrandFooter(palette: palette, isCompact: isSquare),
            ],
          ),
        ],
      ),
    );
  }

  String _resolveMoniker() {
    switch (payload) {
      case final SemesterResultPayload sem:
        if (sem.termGpa >= 3.60) return 'Chiến Thần Săn Học Bổng 👑';
        if (sem.termGpa >= 3.20) return 'Vững Vàng Phong Độ ⭐';
        if (sem.termGpa >= 2.00) return 'Sinh Tồn Qua Môn Ngoạn Mục 🔥';
        return 'Chuyên Gia Lội Ngược Dòng ⚡';

      case final RetakeCampaignPayload _:
        return 'Chiến Dịch Tẩy Trắng D/D+ 🚀';

      case final TargetStrategyPayload target:
        if (target.targetGpa >= 3.60) return 'Mục Tiêu Đỉnh Nóc Kịch Trần 🎯';
        return 'Lộ Trình Bứt Phá Học Kỳ Mới ✨';
    }
  }

  Widget _buildGiantHero(GachaRank rank, bool isSquare) {
    final String label;
    final String heroVal;
    final String subVal;

    switch (payload) {
      case final SemesterResultPayload sem:
        label = 'GPA KỲ NÀY';
        heroVal = sem.termGpa.toStringAsFixed(2);
        subVal = hideCumulative
            ? 'Tích lũy: **** / 4.0 🔒'
            : 'Tích lũy: ${sem.newCumulativeGpa.toStringAsFixed(2)} (${sem.deltaCumulativeGpa >= 0 ? '+' : ''}${sem.deltaCumulativeGpa.toStringAsFixed(2)})';

      case final RetakeCampaignPayload retake:
        label = 'GPA DỰ KIẾN SAU GỠ';
        heroVal = retake.projectedGpa.toStringAsFixed(2);
        subVal =
            'Độ bật dự kiến: +${retake.totalDeltaGpa.toStringAsFixed(2)} GPA';

      case final TargetStrategyPayload target:
        label = 'MỤC TIÊU GPA';
        heroVal = target.targetGpa.toStringAsFixed(2);
        subVal = 'Cần GPA kỳ: ${target.requiredTermGpa.toStringAsFixed(2)}';
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: isSquare ? 6 : 16,
      ),
      decoration: BoxDecoration(
        color: palette.heroBoxBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: palette.accentPrimary.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: palette.accentPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                heroVal,
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: isSquare ? 32 : 50,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.5,
                  height: 1,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '/ 4.0',
                style: TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subVal,
            style: TextStyle(
              fontFamily: AppConstants.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: palette.accentSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid(GachaRank rank, bool isSquare) {
    final List<Widget> items = [];

    switch (payload) {
      case final SemesterResultPayload sem:
        items.add(_buildStatTile(
          'TỔNG TÍN CHỈ',
          '${sem.termCredits} TC',
          '${sem.courses.length} học phần',
        ));
        items.add(_buildStatTile(
          'ĐÁNH GIÁ',
          rank.title,
          rank.tagline,
          highlight: true,
        ));
        if (!isSquare && sem.courses.isNotEmpty) {
          final topCourse = sem.courses.first;
          items.add(_buildStatTile(
            'HỌC PHẦN NỔI BẬT',
            topCourse.name,
            '${topCourse.letterGrade} (${topCourse.gpa4.toStringAsFixed(1)}) • ${topCourse.credits} TC',
          ));
        }

      case final RetakeCampaignPayload retake:
        items.add(_buildStatTile(
          'MÔN CẢI THIỆN',
          '${retake.retakeItems.length} Môn',
          'Độ ưu tiên cao',
        ));
        items.add(_buildStatTile(
          'ĐỘ BẬT GPA',
          '+${retake.totalDeltaGpa.toStringAsFixed(2)}',
          'Lợi tức cao nhất',
          highlight: true,
        ));
        if (!isSquare && retake.retakeItems.isNotEmpty) {
          final top = retake.retakeItems.first;
          items.add(_buildStatTile(
            'MÔN BẬT MẠNH NHẤT',
            top.name,
            '${top.currentLetter} ➔ ${top.targetLetter} (+${top.deltaGpa.toStringAsFixed(2)})',
          ));
        }

      case final TargetStrategyPayload target:
        items.add(_buildStatTile(
          'TÍN KỲ MỚI',
          '${target.nextTermCredits} TC',
          'Kỳ ${target.semesterLabel}',
        ));
        items.add(_buildStatTile(
          'KHẢ THI',
          target.feasibility.labelVi,
          'Cần GPA ${target.requiredTermGpa.toStringAsFixed(2)}',
          highlight: true,
        ));
        if (!isSquare && target.recommendedPlans.isNotEmpty) {
          final top = target.recommendedPlans.first;
          final String planSummary =
              top.buckets.map((b) => b.formattedSummary).join(' + ');
          items.add(_buildStatTile(
            'KẾ HOẠCH TỐI ƯU',
            top.title,
            planSummary,
          ));
        }
    }

    return Column(
      children: items
          .map((item) => Padding(
                padding: EdgeInsets.only(bottom: isSquare ? 3 : 6),
                child: item,
              ))
          .toList(),
    );
  }

  Widget _buildStatTile(
    String label,
    String value,
    String subtitle, {
    bool highlight = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: isSquare ? 4.5 : 8),
      decoration: BoxDecoration(
        color: highlight
            ? palette.accentPrimary.withValues(alpha: 0.12)
            : palette.summaryBackground,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: palette.textSecondary,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppConstants.fontFamily,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color:
                        highlight ? palette.accentPrimary : palette.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 2,
            child: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
