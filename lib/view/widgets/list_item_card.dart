import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../model/response_model.dart';
import '../../provider/provider.dart';
import '../../router/app_router.dart';
import 'package:intl/intl.dart';

class ListItemCard extends StatefulWidget {
  final int index;
  final Response surveyData;
  final bool isDesktop;

  const ListItemCard({
    super.key,
    required this.index,
    required this.surveyData,
    required this.isDesktop,
  });

  @override
  State<ListItemCard> createState() => _ListItemCardState();
}

class _ListItemCardState extends State<ListItemCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Helper method to format date range for display
  String _formatDateRange(DateTime? startDate, DateTime? endDate) {
    if (startDate != null && endDate != null) {
      // Check if both dates are in the same year
      if (startDate.year == endDate.year) {
        // Format as "03-APR to 06-APR 2025"
        final startFormat =
            DateFormat('dd-MMM').format(startDate).toUpperCase();
        final endFormat = DateFormat('dd-MMM').format(endDate).toUpperCase();
        final year = DateFormat('yyyy').format(startDate);
        return 'Period: $startFormat to $endFormat $year';
      } else {
        // Different years, show full dates
        final dateFormat = DateFormat('dd-MMM-yyyy').format;
        return 'Period: ${dateFormat(startDate).toUpperCase()} to ${dateFormat(endDate).toUpperCase()}';
      }
    } else if (startDate != null) {
      return 'Start: ${DateFormat('dd-MMM-yyyy').format(startDate).toUpperCase()}';
    } else if (endDate != null) {
      return 'End: ${DateFormat('dd-MMM-yyyy').format(endDate).toUpperCase()}';
    }
    return '';
  }

  // Get enhanced color scheme based on survey type
  Map<String, Color> _getSurveyTypeColors(String? surveyType) {
    if (surveyType == null) {
      return {
        'primary': const Color(0xFF6B7280),
        'secondary': const Color(0xFFF3F4F6),
        'accent': const Color(0xFF9CA3AF),
      };
    }

    String type = surveyType.toLowerCase();

    if (type.contains('feedback')) {
      return {
        'primary': const Color(0xFF3B82F6),
        'secondary': const Color(0xFFEBF4FF),
        'accent': const Color(0xFF60A5FA),
      };
    } else if (type.contains('evaluation')) {
      return {
        'primary': const Color(0xFFF59E0B),
        'secondary': const Color(0xFFFEF3C7),
        'accent': const Color(0xFFFBBF24),
      };
    } else if (type.contains('assessment')) {
      return {
        'primary': const Color(0xFF10B981),
        'secondary': const Color(0xFFD1FAE5),
        'accent': const Color(0xFF34D399),
      };
    } else if (type.contains('test')) {
      return {
        'primary': const Color(0xFF8B5CF6),
        'secondary': const Color(0xFFEDE9FE),
        'accent': const Color(0xFFA78BFA),
      };
    }

    return {
      'primary': const Color(0xFF6B7280),
      'secondary': const Color(0xFFF3F4F6),
      'accent': const Color(0xFF9CA3AF),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = _getSurveyTypeColors(widget.surveyData.survey?.surveyType);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: GestureDetector(
              onTapDown: (_) => _animationController.forward(),
              onTapUp: (_) => _animationController.reverse(),
              onTapCancel: () => _animationController.reverse(),
              onTap: () {
                if (!widget.isDesktop && widget.surveyData.survey != null) {
                  final surveyPath =
                      ScreenPaths.questionRoute(widget.surveyData.id);
                  context.go(surveyPath, extra: widget.surveyData);
                } else {
                  final provider =
                      Provider.of<QuestionProvider>(context, listen: false);
                  provider.loadQuestionsScreen(
                    widget.surveyData.id.toString(),
                    widget.surveyData.survey!.id.toString(),
                  );
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: isDarkMode ? Colors.grey[850] : Colors.white,
                  border: Border.all(
                    color: Colors.grey.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          colors['secondary']!.withValues(alpha: 0.5),
                          colors['secondary']!.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          // Leading section with enhanced index
                          Container(
                            width: 35,
                            height: 35,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [colors['primary']!, colors['accent']!],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Center(
                              child: Text(
                                (widget.index + 1).toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Main content
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title and type
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.surveyData.survey?.survey ?? '',
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 16,
                                          color: isDarkMode
                                              ? Colors.white
                                              : const Color(0xFF1F2937),
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (widget.surveyData.survey?.surveyType !=
                                        null)
                                      Text(
                                        widget.surveyData.survey!.surveyType!,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12,
                                          color: colors['primary']!,
                                        ),
                                      ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // Details section
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: [
                                    if (widget.surveyData.batch != null)
                                      _buildDetailChip(
                                        isDate: false,
                                        icon: Icons.group_outlined,
                                        label: 'Batch',
                                        value: widget.surveyData.batch!,
                                        colors: colors,
                                        isDarkMode: isDarkMode,
                                      ),
                                    if (widget.surveyData.location != null)
                                      _buildDetailChip(
                                        isDate: false,
                                        icon: Icons.location_on_outlined,
                                        label: 'Location',
                                        value: widget.surveyData.location!,
                                        colors: colors,
                                        isDarkMode: isDarkMode,
                                      ),
                                    if (widget.surveyData.startDate != null ||
                                        widget.surveyData.endDate != null)
                                      _buildDetailChip(
                                        isDate: true,
                                        icon: Icons.calendar_today_outlined,
                                        label: '',
                                        value: _formatDateRange(
                                          widget.surveyData.startDate,
                                          widget.surveyData.endDate,
                                        ),
                                        colors: colors,
                                        isDarkMode: isDarkMode,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 16),

                          // Trailing arrow
                          SvgPicture.asset(
                            'assets/icons/arrow.svg',
                          ),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String label,
    required bool isDate,
    required String value,
    required Map<String, Color> colors,
    required bool isDarkMode,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.grey[800]
            : colors['secondary']!.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors['primary']!.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: colors['primary']!.withValues(alpha: 0.7),
          ),
          const SizedBox(width: 6),
          Text(
            label.isNotEmpty ? '$label: $value' : value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isDate ? FontWeight.bold : FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
