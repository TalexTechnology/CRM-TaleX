import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../core/error/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/id.dart';
import '../../../pipeline/domain/entities/opportunity.dart';
import '../../../pipeline/domain/entities/pipeline.dart';
import '../../../pipeline/domain/usecases/opportunity_usecases.dart';
import '../../../pipeline/domain/usecases/pipeline_usecases.dart';
import '../../domain/entities/automation.dart';
import '../../domain/entities/automation_run.dart';
import '../../domain/repositories/email_template_preferences.dart';
import '../../domain/services/automation_engine.dart';
import '../../domain/services/template_renderer.dart';
import '../../domain/usecases/automation_usecases.dart';

part 'automations_event.dart';
part 'automations_state.dart';
part 'automations_bloc.g.dart';

/// Lista de reglas, editor de flujo y registro de ejecuciones en vivo.
class AutomationsBloc extends Bloc<AutomationsEvent, AutomationsState> {
  AutomationsBloc({
    required WatchAutomations watchAutomations,
    required WatchAutomationRuns watchRuns,
    required WatchPipelines watchPipelines,
    required WatchOpportunities watchOpportunities,
    required SaveAutomation saveAutomation,
    required ToggleAutomation toggleAutomation,
    required DeleteAutomation deleteAutomation,
    required CancelAutomationRun cancelRun,
    required AutomationEngine engine,
    required this.emailPreferences,
  })  : _watchAutomations = watchAutomations,
        _watchRuns = watchRuns,
        _watchPipelines = watchPipelines,
        _watchOpportunities = watchOpportunities,
        _save = saveAutomation,
        _toggle = toggleAutomation,
        _delete = deleteAutomation,
        _cancel = cancelRun,
        _engine = engine,
        super(const AutomationsLoading()) {
    on<AutomationsStarted>(_onStarted);
    on<AutomationsDataArrived>(_onData);
    on<AutomationSelected>(_onSelected);
    on<AutomationCreated>(_onCreated);
    on<AutomationDraftChanged>(_onDraftChanged);
    on<AutomationDraftDiscarded>(_onDiscarded);
    on<AutomationSaveRequested>(_onSave);
    on<AutomationToggled>(_onToggled);
    on<AutomationDeleteRequested>(_onDelete);
    on<AutomationRunCancelled>(_onCancelRun);
    on<AutomationFastWaitsToggled>(_onFastWaits);
  }

  final WatchAutomations _watchAutomations;
  final WatchAutomationRuns _watchRuns;
  final WatchPipelines _watchPipelines;
  final WatchOpportunities _watchOpportunities;
  final SaveAutomation _save;
  final ToggleAutomation _toggle;
  final DeleteAutomation _delete;
  final CancelAutomationRun _cancel;
  final AutomationEngine _engine;
  final EmailTemplatePreferences emailPreferences;

  bool get previewEmails => _engine.previewEmails;
  String? get emailSenderName => _engine.emailSender?.call()?.name;
  Stream<List<Opportunity>> watchEmailContacts(String pipelineId) => _watchOpportunities(pipelineId);

  final _subs = <StreamSubscription<Object?>>[];
  List<Automation>? _automations;
  List<AutomationRun>? _runs;
  List<Pipeline>? _pipelines;
  int _noticeSeq = 0;

  AutomationNotice _notice(String text, {bool error = false}) =>
      AutomationNotice(id: ++_noticeSeq, text: text, isError: error);

  void _onStarted(AutomationsStarted e, Emitter<AutomationsState> emit) {
    if (_subs.isNotEmpty) return;
    _subs
      ..add(_watchAutomations(const NoParams()).listen((a) {
        _automations = a;
        add(const AutomationsDataArrived());
      }))
      ..add(_watchRuns(const NoParams()).listen((r) {
        _runs = r;
        add(const AutomationsDataArrived());
      }))
      ..add(_watchPipelines(const NoParams()).listen((p) {
        _pipelines = p;
        add(const AutomationsDataArrived());
      }));
  }

  void _onData(AutomationsDataArrived e, Emitter<AutomationsState> emit) {
    final automations = _automations, runs = _runs, pipelines = _pipelines;
    if (automations == null || runs == null || pipelines == null) return;
    final s = state;
    if (s is AutomationsLoaded) {
      final selectedStillThere = automations.any((a) => a.id == s.selectedId) || s.draftIsNew;
      emit(s.copyWith(
        automations: automations,
        runs: runs,
        pipelines: pipelines,
        selectedId: selectedStillThere ? null : () => automations.firstOrNull?.id,
        draft: selectedStillThere ? null : () => automations.firstOrNull,
      ));
    } else {
      emit(AutomationsLoaded(
        automations: automations,
        runs: runs,
        pipelines: pipelines,
        selectedId: automations.firstOrNull?.id,
        draft: automations.firstOrNull,
        fastWaits: _engine.fastWaits,
      ));
    }
  }

  void _onSelected(AutomationSelected e, Emitter<AutomationsState> emit) {
    final s = state;
    if (s is! AutomationsLoaded) return;
    final a = s.automations.where((a) => a.id == e.automationId).firstOrNull;
    emit(s.copyWith(selectedId: () => a?.id, draft: () => a, dirty: false, draftIsNew: false));
  }

  void _onCreated(AutomationCreated e, Emitter<AutomationsState> emit) {
    final s = state;
    if (s is! AutomationsLoaded) return;
    if (s.pipelines.isEmpty) {
      return emit(s.copyWith(
        notice: _notice('Crea un pipeline primero: las reglas se disparan por sus etapas.', error: true),
      ));
    }
    final p = s.pipelines.first;
    final delay = e.testDelayMinutes;
    final stage = p.stages.first;
    final draft = Automation(
      id: newId(),
      name: switch (delay) {
        null => 'Nueva automatización',
        0 => 'Prueba: correo inmediato',
        _ => 'Prueba: correo después de $delay minuto',
      },
      active: false,
      trigger: StageEnteredTrigger(pipelineId: p.id, stageId: stage.id),
      steps: [
        if (delay == null) WaitStep(id: newId(), amount: 10),
        if (delay != null && delay > 0) ...[
          WaitStep(id: newId(), amount: delay),
          ContinueIfInStageStep(id: newId(), stageId: stage.id),
        ],
        if (delay != null)
          SendEmailStep(
            id: newId(),
            subject: 'Prueba del CRM: seguimiento',
            body: defaultEmailBody,
          ),
      ],
    );
    emit(s.copyWith(selectedId: () => draft.id, draft: () => draft, dirty: true, draftIsNew: true));
  }

  void _onDraftChanged(AutomationDraftChanged e, Emitter<AutomationsState> emit) {
    final s = state;
    if (s is AutomationsLoaded) emit(s.copyWith(draft: () => e.draft, dirty: true));
  }

  void _onDiscarded(AutomationDraftDiscarded e, Emitter<AutomationsState> emit) {
    final s = state;
    if (s is! AutomationsLoaded) return;
    final original = s.automations.where((a) => a.id == s.selectedId).firstOrNull ??
        s.automations.firstOrNull;
    emit(s.copyWith(
      selectedId: () => original?.id,
      draft: () => original,
      dirty: false,
      draftIsNew: false,
    ));
  }

  Future<void> _onSave(AutomationSaveRequested e, Emitter<AutomationsState> emit) async {
    final s = state;
    if (s is! AutomationsLoaded || s.draft == null) return;
    final result = await _save(s.draft!);
    final now = state;
    if (now is! AutomationsLoaded) return;
    emit(result.fold(
      (f) => now.copyWith(notice: _notice(f.message, error: true)),
      (a) => now.copyWith(
        draft: () => a,
        dirty: false,
        draftIsNew: false,
        notice: _notice('Automatización guardada'),
      ),
    ));
  }

  Future<void> _onToggled(AutomationToggled e, Emitter<AutomationsState> emit) async {
    final s = state;
    if (s is! AutomationsLoaded) return;
    // Borrador sin guardar: el interruptor solo cambia el borrador.
    if (s.draftIsNew && s.draft?.id == e.automationId) {
      return emit(s.copyWith(draft: () => s.draft!.copyWith(active: !s.draft!.active)));
    }
    final result = await _toggle(e.automationId);
    final now = state;
    if (now is! AutomationsLoaded) return;
    emit(result.fold(
      (f) => now.copyWith(notice: _notice(f.message, error: true)),
      (a) => now.copyWith(
        draft: now.draft?.id == a.id ? () => now.draft!.copyWith(active: a.active) : null,
        notice: _notice(a.active ? '${a.name}: activa' : '${a.name}: en pausa'),
      ),
    ));
  }

  Future<void> _onDelete(AutomationDeleteRequested e, Emitter<AutomationsState> emit) async {
    final s = state;
    if (s is! AutomationsLoaded) return;
    if (s.draftIsNew && s.draft?.id == e.automationId) {
      return add(const AutomationDraftDiscarded());
    }
    final result = await _delete(e.automationId);
    if (result case Err(:final failure)) {
      final now = state;
      if (now is AutomationsLoaded) emit(now.copyWith(notice: _notice(failure.message, error: true)));
    }
  }

  Future<void> _onCancelRun(AutomationRunCancelled e, Emitter<AutomationsState> emit) async {
    await _cancel(e.runId);
  }

  void _onFastWaits(AutomationFastWaitsToggled e, Emitter<AutomationsState> emit) {
    _engine.fastWaits = !_engine.fastWaits;
    final s = state;
    if (s is AutomationsLoaded) emit(s.copyWith(fastWaits: _engine.fastWaits));
  }

  @override
  Future<void> close() async {
    for (final sub in _subs) {
      await sub.cancel();
    }
    return super.close();
  }
}
