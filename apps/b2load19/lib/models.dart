import 'package:flutter/material.dart';

/// The kinds of routine care a pet can need.
enum CareTask { feed, walk, groom, medication, vet }

extension CareTaskInfo on CareTask {
  String get label => switch (this) {
        CareTask.feed => 'Feed',
        CareTask.walk => 'Walk',
        CareTask.groom => 'Groom',
        CareTask.medication => 'Medication',
        CareTask.vet => 'Vet visit',
      };

  IconData get icon => switch (this) {
        CareTask.feed => Icons.restaurant,
        CareTask.walk => Icons.directions_walk,
        CareTask.groom => Icons.bathtub,
        CareTask.medication => Icons.medication,
        CareTask.vet => Icons.local_hospital,
      };
}

/// A single care reminder for one pet.
@immutable
class PetReminder {
  const PetReminder({
    required this.id,
    required this.petName,
    required this.task,
    required this.time,
    this.done = false,
  });

  final int id;
  final String petName;
  final CareTask task;
  final TimeOfDay time;
  final bool done;

  int get minutesOfDay => time.hour * 60 + time.minute;

  PetReminder toggleDone() => PetReminder(
        id: id,
        petName: petName,
        task: task,
        time: time,
        done: !done,
      );
}
