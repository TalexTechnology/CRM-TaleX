part of 'automations_bloc.dart';

sealed class AutomationsEvent extends Equatable {
  const AutomationsEvent();

  @override
  List<Object?> get props => [];
}

class AutomationsStarted extends AutomationsEvent {
  const AutomationsStarted();
}

class AutomationsDataArrived extends AutomationsEvent {
  const AutomationsDataArrived();

  // Cada llegada es un evento distinto.
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class AutomationSelected extends AutomationsEvent {
  const AutomationSelected(this.automationId);
  final String automationId;

  @override
  List<Object?> get props => [automationId];
}

class AutomationCreated extends AutomationsEvent {
  const AutomationCreated({this.testDelayMinutes});

  final int? testDelayMinutes;

  @override
  List<Object?> get props => [testDelayMinutes];
}

class AutomationDraftChanged extends AutomationsEvent {
  const AutomationDraftChanged(this.draft);
  final Automation draft;

  @override
  List<Object?> get props => [draft];
}

class AutomationDraftDiscarded extends AutomationsEvent {
  const AutomationDraftDiscarded();
}

class AutomationSaveRequested extends AutomationsEvent {
  const AutomationSaveRequested();
}

class AutomationToggled extends AutomationsEvent {
  const AutomationToggled(this.automationId);
  final String automationId;

  @override
  List<Object?> get props => [automationId];
}

class AutomationDeleteRequested extends AutomationsEvent {
  const AutomationDeleteRequested(this.automationId);
  final String automationId;

  @override
  List<Object?> get props => [automationId];
}

class AutomationRunCancelled extends AutomationsEvent {
  const AutomationRunCancelled(this.runId);
  final String runId;

  @override
  List<Object?> get props => [runId];
}

class AutomationFastWaitsToggled extends AutomationsEvent {
  const AutomationFastWaitsToggled();
}
