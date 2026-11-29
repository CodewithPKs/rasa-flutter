part of 'profile_builder_bloc.dart';

sealed class BuilderEvent {
  const BuilderEvent();
}

class BuilderStarted extends BuilderEvent {
  const BuilderStarted();
}

class BuilderStepTo extends BuilderEvent {
  const BuilderStepTo(this.step);
  final int step;
}

class BuilderNameChanged extends BuilderEvent {
  const BuilderNameChanged(this.name);
  final String name;
}

class BuilderDobChanged extends BuilderEvent {
  const BuilderDobChanged(this.dob);
  final DateTime dob;
}

class BuilderGenderChanged extends BuilderEvent {
  const BuilderGenderChanged(this.gender);
  final String gender;
}

class BuilderShowMeChanged extends BuilderEvent {
  const BuilderShowMeChanged(this.showMe);
  final List<String> showMe;
}

class BuilderBioChanged extends BuilderEvent {
  const BuilderBioChanged(this.bio);
  final String bio;
}

class BuilderJobChanged extends BuilderEvent {
  const BuilderJobChanged(this.job);
  final String job;
}

class BuilderVibeToggled extends BuilderEvent {
  const BuilderVibeToggled(this.vibe);
  final String vibe;
}

class BuilderPromptPicked extends BuilderEvent {
  const BuilderPromptPicked(this.question);
  final String question;
}

class BuilderPromptAnswered extends BuilderEvent {
  const BuilderPromptAnswered(this.index, this.answer);
  final int index;
  final String answer;
}

class BuilderPromptRemoved extends BuilderEvent {
  const BuilderPromptRemoved(this.index);
  final int index;
}

class BuilderPhotoAdded extends BuilderEvent {
  const BuilderPhotoAdded({required this.bytes, required this.contentType});
  final List<int> bytes;
  final String contentType;
}

class BuilderPhotoRemoved extends BuilderEvent {
  const BuilderPhotoRemoved(this.index);
  final int index;
}

class BuilderSaveRequested extends BuilderEvent {
  const BuilderSaveRequested();
}
