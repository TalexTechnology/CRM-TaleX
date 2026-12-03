part of 'automations_bloc.dart';

@blocUnion
sealed class AutomationsState extends Equatable {
  const AutomationsState();

  @override
  List<Object?> get props => [];
}

class AutomationsLoading extends AutomationsState {
  const AutomationsLoading();
}

class AutomationsFailure extends AutomationsState {
  const AutomationsFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class AutomationNotice extends Equatable {
  const AutomationNotice({required this.id, required this.text, this.isError = false});
  final int id;
  final String text;
  final bool isError;

  @override
  List<Object?> get props => [id, text, isError];
}

class AutomationsLoaded extends AutomationsState {
  const AutomationsLoaded({
    required this.automations,
    required this.runs,
    required this.pipelines,
    required this.fastWaits,
    this.selectedId,
    this.draft,
    this.dirty = false,
    this.draftIsNew = false,
    this.notice,
  });

  final List<Automation> automations;
  final List<AutomationRun> runs;
  final List<Pipeline> pipelines;
  final bool fastWaits;
  final String? selectedId;

  /// Copia editable de la regla seleccionada.
  final Automation? draft;
  final bool dirty;
  final bool draftIsNew;
  final AutomationNotice? notice;

  Pipeline? pipelineOf(Automation a) =>
      pipelines.where((p) => p.id == a.trigger.pipelineId).firstOrNull;

  List<AutomationRun> runsOf(String automationId) =>
      runs.where((r) => r.automationId == automationId).toList();

  int liveRunsOf(String automationId) =>
      runs.where((r) => r.automationId == automationId && r.status.isLive).length;

  AutomationsLoaded copyWith({
    List<Automation>? automations,
    List<AutomationRun>? runs,
    List<Pipeline>? pipelines,
    bool? fastWaits,
    String? Function()? selectedId,
    Automation? Function()? draft,
    bool? dirty,
    bool? draftIsNew,
    AutomationNotice? notice,
  }) =>
      AutomationsLoaded(
        automations: automations ?? this.automations,
        runs: runs ?? this.runs,
        pipelines: pipelines ?? this.pipelines,
        fastWaits: fastWaits ?? this.fastWaits,
        selectedId: selectedId != null ? selectedId() : this.selectedId,
        draft: draft != null ? draft() : this.draft,
        dirty: dirty ?? this.dirty,
        draftIsNew: draftIsNew ?? this.draftIsNew,
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props => [
        automations, runs, pipelines, fastWaits, selectedId, draft, dirty, draftIsNew, notice,
      ];
}
