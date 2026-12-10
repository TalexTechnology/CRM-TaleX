import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:talex_bloc_annotations/talex_bloc_annotations.dart';

import '../../../../../core/utils/formatters.dart';

import '../../../../../core/error/result.dart';
import '../../../../../core/usecase/usecase.dart';
import '../../../../currency/domain/entities/money.dart';
import '../../../../currency/domain/usecases/exchange_rate_usecases.dart';
import '../../../domain/entities/call_stage.dart';
import '../../../domain/entities/opportunity.dart';
import '../../../domain/entities/pipeline.dart';
import '../../../domain/entities/stage.dart';
import '../../../domain/usecases/opportunity_usecases.dart';
import '../../../domain/usecases/pipeline_usecases.dart';

part 'board_event.dart';
part 'board_state.dart';
part 'board_bloc.g.dart';

/// Tablero kanban de oportunidades de un pipeline.
class BoardBloc extends Bloc<BoardEvent, BoardState> {
  BoardBloc({
    required WatchPipelines watchPipelines,
    required WatchOpportunities watchOpportunities,
    required CreateOpportunity createOpportunity,
    required UpdateOpportunity updateOpportunity,
    required MoveOpportunity moveOpportunity,
    required DeleteOpportunity deleteOpportunity,
    required WatchExchangeRate watchExchangeRate,
    required SetExchangeRate setExchangeRate,
    required AssignOpportunity assignOpportunity,
  })  : _assign = assignOpportunity,
        _watchRate = watchExchangeRate,
        _setRate = setExchangeRate,
        _watchPipelines = watchPipelines,
        _watchOpportunities = watchOpportunities,
        _create = createOpportunity,
        _update = updateOpportunity,
        _move = moveOpportunity,
        _delete = deleteOpportunity,
        super(const BoardLoading()) {
    on<BoardStarted>(_onStarted);
    on<BoardPipelinesArrived>(_onPipelinesArrived);
    on<BoardOpportunitiesArrived>(_onOpportunitiesArrived);
    on<BoardPipelineSelected>(_onPipelineSelected);
    on<BoardSearchChanged>(_onSearchChanged);
    on<BoardOpportunitySelected>(_onSelected);
    on<BoardOpportunityMoved>(_onMoved);
    on<BoardOpportunityCreated>(_onCreated);
    on<BoardOpportunitySaved>(_onSaved);
    on<BoardOpportunityDeleted>(_onDeleted);
    on<BoardExchangeRateArrived>(_onRateArrived);
    on<BoardCurrencyChanged>(_onCurrencyChanged);
    on<BoardExchangeRateSubmitted>(_onRateSubmitted);
    on<BoardOwnerFilterChanged>(_onOwnerFilter);
    on<BoardOpportunityAssigned>(_onAssigned);
  }

  final AssignOpportunity _assign;
  OwnerFilter _ownerFilter = const OwnerFilter.all();

  final WatchExchangeRate _watchRate;
  final SetExchangeRate _setRate;
  StreamSubscription<ExchangeRate>? _rateSub;

  // Se recuerdan aunque el tablero se recargue o quede vacío.
  ExchangeRate? _rate;
  Currency _display = Currency.usd;

  final WatchPipelines _watchPipelines;
  final WatchOpportunities _watchOpportunities;
  final CreateOpportunity _create;
  final UpdateOpportunity _update;
  final MoveOpportunity _move;
  final DeleteOpportunity _delete;

  StreamSubscription<List<Pipeline>>? _pipelinesSub;
  StreamSubscription<List<Opportunity>>? _oppsSub;
  int _noticeSeq = 0;

  BoardNotice _notice(String text, {bool error = false}) =>
      BoardNotice(id: ++_noticeSeq, text: text, isError: error);

  void _onStarted(BoardStarted event, Emitter<BoardState> emit) {
    _rateSub ??= _watchRate(const NoParams()).listen((r) => add(BoardExchangeRateArrived(r)));
    _pipelinesSub ??= _watchPipelines(const NoParams()).listen(
      (p) => add(BoardPipelinesArrived(p)),
      onError: (Object e) => add(BoardPipelinesArrived(const [], error: '$e')),
    );
  }

  void _onPipelinesArrived(BoardPipelinesArrived event, Emitter<BoardState> emit) {
    if (event.error != null) return emit(BoardFailure(event.error!));
    final pipelines = event.pipelines;
    if (pipelines.isEmpty) {
      _oppsSub?.cancel();
      _oppsSub = null;
      return emit(const BoardEmpty());
    }

    final current = state;
    final keepId = current is BoardLoaded &&
            pipelines.any((p) => p.id == current.pipelineId)
        ? current.pipelineId
        : pipelines.first.id;

    if (current is BoardLoaded && current.pipelineId == keepId) {
      emit(current.copyWith(pipelines: pipelines));
    } else {
      _listenOpportunities(keepId);
      emit(BoardLoaded(
        pipelines: pipelines,
        pipelineId: keepId,
        opportunities: const [],
        displayCurrency: _display,
        rate: _rate,
        ownerFilter: _ownerFilter,
      ));
    }
  }

  void _listenOpportunities(String pipelineId) {
    _oppsSub?.cancel();
    _oppsSub = _watchOpportunities(pipelineId)
        .listen((o) => add(BoardOpportunitiesArrived(pipelineId, o)));
  }

  void _onOpportunitiesArrived(BoardOpportunitiesArrived event, Emitter<BoardState> emit) {
    final s = state;
    if (s is! BoardLoaded || s.pipelineId != event.pipelineId) return;
    emit(s.copyWith(opportunities: event.opportunities));
  }

  void _onPipelineSelected(BoardPipelineSelected event, Emitter<BoardState> emit) {
    final s = state;
    if (s is! BoardLoaded || s.pipelineId == event.pipelineId) return;
    _listenOpportunities(event.pipelineId);
    emit(s.copyWith(pipelineId: event.pipelineId, opportunities: const [], selectedId: () => null));
  }

  void _onSearchChanged(BoardSearchChanged event, Emitter<BoardState> emit) {
    final s = state;
    if (s is BoardLoaded) emit(s.copyWith(query: event.query));
  }

  void _onSelected(BoardOpportunitySelected event, Emitter<BoardState> emit) {
    final s = state;
    if (s is BoardLoaded) emit(s.copyWith(selectedId: () => event.opportunityId));
  }

  Future<void> _onMoved(BoardOpportunityMoved event, Emitter<BoardState> emit) async {
    final s = state;
    if (s is! BoardLoaded) return;
    // Optimista: la tarjeta cambia de columna ya; el stream confirma.
    emit(s.copyWith(opportunities: [
      for (final o in s.opportunities)
        o.id == event.opportunityId ? o.copyWith(stageId: event.toStageId) : o,
    ]));
    final result = await _move(MoveOpportunityParams(
      opportunityId: event.opportunityId,
      toStageId: event.toStageId,
    ));
    if (result case Err(:final failure)) {
      final now = state;
      if (now is BoardLoaded) {
        emit(now.copyWith(opportunities: s.opportunities, notice: _notice(failure.message, error: true)));
      }
    }
  }

  Future<void> _onCreated(BoardOpportunityCreated event, Emitter<BoardState> emit) async {
    final result = await _create(event.params);
    final s = state;
    if (s is! BoardLoaded) return;
    emit(result.fold(
      (f) => s.copyWith(notice: _notice(f.message, error: true)),
      (o) => s.copyWith(notice: _notice('Oportunidad creada: ${o.contact.name}')),
    ));
  }

  Future<void> _onSaved(BoardOpportunitySaved event, Emitter<BoardState> emit) async {
    final s = state;
    if (s is! BoardLoaded) return;
    final draft = event.opportunity;
    if (draft.pipelineId != s.pipelineId) return;
    final before = s.opportunities.where((o) => o.id == draft.id).firstOrNull;
    final scheduled = CallStage.scheduled.inPipeline(s.pipeline);
    final previousStage = s.pipeline.stageById(before?.stageId ?? '');
    final appointment = draft.scheduledAt;
    final oldAppointment = before?.scheduledAt;
    final scheduling = appointment != null &&
        (oldAppointment == null || !appointment.isAtSameMomentAs(oldAppointment)) &&
        draft.stageId == before?.stageId &&
        (previousStage?.kind == StageKind.open || previousStage?.kind == StageKind.risk);
    final nextStageId = scheduling ? scheduled?.id ?? draft.stageId : draft.stageId;

    // Datos primero (con la etapa vieja), luego el cambio de etapa vía
    // MoveOpportunity para que dispare las reglas.
    final data = before == null ? draft : draft.copyWith(stageId: before.stageId);
    final updated = await _update(data);
    if (updated case Err(:final failure)) {
      return emit(s.copyWith(notice: _notice(failure.message, error: true)));
    }
    if (before != null && before.stageId != nextStageId) {
      final moved = await _move(MoveOpportunityParams(
        opportunityId: draft.id,
        toStageId: nextStageId,
      ));
      if (moved case Err(:final failure)) {
        final now = state;
        if (now is BoardLoaded) emit(now.copyWith(notice: _notice(failure.message, error: true)));
        return;
      }
    }
    final now = state;
    if (now is BoardLoaded) emit(now.copyWith(notice: _notice('Cambios guardados')));
  }

  Future<void> _onDeleted(BoardOpportunityDeleted event, Emitter<BoardState> emit) async {
    final result = await _delete(event.opportunityId);
    final s = state;
    if (s is! BoardLoaded) return;
    emit(result.fold(
      (f) => s.copyWith(notice: _notice(f.message, error: true)),
      (_) => s.copyWith(selectedId: () => null, notice: _notice('Oportunidad eliminada')),
    ));
  }

  void _onRateArrived(BoardExchangeRateArrived event, Emitter<BoardState> emit) {
    _rate = event.rate;
    final s = state;
    if (s is BoardLoaded) emit(s.copyWith(rate: event.rate));
  }

  void _onCurrencyChanged(BoardCurrencyChanged event, Emitter<BoardState> emit) {
    _display = event.currency;
    final s = state;
    if (s is BoardLoaded) emit(s.copyWith(displayCurrency: event.currency));
  }

  Future<void> _onRateSubmitted(BoardExchangeRateSubmitted event, Emitter<BoardState> emit) async {
    final result = await _setRate(event.copPerUsd);
    final s = state;
    if (s is! BoardLoaded) return;
    emit(result.fold(
      (f) => s.copyWith(notice: _notice(f.message, error: true)),
      (r) => s.copyWith(notice: _notice('Tasa actualizada: 1 USD = ${formatMoney(r.copPerUsd, 'COP')}')),
    ));
  }

  void _onOwnerFilter(BoardOwnerFilterChanged event, Emitter<BoardState> emit) {
    _ownerFilter = event.filter;
    final s = state;
    if (s is BoardLoaded) emit(s.copyWith(ownerFilter: event.filter));
  }

  Future<void> _onAssigned(BoardOpportunityAssigned event, Emitter<BoardState> emit) async {
    final result = await _assign((
      opportunityId: event.opportunityId,
      ownerId: event.ownerId,
      ownerName: event.ownerName,
    ));
    final s = state;
    if (s is! BoardLoaded) return;
    emit(result.fold(
      (f) => s.copyWith(notice: _notice(f.message, error: true)),
      (o) => s.copyWith(notice: _notice('Asignada a ${event.ownerName}')),
    ));
  }

  @override
  Future<void> close() async {
    await _rateSub?.cancel();
    await _pipelinesSub?.cancel();
    await _oppsSub?.cancel();
    return super.close();
  }
}
