import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'animated_widgets.dart';

Future<void> showPurlyEditPopup(BuildContext context, {String? whatsappPhone}) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'PurlyEdit Agency',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 380),
    pageBuilder: (ctx, anim, secondaryAnim) {
      return _PurlyEditDialog(
        whatsappPhone: whatsappPhone ?? '919989152333',
      );
    },
    transitionBuilder: (ctx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _PurlyEditDialog extends StatelessWidget {
  final String whatsappPhone;

  const _PurlyEditDialog({required this.whatsappPhone});

  static const _crimson = Color(0xFFE11D48);
  static const _obsidian = Color(0xFF141416);
  static const _cardBorder = Color(0xFF2A2A2F);

  @override
  Widget build(BuildContext context) {
    final services = [
      (Icons.code_rounded, 'Web & App Dev'),
      (Icons.movie_creation_rounded, 'Video Editing'),
      (Icons.photo_camera_rounded, 'Photo Craft'),
      (Icons.brush_rounded, 'Brand Graphics'),
    ];

    return Center(
      child: Material(
        color: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: Particles(
            type: ParticleType.confetti,
            count: 14,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 22),
              padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _obsidian,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: _cardBorder, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: _crimson.withValues(alpha: 0.22),
                blurRadius: 34,
                spreadRadius: 1,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, color: Colors.white70, size: 18),
                  ),
                ),
              ),
              FadeSlideIn(
                delay: const Duration(milliseconds: 60),
                offsetY: 14,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: _crimson.withValues(alpha: 0.28),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/purlyedit_logo.png',
                    width: 68,
                    height: 68,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 110),
                offsetY: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _crimson.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _crimson.withValues(alpha: 0.45)),
                  ),
                  child: const Text(
                    'DESIGNED BY',
                    style: TextStyle(
                      color: _crimson,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                delay: const Duration(milliseconds: 150),
                offsetY: 12,
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.3),
                    children: [
                      TextSpan(text: 'Purly', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'Edit ', style: TextStyle(color: _crimson)),
                      TextSpan(text: 'Agency', style: TextStyle(color: Colors.white70, fontSize: 18)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                delay: const Duration(milliseconds: 190),
                offsetY: 10,
                child: const Text(
                  'A premium web development and creative media agency — we build fast, secure websites, apps, and craft high-impact video, photo, and brand graphic layouts.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                offsetY: 10,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: services.map((s) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(s.$1, size: 14, color: _crimson),
                          const SizedBox(width: 6),
                          Text(
                            s.$2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),
              FadeSlideIn(
                delay: const Duration(milliseconds: 290),
                offsetY: 10,
                child: Row(
                  children: [
                    Expanded(
                      child: PressScale(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: _cardBorder),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Explore App', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PressScale(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            ApiService.openWhatsApp(
                              whatsappPhone,
                              'Hi PurlyEdit Agency! I saw your design on the KSR Coconuts app and want to inquire about your web/app/media services.',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _crimson,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          icon: const Icon(Icons.chat_rounded, size: 16),
                          label: const Text('Hire Us', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Divider(color: _cardBorder, height: 1),
              const SizedBox(height: 10),
              const Text(
                '© 2026 PurlyEdit Agency • Developed by Nani Balaga',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }
}
