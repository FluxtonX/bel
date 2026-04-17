import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/core_button.dart';
import '../widgets/background_wrapper.dart';
import '../regulation/regulation_quiz_screen.dart';
import '../../controllers/assessment/quiz_controller.dart';
import '../../models/assessment/question_model.dart';
import '../widgets/brand_header.dart';

class BaselineQuizScreen extends StatefulWidget {
  final String
  quizType; // This will now act as the ageGroup, e.g., '7-10', '11-14', '15-17', 'Adult'

  const BaselineQuizScreen({super.key, required this.quizType});

  @override
  State<BaselineQuizScreen> createState() => _BaselineQuizScreenState();
}

class _BaselineQuizScreenState extends State<BaselineQuizScreen> {
  final QuizController _controller = QuizController();
  late List<Question> _currentQuestions;

  @override
  void initState() {
    super.initState();
    // Initialize age group in controller
    _controller.setAgeGroup(widget.quizType);
    _currentQuestions = _controller.filteredQuestions;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: ValueListenableBuilder(
        valueListenable: _controller.answers,
        builder: (context, answers, child) {
          return Column(
            children: [
              const SizedBox(
                height: 40,
              ), // Increased from 10 to move brand text down
              const Center(child: BrandHeader()),
              // Header section
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.accentTeal,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Assessment: ${widget.quizType}',
                        style: AppFonts.headingMedium.copyWith(
                          color: AppColors.accentTeal,
                          fontSize: 20,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

              // Progress Line
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value:
                            answers.values.where((v) => v != null).length /
                            _currentQuestions.length,
                        backgroundColor: Colors.white.withValues(alpha: 0.05),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.accentTeal,
                        ),
                        minHeight: 6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${answers.values.where((v) => v != null).length} of ${_currentQuestions.length} completed',
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.accentTeal.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 0,
                  ),
                  itemCount: _currentQuestions.length + 1,
                  itemBuilder: (context, index) {
                    if (index == _currentQuestions.length) {
                      return _buildSubmitButton();
                    }
                    return _buildQuestionCard(index, answers);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuestionCard(int index, Map<int, int?> answers) {
    final question = _currentQuestions[index];

    return Container(
      margin: const EdgeInsets.only(
        bottom: 32,
      ), // Increased to 32 for better separation between blocks
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accentTeal.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: AppFonts.bodyRegular.copyWith(
                    color: AppColors.accentTeal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  question.text,
                  style: AppFonts.inputText.copyWith(
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16), // Standardized to 16
          // Dynamically build options from the question model
          ...List.generate(question.options.length, (oIndex) {
            String label = String.fromCharCode(65 + oIndex); // A, B, C...
            return _buildOption(
              index,
              oIndex,
              label,
              question.options[oIndex],
              answers,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildOption(
    int qIndex,
    int oIndex,
    String label,
    String text,
    Map<int, int?> answers,
  ) {
    bool isSelected = answers[qIndex] == oIndex;

    return GestureDetector(
      onTap: () => _controller.setAnswer(qIndex, oIndex),
      child: Container(
        margin: const EdgeInsets.only(
          bottom: 8,
        ), // Tightened to 8 as per rhythm
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentTeal.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.accentTeal.withValues(alpha: 0.4)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 26, // Standardized to 26
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.accentTeal : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? AppColors.accentTeal
                      : Colors.white.withValues(alpha: 0.3),
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.black
                        : Colors.white.withValues(alpha: 0.5),
                    fontWeight: FontWeight.bold,
                    fontSize: 11, // Standardized to 11
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: AppFonts.bodyRegular.copyWith(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    bool allAnswered = _controller.isAllAnswered();

    return ValueListenableBuilder<bool>(
      valueListenable: _controller.isSubmitting,
      builder: (context, isSubmitting, child) {
        return Padding(
          padding: const EdgeInsets.only(
            top: 16.0,
            bottom: 64.0,
          ), // Added more top breathing room
          child: CoreButton(
            text: 'SUBMIT ASSESSMENT',
            height: 56, // Original value
            isLoading: isSubmitting,
            showGlow: allAnswered,
            letterSpacing: 2, // Original value
            onTap: () async {
              if (!allAnswered) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please answer all 10 questions before submitting.',
                    ),
                  ),
                );
                return;
              }

              int? calculatedZoneId = await _controller.submitBaseline(
                context,
                widget.quizType,
              );
              if (calculatedZoneId != null && mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        RegulationQuizScreen(baselineZoneId: calculatedZoneId),
                  ),
                );
              } else if (calculatedZoneId == null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Failed to save assessment. Please try again.',
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }
}
