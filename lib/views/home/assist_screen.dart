import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../../controllers/home/assist_controller.dart';
import '../widgets/brand_header.dart';

class AssistScreen extends StatefulWidget {
  const AssistScreen({super.key});

  @override
  State<AssistScreen> createState() => _AssistScreenState();
}

class _AssistScreenState extends State<AssistScreen> {
  late AssistController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AssistController();
    _controller.addListener(_onControllerUpdate);

    // Fetch data from Firestore on entry
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchAssistData();
    });
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.accentTeal),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'ASSIST TOOLS',
            style: AppFonts.headingSemiBold.copyWith(
              color: AppColors.accentTeal,
              letterSpacing: 2,
            ),
          ),
        ),
        body: _controller.isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accentTeal),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandHeader(),
                    const SizedBox(height: 32),
                    // 1. SYSTEM INSIGHT CARD (Firestore Data Only)
                    _buildInsightHeader(),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildInsightHeader() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.accentTeal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
          color: AppColors.accentTeal.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, ${_controller.firstName ?? 'User'}',
            style: AppFonts.headingSemiBold.copyWith(
              color: AppColors.accentTeal,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentTeal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_controller.zoneName ?? 'Engaged'} Zone',
              style: AppFonts.bodyRegular.copyWith(
                color: AppColors.accentTeal,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoRow(
            icon: Icons.auto_awesome,
            title: 'Current Insight',
            content: _controller.message ?? 'Synchronizing with your system...',
          ),
          const SizedBox(height: 20),
          _buildInfoRow(
            icon: Icons.flash_on,
            title: 'Suggested Action',
            content: _controller.directive ?? 'Breathe and center yourself.',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.accentTeal, size: 20),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white38,
                  fontSize: 10,
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                content,
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
