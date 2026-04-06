import 'package:flutter/material.dart';
import 'theme.dart';

// ─── Enums ────────────────────────────────────────────────────────────────────
enum EmotionState { calm, happy, neutral, stress, anxiety, pain }

enum UrgencyLevel { low, medium, moderate, high, critical }

enum DeviceStatus { connected, connecting, disconnected, lowBattery }

enum AlertType { distressSpike, emotionTransition, sensorDisconnect, calibrationReminder, lowBattery }

// ─── Models ───────────────────────────────────────────────────────────────────
class Patient {
  final String id;
  final String name;
  final int age;
  final String diagnosis;
  final String initials;
  final String notes;
  final String communicationNotes;
  final Color avatarColor;

  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.diagnosis,
    required this.initials,
    required this.notes,
    required this.communicationNotes,
    required this.avatarColor,
  });
}

class EmotionReading {
  final EmotionState state;
  final double confidence; // 0.0–1.0
  final double intensity;  // 0.0–1.0
  final UrgencyLevel urgency;
  final DateTime timestamp;

  const EmotionReading({
    required this.state,
    required this.confidence,
    required this.intensity,
    required this.urgency,
    required this.timestamp,
  });
}

class SignalData {
  final String name;
  final String unit;
  final double value;
  final List<double> sparkline;
  final bool isNormal;
  final String description;
  final IconData icon;

  const SignalData({
    required this.name,
    required this.unit,
    required this.value,
    required this.sparkline,
    required this.isNormal,
    required this.description,
    required this.icon,
  });
}

class AlertEvent {
  final String title;
  final String description;
  final String message;
  final AlertType type;
  final UrgencyLevel urgency;
  final String patientName;
  final bool isRead;
  final DateTime timestamp;

  const AlertEvent({
    required this.title,
    required this.description,
    required this.message,
    required this.type,
    required this.urgency,
    required this.patientName,
    required this.isRead,
    required this.timestamp,
  });
}

class DeviceInfo {
  final String name;
  final DeviceStatus status;
  final int batteryLevel;
  final DateTime lastSync;
  final double signalQuality; // 0.0–1.0
  final IconData icon;

  const DeviceInfo({
    required this.name,
    required this.status,
    required this.batteryLevel,
    required this.lastSync,
    required this.signalQuality,
    required this.icon,
  });
}

class HistoricalPoint {
  final DateTime time;
  final EmotionState emotion;
  final double intensity;

  const HistoricalPoint({
    required this.time,
    required this.emotion,
    required this.intensity,
  });
}

class CareRecommendation {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final UrgencyLevel urgency;

  const CareRecommendation({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.urgency,
  });
}

// ─── Extension Helpers ────────────────────────────────────────────────────────
extension EmotionStateX on EmotionState {
  String get label {
    switch (this) {
      case EmotionState.calm: return 'Calm';
      case EmotionState.happy: return 'Content';
      case EmotionState.neutral: return 'Neutral';
      case EmotionState.stress: return 'Stressed';
      case EmotionState.anxiety: return 'Anxious';
      case EmotionState.pain: return 'In Pain';
    }
  }

  Color get color {
    switch (this) {
      case EmotionState.calm: return SC.eCalm;
      case EmotionState.happy: return SC.eHappy;
      case EmotionState.neutral: return SC.eNeutral;
      case EmotionState.stress: return SC.eStress;
      case EmotionState.anxiety: return SC.eAnxiety;
      case EmotionState.pain: return SC.ePain;
    }
  }

  String get emoji {
    switch (this) {
      case EmotionState.calm: return '○';
      case EmotionState.happy: return '◎';
      case EmotionState.neutral: return '◑';
      case EmotionState.stress: return '△';
      case EmotionState.anxiety: return '▲';
      case EmotionState.pain: return '●';
    }
  }

  IconData get icon {
    switch (this) {
      case EmotionState.calm: return Icons.spa_outlined;
      case EmotionState.happy: return Icons.sentiment_satisfied_outlined;
      case EmotionState.neutral: return Icons.radio_button_unchecked;
      case EmotionState.stress: return Icons.warning_amber_outlined;
      case EmotionState.anxiety: return Icons.error_outline;
      case EmotionState.pain: return Icons.report_outlined;
    }
  }
}

extension UrgencyX on UrgencyLevel {
  String get label {
    switch (this) {
      case UrgencyLevel.low: return 'Low';
      case UrgencyLevel.medium: return 'Medium';
      case UrgencyLevel.moderate: return 'Moderate';
      case UrgencyLevel.high: return 'High';
      case UrgencyLevel.critical: return 'Critical';
    }
  }

  Color get color {
    switch (this) {
      case UrgencyLevel.low: return SC.success;
      case UrgencyLevel.medium: return SC.warning;
      case UrgencyLevel.moderate: return SC.warning;
      case UrgencyLevel.high: return SC.danger;
      case UrgencyLevel.critical: return const Color(0xFFB91C1C);
    }
  }
}

extension AlertTypeX on AlertType {
  Color get color {
    switch (this) {
      case AlertType.distressSpike: return SC.eAnxiety;
      case AlertType.sensorDisconnect: return SC.warning;
      case AlertType.lowBattery: return SC.eStress;
      case AlertType.calibrationReminder: return SC.info;
      case AlertType.emotionTransition: return SC.violet;
    }
  }

  IconData get icon {
    switch (this) {
      case AlertType.distressSpike: return Icons.monitor_heart_outlined;
      case AlertType.sensorDisconnect: return Icons.sensors_off_outlined;
      case AlertType.lowBattery: return Icons.battery_alert_outlined;
      case AlertType.calibrationReminder: return Icons.tune_outlined;
      case AlertType.emotionTransition: return Icons.swap_horiz_outlined;
    }
  }
}

// ─── Mock Database ────────────────────────────────────────────────────────────
class MockDB {
  static final List<Patient> patients = [
    const Patient(
      id: 'p001',
      name: 'FLEN FOULENI',
      age: 14,
      diagnosis: 'Non-verbal Autism Spectrum',
      initials: 'LH',
      notes:
          'Responds positively to music therapy. Prefers quiet, low-stimulation environments. Comfort objects include a weighted blanket and soft toys.',
      communicationNotes:
          'Uses AAC tablet for basic communication. Sustained eye contact indicates comfort. Hand-flapping may signal excitement or distress — context-dependent.',
      avatarColor: SC.indigo,
    ),
    const Patient(
      id: 'p002',
      name: 'FLEN BEN FOULEN',
      age: 67,
      diagnosis: 'Advanced Alzheimer\'s Disease',
      initials: 'AD',
      notes:
          'Family visits significantly improve observed mood. Evening confusion patterns noted. Familiar music from her culture is calming.',
      communicationNotes:
          'Verbal ability severely limited. Facial expressions and body tension are primary cues. Responds to her name spoken gently.',
      avatarColor: SC.violet,
    ),
    const Patient(
      id: 'p003',
      name: 'FOULENA FOULANIYA',
      age: 28,
      diagnosis: 'Locked-in Syndrome (post-stroke)',
      initials: 'CM',
      notes:
          'Fully cognitively aware. Eye-tracking system assists communication. Shows high frustration when misunderstood.',
      communicationNotes:
          'Two slow blinks = yes. One blink = no. Upward gaze = discomfort. Eye-tracking software configured.',
      avatarColor: SC.cyan,
    ),
  ];

  static int selectedPatientIndex = 0;

  static Patient get currentPatient => patients[selectedPatientIndex];

  static final EmotionReading currentEmotion = EmotionReading(
    state: EmotionState.calm,
    confidence: 0.87,
    intensity: 0.32,
    urgency: UrgencyLevel.low,
    timestamp: DateTime.now(),
  );

  static final List<SignalData> signals = [
    const SignalData(
      name: 'EEG Alpha',
      unit: 'μV',
      value: 12.4,
      sparkline: [9.8, 10.5, 11.2, 11.8, 12.0, 12.4, 12.2, 12.4],
      isNormal: true,
      description: 'Neural activity — alpha band',
      icon: Icons.psychology_outlined,
    ),
    const SignalData(
      name: 'Heart Rate',
      unit: 'bpm',
      value: 72,
      sparkline: [74.0, 73.0, 72.5, 72.0, 71.5, 72.0, 72.5, 72.0],
      isNormal: true,
      description: 'Cardiac rhythm',
      icon: Icons.favorite_border,
    ),
    const SignalData(
      name: 'GSR',
      unit: 'μS',
      value: 4.2,
      sparkline: [3.6, 3.8, 4.0, 4.1, 4.3, 4.2, 4.1, 4.2],
      isNormal: true,
      description: 'Galvanic skin response',
      icon: Icons.fingerprint,
    ),
    const SignalData(
      name: 'Respiration',
      unit: 'brpm',
      value: 16,
      sparkline: [15.0, 16.0, 16.0, 15.5, 16.0, 17.0, 16.5, 16.0],
      isNormal: true,
      description: 'Breathing rate',
      icon: Icons.air,
    ),
    const SignalData(
      name: 'Skin Temp',
      unit: '°C',
      value: 36.7,
      sparkline: [36.5, 36.6, 36.6, 36.7, 36.7, 36.8, 36.7, 36.7],
      isNormal: true,
      description: 'Peripheral temperature',
      icon: Icons.thermostat_outlined,
    ),
    const SignalData(
      name: 'EMG',
      unit: 'mV',
      value: 0.42,
      sparkline: [0.38, 0.40, 0.41, 0.43, 0.42, 0.41, 0.44, 0.42],
      isNormal: true,
      description: 'Facial muscle tension',
      icon: Icons.linear_scale,
    ),
  ];

  static final List<AlertEvent> alerts = [
    AlertEvent(
      title: 'Stress Spike — Resolved',
      description:
          'Brief elevated stress detected for 4 minutes. Patient returned to calm baseline. No intervention required.',
      message: 'Brief elevated stress detected for 4 minutes.',
      type: AlertType.distressSpike,
      urgency: UrgencyLevel.moderate,
      patientName: 'Liam Hassan',
      isRead: true,
      timestamp: DateTime.now().subtract(const Duration(minutes: 23)),
    ),
    AlertEvent(
      title: 'EEG Calibration Recommended',
      description:
          'Baseline drift detected in EEG alpha channel. Recalibration advised within 2 hours for accuracy.',
      message: 'Baseline drift detected in EEG alpha channel.',
      type: AlertType.calibrationReminder,
      urgency: UrgencyLevel.low,
      patientName: 'Liam Hassan',
      isRead: true,
      timestamp:
          DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
    ),
    AlertEvent(
      title: 'Headband Battery Low',
      description: 'SENSE Headband at 18% charge. Please connect to charger when convenient.',
      message: 'SENSE Headband at 18% charge.',
      type: AlertType.lowBattery,
      urgency: UrgencyLevel.medium,
      patientName: 'Liam Hassan',
      isRead: false,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AlertEvent(
      title: 'Unusual Emotional Transition',
      description:
          'Rapid calm → anxiety transition detected. Duration: 7 minutes. Stabilized without intervention.',
      message: 'Rapid calm → anxiety transition detected.',
      type: AlertType.emotionTransition,
      urgency: UrgencyLevel.high,
      patientName: 'FLEN FOULENI',
      isRead: false,
      timestamp:
          DateTime.now().subtract(const Duration(hours: 4, minutes: 30)),
    ),
    AlertEvent(
      title: 'Sensor Quality Restored',
      description: 'EEG electrode contact improved. Signal quality back to 93%.',
      message: 'EEG electrode contact improved.',
      type: AlertType.sensorDisconnect,
      urgency: UrgencyLevel.critical,
      patientName: 'FLEN FOULENI',
      isRead: true,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  static final List<DeviceInfo> devices = [
    DeviceInfo(
      name: 'SENSE Headband',
      status: DeviceStatus.connected,
      batteryLevel: 18,
      lastSync: DateTime.now().subtract(const Duration(seconds: 8)),
      signalQuality: 0.93,
      icon: Icons.headset_mic_outlined,
    ),
    DeviceInfo(
      name: 'SENSE Bracelet',
      status: DeviceStatus.connected,
      batteryLevel: 72,
      lastSync: DateTime.now().subtract(const Duration(seconds: 8)),
      signalQuality: 0.96,
      icon: Icons.watch_outlined,
    ),
  ];

  static List<HistoricalPoint> get history24h => List.generate(48, (i) {
        final emotions = [
          EmotionState.calm,
          EmotionState.calm,
          EmotionState.neutral,
          EmotionState.calm,
          EmotionState.stress,
          EmotionState.calm,
          EmotionState.neutral,
          EmotionState.calm,
          EmotionState.calm,
          EmotionState.happy,
          EmotionState.calm,
          EmotionState.anxiety,
        ];
        return HistoricalPoint(
          time: DateTime.now().subtract(Duration(minutes: (47 - i) * 30)),
          emotion: emotions[i % emotions.length],
          intensity: 0.15 + (i % 7) * 0.1,
        );
      });

  static final List<CareRecommendation> recommendations = [
    const CareRecommendation(
      title: 'Continue Monitoring',
      description: 'Patient is calm. Maintain current environment. No intervention needed.',
      icon: Icons.remove_red_eye_outlined,
      color: SC.eCalm,
      urgency: UrgencyLevel.low,
    ),
    const CareRecommendation(
      title: 'Soft Check-in',
      description: 'Approach gently and make brief eye contact to signal presence.',
      icon: Icons.people_outline,
      color: SC.blue,
      urgency: UrgencyLevel.low,
    ),
    const CareRecommendation(
      title: 'Maintain Quiet Environment',
      description: 'GSR slightly elevated. Reduce auditory and visual stimulation.',
      icon: Icons.hearing_outlined,
      color: SC.violet,
      urgency: UrgencyLevel.low,
    ),
  ];
}
