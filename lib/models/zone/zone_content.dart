import 'package:flutter/material.dart';

class ZoneContent {
  final int id;
  final String name;
  final String label;
  final String shortLine;
  final String detail;
  final List<String> messages;
  final Color themeColor;

  ZoneContent({
    required this.id,
    required this.name,
    required this.label,
    required this.shortLine,
    required this.detail,
    required this.messages,
    required this.themeColor,
  });

  static List<ZoneContent> zones = [
    ZoneContent(
      id: 1,
      name: 'Engaged',
      label: 'Recovery Zone 1',
      shortLine: 'Engaged and ready',
      detail:
          'Your system is stable and online. This is your best operating range. Protect your rhythm, keep your pace intentional, and stay consistent with what is working.',
      messages: [
        'You are aligned. Protect this rhythm.',
        'Stable and grounded. Keep doing what works.',
        'Strong regulation. Stay intentional.',
        'Calm and online. Maintain your pace.',
      ],
      themeColor: const Color(0xFF21C0BD), // Teal
    ),
    ZoneContent(
      id: 2,
      name: 'Steady',
      label: 'Engagement Zone 2',
      shortLine: 'Engaged and ready',
      detail:
          'Your system is energized and alert but still controlled. This is a preventive window. Small choices now keep you from sliding into strain.',
      messages: [
        'Energy is rising. Stay deliberate.',
        'You are engaged. Keep control of the pace.',
        'Preventive window. Small reset now.',
        'Stay aware. Keep your rhythm steady.',
      ],
      themeColor: const Color(0xFF5CE1E6), // Cyan
    ),
    ZoneContent(
      id: 3,
      name: 'Pressure',
      label: 'Strain rising Zone 3',
      shortLine: 'Engaged and ready',
      detail:
          'Pressure is building. Your system is working harder and needs a downshift. This is the moment to regulate early so it does not turn into reactivity.',
      messages: [
        'Pressure detected. Downshift now.',
        'Your system is working harder. Pause and reset.',
        'Choose one regulation action right now.',
        'Hold steady. Reduce stimulus and breathe.',
      ],
      themeColor: const Color(0xFFFFB347), // Orange
    ),
    ZoneContent(
      id: 4,
      name: 'Escalation',
      label: 'Overloading Zone 4',
      shortLine: 'Do not engage yet',
      detail:
          'Reactivity is rising. Your system is overloaded and protection is the priority. Create space, reduce stimulus, and regulate before you respond or decide anything.',
      messages: [
        'Escalation detected. Step away and regulate.',
        'Overload rising. Do not engage yet.',
        'Create space now. Lower intensity.',
        'Regulate first. Decisions later.',
      ],
      themeColor: const Color(0xFFFF4B2B), // Deep Orange/Red
    ),
    ZoneContent(
      id: 5,
      name: 'Critical',
      label: 'Safety first Zone 5',
      shortLine: 'Pause everything',
      detail:
          'Your system is maxed. Safety and stabilization come first. Reduce stimulus, ground your body, and do the smallest next step until you feel steady again.',
      messages: [
        'Critical state. Stop and breathe.',
        'Overload detected. Remove stimulus now.',
        'Safety first. Stabilize your body.',
        'Pause everything. Small steps only.',
      ],
      themeColor: const Color(0xFFC02121), // Red
    ),
  ];
}
