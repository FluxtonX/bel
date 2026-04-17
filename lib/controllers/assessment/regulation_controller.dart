import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/assessment/question_model.dart';

class RegulationController {
  final ValueNotifier<Map<int, int?>> answers = ValueNotifier<Map<int, int?>>(
    {},
  );

  final List<Question> questions = [
    Question(
      text: "When my body feels overloaded, the fastest way I settle is by",
      ageGroup: "Regulation",
      options: [
        "slowing my breathing deliberately",
        "moving my body, walking or stretching",
        "grounding through touch, pressure, or texture",
        "using water, temperature, or washing my face",
        "focusing on a simple task or mental structure",
        "being near or speaking with someone steady",
      ],
    ),
    Question(
      text: "When I feel tense, my system responds best to",
      ageGroup: "Regulation",
      options: [
        "paced breathing or long exhale",
        "physical motion that releases energy",
        "holding something solid or applying pressure",
        "cool water or temperature change",
        "organizing or planning something small",
        "reassurance or presence from a trusted person",
      ],
    ),
    Question(
      text: "If I am spiraling mentally, what resets me most reliably",
      ageGroup: "Regulation",
      options: [
        "slowing and controlling my breath",
        "changing physical location and walking",
        "grounding through sensation like cold or pressure",
        "stepping into water or changing temperature",
        "writing down one clear next step",
        "hearing a calm voice or connecting with someone",
      ],
    ),
    Question(
      text: "After conflict or stress, I regulate fastest when I",
      ageGroup: "Regulation",
      options: [
        "breathe slowly and lengthen my exhale",
        "move my body to discharge tension",
        "use sensory grounding like touch or texture",
        "use water or temperature to reset",
        "focus on structure and mental clarity",
        "talk briefly with someone steady",
      ],
    ),
    Question(
      text: "When I am returning to balance, it is usually because I",
      ageGroup: "Regulation",
      options: [
        "stabilized my breathing",
        "released tension through movement",
        "grounded through sensory input",
        "shifted my body temperature",
        "simplified my thinking and focused",
        "connected safely with someone",
      ],
    ),
  ];

  final ValueNotifier<bool> isSubmitting = ValueNotifier<bool>(false);

  void setAnswer(int questionIndex, int answerIndex) {
    final currentAnswers = Map<int, int?>.from(answers.value);
    currentAnswers[questionIndex] = answerIndex;
    answers.value = currentAnswers;
  }

  // Section 4.2: regulationResponses submission
  Future<bool> submitRegulation(BuildContext context) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return false;

    isSubmitting.value = true;
    try {
      // 1. Prepare answers map (q11 to q15)
      final Map<String, dynamic> formattedAnswers = {};
      for (int i = 0; i < questions.length; i++) {
        formattedAnswers['q${i + 11}'] = answers.value[i];
      }

      // 2. Save to regulationResponses collection
      await FirebaseFirestore.instance.collection('regulationResponses').add({
        'uid': currentUser.uid,
        'answers': formattedAnswers,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Update User Document (Section 4.1 Primary Channel)
      String primaryChannel = getDominantChannel();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
            'primaryRegChannel': primaryChannel,
            // We'll set a default for secondary for now or calculate if needed
            'secondaryRegChannel': 'Structure',
          });

      return true;
    } catch (e) {
      debugPrint("❌ Regulation Submission Error: $e");
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  String getDominantChannel() {
    final Map<int, int> counts = {};
    for (var val in answers.value.values) {
      if (val != null) {
        counts[val] = (counts[val] ?? 0) + 1;
      }
    }

    int winnerIdx = 0;
    int maxCount = -1;
    counts.forEach((idx, count) {
      if (count > maxCount) {
        maxCount = count;
        winnerIdx = idx;
      }
    });

    final List<String> channels = [
      "Breathing",
      "Movement",
      "Touch & Pressure",
      "Temperature",
      "Mental Structure",
      "Connection",
    ];

    return channels[winnerIdx];
  }

  bool isAllAnswered() {
    return answers.value.length == questions.length &&
        !answers.value.values.contains(null);
  }
}
