import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../utils/app_colors.dart';

class BuddyCard extends StatefulWidget {
  const BuddyCard({super.key});

  @override
  State<BuddyCard> createState() => _BuddyCardState();
}

class _BuddyCardState extends State<BuddyCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;
  late Animation<double> _bounceAnim;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0, end: -8).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        final isHappy = provider.state == StoryState.success;
        final isSpeaking = provider.state == StoryState.speaking;

        return AnimatedBuilder(
          animation: _bounceAnim,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, isSpeaking ? _bounceAnim.value : 0),
              child: child,
            );
          },
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isHappy
                      ? AppColors.success.withOpacity(0.15)
                      : AppColors.lightPurple,
                  border: Border.all(
                    color: isHappy ? AppColors.success : AppColors.primary,
                    width: 3,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isHappy ? AppColors.success : AppColors.primary)
                          .withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _RobotFace(isHappy: isHappy, isSpeaking: isSpeaking),
                ),
              ),
              const SizedBox(height: 10),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Text(
                  isHappy
                      ? '🎉 Yay! You got it right!'
                      : isSpeaking
                          ? '🤖 Reading your story...'
                          : '👋 Hi! I\'m Pip!',
                  key: ValueKey(provider.state),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isHappy ? AppColors.success : AppColors.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RobotFace extends StatelessWidget {
  final bool isHappy;
  final bool isSpeaking;

  const _RobotFace({required this.isHappy, required this.isSpeaking});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(120, 120),
      painter: _RobotPainter(isHappy: isHappy, isSpeaking: isSpeaking),
    );
  }
}

class _RobotPainter extends CustomPainter {
  final bool isHappy;
  final bool isSpeaking;

  _RobotPainter({required this.isHappy, required this.isSpeaking});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final bodyPaint = Paint()
      ..color = isHappy ? const Color(0xFF06D6A0) : const Color(0xFF6F2BC2);
    canvas.drawCircle(Offset(cx, cy), size.width / 2, bodyPaint);

    final eyePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(cx - 18, cy - 10), 14, eyePaint);
    canvas.drawCircle(Offset(cx + 18, cy - 10), 14, eyePaint);

    final pupilPaint = Paint()
      ..color = isHappy ? const Color(0xFF06D6A0) : const Color(0xFF36165E);
    canvas.drawCircle(Offset(cx - 18, cy - 10), 7, pupilPaint);
    canvas.drawCircle(Offset(cx + 18, cy - 10), 7, pupilPaint);

    final shinePaint = Paint()..color = Colors.white.withOpacity(0.8);
    canvas.drawCircle(Offset(cx - 15, cy - 14), 3, shinePaint);
    canvas.drawCircle(Offset(cx + 21, cy - 14), 3, shinePaint);

    final mouthPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (isHappy) {
      final path = Path();
      path.moveTo(cx - 18, cy + 20);
      path.quadraticBezierTo(cx, cy + 38, cx + 18, cy + 20);
      canvas.drawPath(path, mouthPaint);
    } else if (isSpeaking) {
      final ovalPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy + 26), width: 20, height: 14),
        ovalPaint,
      );
    } else {
      canvas.drawLine(
        Offset(cx - 14, cy + 26),
        Offset(cx + 14, cy + 26),
        mouthPaint,
      );
    }

    final antennaPaint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy - 46), Offset(cx, cy - 60), antennaPaint);
    canvas.drawCircle(Offset(cx, cy - 62), 5,
        Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(_RobotPainter old) =>
      old.isHappy != isHappy || old.isSpeaking != isSpeaking;
}
