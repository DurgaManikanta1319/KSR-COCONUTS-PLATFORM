import 'package:flutter/material.dart';

/// Shows a realistic Android Notification Shade preview with the KSR Coconuts
/// dark emerald-green premium notification card before sending or scheduling.
Future<bool?> showAndroidNotificationPreview(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm & Push Now',
  bool showConfirm = true,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (ctx) => _AndroidNotificationPreviewDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      showConfirm: showConfirm,
    ),
  );
}

class _AndroidNotificationPreviewDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final bool showConfirm;

  const _AndroidNotificationPreviewDialog({
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.showConfirm,
  });

  String _formattedTime(DateTime d) {
    var h = d.hour % 12;
    if (h == 0) h = 12;
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formattedDate(DateTime d) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[d.weekday - 1]} ${d.day} ${months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final timeStr = _formattedTime(now);
    final dateStr = _formattedDate(now);
    final displayTitle = title.trim().isEmpty ? 'Good Morning! ☀️🥥🌴' : title.trim();
    final displayBody = message.trim().isEmpty
        ? 'Start your day with freshness, happiness & positivity!'
        : message.trim();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Android Notification Shade Screen Mockup
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 470, maxHeight: 540),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF4B7E69),
                    Color(0xFF376853),
                    Color(0xFF204A38),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.45),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Android Status Bar Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          const Icon(Icons.wifi_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 0.8),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'VoLTE',
                              style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(Icons.signal_cellular_alt_rounded, color: Colors.white, size: 14),
                          const SizedBox(width: 5),
                          const Icon(Icons.battery_full_rounded, color: Colors.white, size: 15),
                          const SizedBox(width: 3),
                          const Text(
                            '88%',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Clock + Date + Notification Settings Bell
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                timeStr,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                dateStr,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white.withValues(alpha: 0.92),
                            size: 22,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Premium Dark Emerald KSR Notification Card
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF115426),
                              Color(0xFF0A3C19),
                              Color(0xFF072A12),
                            ],
                          ),
                          border: Border.all(
                            color: const Color(0xFF9EE83B).withValues(alpha: 0.55),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.32),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            Positioned(
                              right: -18,
                              bottom: -18,
                              child: Container(
                                width: 96,
                                height: 70,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFF5F9D8),
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(42),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 6,
                              bottom: 6,
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/images/products/tender.jpg',
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Text('🥥', style: TextStyle(fontSize: 28)),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(9),
                                        child: Image.asset(
                                          'assets/images/logo.jpg',
                                          width: 32,
                                          height: 32,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            width: 32,
                                            height: 32,
                                            color: const Color(0xFF2E7D32),
                                            alignment: Alignment.center,
                                            child: const Text(
                                              'KSR',
                                              style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Expanded(
                                        child: Text(
                                          'KSR Coconuts',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'Just now',
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.78),
                                          fontSize: 11,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      Icon(
                                        Icons.keyboard_arrow_up_rounded,
                                        color: Colors.white.withValues(alpha: 0.78),
                                        size: 16,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 48),
                                    child: Text(
                                      displayTitle,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    height: 2.5,
                                    width: 64,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(4),
                                      gradient: const LinearGradient(
                                        colors: [Color(0xFF9EE83B), Color(0xFFFDE047)],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 54),
                                    child: Text(
                                      displayBody,
                                      style: const TextStyle(
                                        color: Color(0xFFEAF7EB),
                                        fontSize: 12.5,
                                        height: 1.32,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 9),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F6B2),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      '💚 KSR COCONUTS',
                                      style: TextStyle(
                                        color: Color(0xFF0A3817),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    'Freshness You Can Trust! 🥥',
                                    style: TextStyle(
                                      color: Color(0xFFD5F5D8),
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Bottom Dismiss X Circle inside Shade
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: InkWell(
                      onTap: () => Navigator.pop(context, false),
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A4D43).withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Bottom Action Bar
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Edit Message', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
                if (showConfirm) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: const Color(0xFF07110B),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      icon: const Icon(Icons.send_rounded, size: 17),
                      label: Text(confirmLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
