import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/assessment/question_model.dart';

class QuizController {
  final ValueNotifier<String> selectedAgeGroup = ValueNotifier<String>('7-10');
  final ValueNotifier<Map<int, int?>> answers = ValueNotifier<Map<int, int?>>(
    {},
  );

  final List<Question> _allQuestions = [
    // Kids 7 to 10 Questions
    Question(
      text: "If I feel nervous at school, I usually",
      ageGroup: "Kids",
      options: [
        "tell a teacher or trusted adult",
        "worry a lot and keep thinking about it",
        "pretend I am fine and do not tell anyone",
      ],
    ),
    Question(
      text: "If a friend does not play with me one day, I usually",
      ageGroup: "Kids",
      options: [
        "ask what is going on and play with someone else too",
        "think they do not like me and feel upset",
        "ignore them and act like I do not care",
      ],
    ),
    Question(
      text: "When I make a mistake, I usually",
      ageGroup: "Kids",
      options: [
        "try again and ask for help if I need it",
        "feel bad and think I messed up everything",
        "stop trying and do something else",
      ],
    ),
    Question(
      text: "If I have a problem at home, I usually",
      ageGroup: "Kids",
      options: [
        "talk to my parent or caregiver",
        "feel scared it will not get better",
        "stay quiet and keep it to myself",
      ],
    ),
    Question(
      text: "When someone is mad at me, I usually",
      ageGroup: "Kids",
      options: [
        "listen and try to fix it",
        "feel panicky and say sorry a lot",
        "walk away and do not talk",
      ],
    ),
    Question(
      text: "If plans change, I usually",
      ageGroup: "Kids",
      options: [
        "adjust and find another good option",
        "get worried and ask many questions",
        "shut down and do not want to do anything",
      ],
    ),
    Question(
      text: "If I feel overwhelmed, I usually",
      ageGroup: "Kids",
      options: [
        "take a breath and ask for a break",
        "get upset quickly and feel stuck",
        "go to my room and avoid everyone",
      ],
    ),
    Question(
      text: "When I need comfort, I usually",
      ageGroup: "Kids",
      options: [
        "ask for a hug or support",
        "ask over and over if everything is ok",
        "say I do not need anything",
      ],
    ),
    Question(
      text: "If I do not understand homework, I usually",
      ageGroup: "Kids",
      options: [
        "ask for help",
        "feel stressed and think I am not smart",
        "avoid it and hope it goes away",
      ],
    ),
    Question(
      text: "If someone says something mean, I usually",
      ageGroup: "Kids",
      options: [
        "tell an adult and use my words",
        "feel hurt for a long time and replay it",
        "act like it does not matter and pull away",
      ],
    ),

    // Youth 11 to 14 Questions
    Question(
      text: "When I feel left out, I usually",
      ageGroup: "Youth",
      options: [
        "check in with someone and stay calm",
        "assume I am not wanted and feel anxious",
        "detach and decide I do not need them",
      ],
    ),
    Question(
      text: "If a friend takes long to reply, I usually",
      ageGroup: "Youth",
      options: [
        "give it time and stay steady",
        "worry something is wrong and overthink",
        "stop texting and pull back",
      ],
    ),
    Question(
      text: "When I am stressed, I usually",
      ageGroup: "Youth",
      options: [
        "take a break and do one helpful action",
        "feel overwhelmed and cannot focus",
        "avoid it and distract myself",
      ],
    ),
    Question(
      text: "When someone gives me feedback, I usually",
      ageGroup: "Youth",
      options: [
        "listen and use what helps",
        "take it personally and feel bad",
        "act like it does not care and shut down",
      ],
    ),
    Question(
      text: "If I have conflict with someone close, I usually",
      ageGroup: "Youth",
      options: [
        "talk it out and repair",
        "feel panicky and need reassurance",
        "go quiet and create distance",
      ],
    ),
    Question(
      text: "When I feel pressure to perform, I usually",
      ageGroup: "Youth",
      options: [
        "focus on what I can control",
        "worry I will fail and spiral",
        "procrastinate and avoid the pressure",
      ],
    ),
    Question(
      text: "If I feel misunderstood, I usually",
      ageGroup: "Youth",
      options: [
        "explain calmly and ask questions",
        "feel upset and try to prove my point",
        "stop sharing and keep things to myself",
      ],
    ),
    Question(
      text: "If a plan changes last minute, I usually",
      ageGroup: "Youth",
      options: [
        "adapt and choose the next best move",
        "get anxious and need lots of detail",
        "decide not to go and disengage",
      ],
    ),
    Question(
      text: "When I feel emotional, I usually",
      ageGroup: "Youth",
      options: [
        "name it and regulate",
        "feel it strongly and get stuck in it",
        "numb it out and act fine",
      ],
    ),
    Question(
      text: "When someone is important to me, I usually",
      ageGroup: "Youth",
      options: [
        "show up consistently and keep balance",
        "worry they will leave and hold on tight",
        "keep distance so I do not feel vulnerable",
      ],
    ),

    // Teens 15 to 17 Questions
    Question(
      text: "If I feel tension in a relationship, I usually",
      ageGroup: "Teens",
      options: [
        "address it directly and calmly",
        "feel anxious and seek reassurance",
        "withdraw and avoid the conversation",
      ],
    ),
    Question(
      text: "When someone I care about is inconsistent, I usually",
      ageGroup: "Teens",
      options: [
        "notice it and set a clear boundary",
        "feel unsettled and try harder",
        "detach and stop investing",
      ],
    ),
    Question(
      text: "When I am overwhelmed, I usually",
      ageGroup: "Teens",
      options: [
        "regulate and prioritize one task",
        "feel flooded and react fast",
        "shut down and escape",
      ],
    ),
    Question(
      text: "If I feel criticized, I usually",
      ageGroup: "Teens",
      options: [
        "listen, reflect, respond with clarity",
        "feel hurt and overexplain myself",
        "get cold and create distance",
      ],
    ),
    Question(
      text: "In conflict, I usually",
      ageGroup: "Teens",
      options: [
        "aim for repair and resolution",
        "fear losing them and overrespond",
        "avoid conflict and disappear",
      ],
    ),
    Question(
      text: "When I do not know where I stand with someone, I usually",
      ageGroup: "Teens",
      options: [
        "ask a straightforward question",
        "ruminate and read into everything",
        "act like I do not care and pull away",
      ],
    ),
    Question(
      text: "When I feel jealousy, I usually",
      ageGroup: "Teens",
      options: [
        "check the facts and regulate",
        "get anxious and need reassurance",
        "detach and act indifferent",
      ],
    ),
    Question(
      text: "When someone disappoints me, I usually",
      ageGroup: "Teens",
      options: [
        "communicate and adjust expectations",
        "feel deeply unsettled and clingy",
        "cut them off emotionally",
      ],
    ),
    Question(
      text: "When I feel close to someone, I usually",
      ageGroup: "Teens",
      options: [
        "enjoy it and stay grounded",
        "worry it will change and need proof",
        "get uncomfortable and create space",
      ],
    ),
    Question(
      text: "When things are going well, I usually",
      ageGroup: "Teens",
      options: [
        "keep consistent habits and balance",
        "wait for something bad to happen",
        "stay guarded and do not fully relax",
      ],
    ),

    // Adult Questions
    Question(
      text: "When I experience stress, I usually",
      ageGroup: "Adult",
      options: [
        "regulate first, then respond",
        "feel flooded and seek reassurance fast",
        "detach and handle it alone",
      ],
    ),
    Question(
      text: "If communication slows with someone close, I usually",
      ageGroup: "Adult",
      options: [
        "ask directly and stay composed",
        "assume something is wrong and spiral",
        "pull back and stop initiating",
      ],
    ),
    Question(
      text: "When conflict happens, I usually",
      ageGroup: "Adult",
      options: [
        "stay present and work toward repair",
        "feel afraid of disconnection and escalate",
        "withdraw and avoid resolution",
      ],
    ),
    Question(
      text: "When I feel misunderstood, I usually",
      ageGroup: "Adult",
      options: [
        "clarify calmly and check alignment",
        "overexplain and seek validation",
        "shut down and become distant",
      ],
    ),
    Question(
      text: "When I need support, I usually",
      ageGroup: "Adult",
      options: [
        "ask clearly and receive it well",
        "need repeated reassurance",
        "avoid asking and minimize my needs",
      ],
    ),
    Question(
      text: "If someone disappoints me, I usually",
      ageGroup: "Adult",
      options: [
        "address it and adjust boundaries",
        "take it hard and replay it",
        "detach and reduce closeness",
      ],
    ),
    Question(
      text: "When I feel uncertain, I usually",
      ageGroup: "Adult",
      options: [
        "focus on what I control and stay steady",
        "overthink and seek certainty",
        "disengage and distract myself",
      ],
    ),
    Question(
      text: "In a close connection, I usually",
      ageGroup: "Adult",
      options: [
        "value intimacy and autonomy together",
        "fear loss and hold on tight",
        "fear closeness and keep distance",
      ],
    ),
    Question(
      text: "When I am emotionally activated, I usually",
      ageGroup: "Adult",
      options: [
        "pause, breathe, then choose my response",
        "react quickly and later regret it",
        "go cold and avoid feeling it",
      ],
    ),
    Question(
      text: "When things are stable, I usually",
      ageGroup: "Adult",
      options: [
        "stay consistent and protect the peace",
        "look for signs of change and worry",
        "keep my guard up and stay independent",
      ],
    ),
  ];

  List<Question> get filteredQuestions {
    return _allQuestions
        .where((q) => q.ageGroup == selectedAgeGroup.value)
        .toList();
  }

  void setAgeGroup(String age) {
    selectedAgeGroup.value = age;
    answers.value = {};
  }

  final ValueNotifier<bool> isSubmitting = ValueNotifier<bool>(false);

  void setAnswer(int questionIndex, int answerIndex) {
    final currentAnswers = Map<int, int?>.from(answers.value);
    currentAnswers[questionIndex] = answerIndex;
    answers.value = currentAnswers;
  }

  // Section 4.2: baselineResponses submission + Section 4.1 Field Calculation (REAL UPDATES)
  Future<int?> submitBaseline(BuildContext context, String quizType) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return null;

    isSubmitting.value = true;
    try {
      // 1. Prepare answers map & Calculate Counts
      final Map<String, dynamic> formattedAnswers = {};
      int secureCount = 0;
      int anxiousCount = 0;
      int avoidantCount = 0;

      final filteredList = filteredQuestions;
      for (int i = 0; i < filteredList.length; i++) {
        int? answerIndex = answers.value[i];
        formattedAnswers['q${i + 1}'] = answerIndex;

        // A=0 (Secure), B=1 (Anxious), C=2 (Avoidant)
        if (answerIndex == 0) secureCount++;
        if (answerIndex == 1) anxiousCount++;
        if (answerIndex == 2) avoidantCount++;
      }

      // Calculations for 4.1 fields (V3 Locked Model)
      double securePercent = secureCount / filteredList.length;
      double anxiousPercent = anxiousCount / filteredList.length;
      double avoidantPercent = avoidantCount / filteredList.length;

      // Softened baseline BSS formula (secure% - 0.4*anxious% - 0.4*avoidant%)
      double bssRaw =
          securePercent - (0.4 * anxiousPercent) - (0.4 * avoidantPercent);
      double baselineBSS = bssRaw.clamp(0.0, 1.0);

      // Balanced baseline zone mapping
      int baselineZoneId;
      if (baselineBSS >= 0.80) {
        baselineZoneId = 1;
      } else if (baselineBSS >= 0.60) {
        baselineZoneId = 2;
      } else if (baselineBSS >= 0.40) {
        baselineZoneId = 3;
      } else if (baselineBSS >= 0.20) {
        baselineZoneId = 4;
      } else {
        baselineZoneId = 5;
      }

      // Calculate which message to show (Index 0-3) based on BSS
      int selectedMessageIndex = 0;
      if (baselineBSS >= 0.75) {
        selectedMessageIndex = 0;
      } else if (baselineBSS >= 0.50) {
        selectedMessageIndex = 1;
      } else if (baselineBSS >= 0.25) {
        selectedMessageIndex = 2;
      } else {
        selectedMessageIndex = 3;
      }

      // RetakeEligibleAt = now + 90 days (saved directly to Firestore)
      final retakeEligibleAt = Timestamp.fromDate(
        DateTime.now().add(const Duration(days: 90)),
      );

      // 2. Save to baselineResponses collection (Section 4.2)
      await FirebaseFirestore.instance.collection('baselineResponses').add({
        'uid': currentUser.uid,
        'quizType': quizType,
        'answers': formattedAnswers,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 3. Update User Document (Section 4.1 fields) - REAL UPDATE NOW
      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .update({
            'baselineCompleted': true,
            'baselineCompletedAt': FieldValue.serverTimestamp(),
            'ageGroup': quizType,
            'baselineQuizType': quizType,
            'baselineZoneId': baselineZoneId,
            'baselineBSS': baselineBSS,
            'retakeEligibleAt': retakeEligibleAt,
            'currentZoneId': baselineZoneId,
            'selectedMessageIndex': selectedMessageIndex,
            'secureCount': secureCount,
            'anxiousCount': anxiousCount,
            'avoidantCount': avoidantCount,
            'securePercent': securePercent,
            'anxiousPercent': anxiousPercent,
            'avoidantPercent': avoidantPercent,
          });

      // 4. Log zone event to zoneEvents collection
      await FirebaseFirestore.instance.collection('zoneEvents').add({
        'uid': currentUser.uid,
        'zoneId': baselineZoneId,
        'bss': baselineBSS,
        'source': 'baseline', // baseline quiz se aaya
        'quizType': quizType,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return baselineZoneId;
    } catch (e) {
      debugPrint("❌ Baseline Submission Error: $e");
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  bool isAllAnswered() {
    return answers.value.length == filteredQuestions.length &&
        !answers.value.values.contains(null);
  }
}
