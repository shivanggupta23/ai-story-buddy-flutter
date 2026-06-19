import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/story_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/buddy_card.dart';
import '../widgets/primary_button.dart';
import '../widgets/quiz_card.dart';
import '../widgets/story_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          _BackgroundDecor(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                children: [
                  _Header(),
                  const SizedBox(height: 24),
                  const BuddyCard(),
                  const SizedBox(height: 24),
                  const StoryCard(),
                  const SizedBox(height: 16),
                  _QuizSection(confettiController: _confettiController),
                  const SizedBox(height: 20),
                  _ActionButton(),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              numberOfParticles: 30,
              colors: const [
                AppColors.primary,
                AppColors.accent,
                AppColors.success,
                Colors.pinkAccent,
                Colors.blueAccent,
              ],
              emissionFrequency: 0.08,
              gravity: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Story Buddy 🤖',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.darkPurple,
              ),
            ),
            Text(
              'Read, Listen & Learn!',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.lightPurple,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.headphones_rounded,
              color: AppColors.primary, size: 24),
        ),
      ],
    );
  }
}

class _QuizSection extends StatefulWidget {
  final ConfettiController confettiController;

  const _QuizSection({required this.confettiController});

  @override
  State<_QuizSection> createState() => _QuizSectionState();
}

class _QuizSectionState extends State<_QuizSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  bool _wasSuccess = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        if (provider.showQuiz && !_animController.isCompleted) {
          _animController.forward();
        }

        if (provider.state == StoryState.success && !_wasSuccess) {
          _wasSuccess = true;
          widget.confettiController.play();
        }

        if (provider.state == StoryState.idle) {
          _wasSuccess = false;
          _animController.reset();
        }

        if (!provider.showQuiz) return const SizedBox.shrink();

        return Column(
          children: [
            FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: const QuizCard(),
              ),
            ),
            if (provider.state == StoryState.success) ...[
              const SizedBox(height: 16),
              FadeTransition(
                opacity: _fadeAnim,
                child: _SuccessCard(),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SuccessCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF06D6A0), Color(0xFF0BAB8E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text('🎊', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            'Amazing job!',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "Pip's gear is Blue! You remembered perfectly!",
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => context.read<StoryProvider>().resetAll(),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.5)),
              ),
              child: Text(
                '🔄 Play Again',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<StoryProvider>(
      builder: (context, provider, _) {
        final isLoading = provider.state == StoryState.loading;
        final isSpeaking = provider.state == StoryState.speaking;
        final isSuccess = provider.state == StoryState.success;

        if (isSuccess) return const SizedBox.shrink();

        return PrimaryButton(
          label: isSpeaking
              ? 'Listening...'
              : isLoading
                  ? 'Getting ready...'
                  : '🎙️ Read Me a Story',
          isLoading: isLoading || isSpeaking,
          onPressed: (isLoading || isSpeaking)
              ? null
              : () => provider.readStory(context),
        );
      },
    );
  }
}

class _BackgroundDecor extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: _BgPainter(),
        ),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.06)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.08), 120,
        paint);
    canvas.drawCircle(
        Offset(size.width * 0.05, size.height * 0.25), 80, paint);

    final paint2 = Paint()
      ..color = AppColors.accent.withOpacity(0.07)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
        Offset(size.width * 0.5, size.height * 0.95), 100, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
