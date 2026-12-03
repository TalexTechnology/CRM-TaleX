part of 'board_bloc.dart';

sealed class BoardEvent extends Equatable {
  const BoardEvent();

  @override
  List<Object?> get props => [];
}

class BoardStarted extends BoardEvent {
  const BoardStarted();
}

class BoardPipelinesArrived extends BoardEvent {
  const BoardPipelinesArrived(this.pipelines, {this.error});
  final List<Pipeline> pipelines;
  final String? error;

  @override
  List<Object?> get props => [pipelines, error];
}

class BoardOpportunitiesArrived extends BoardEvent {
  const BoardOpportunitiesArrived(this.pipelineId, this.opportunities);
  final String pipelineId;
  final List<Opportunity> opportunities;

  @override
  List<Object?> get props => [pipelineId, opportunities];
}

class BoardPipelineSelected extends BoardEvent {
  const BoardPipelineSelected(this.pipelineId);
  final String pipelineId;

  @override
  List<Object?> get props => [pipelineId];
}

class BoardSearchChanged extends BoardEvent {
  const BoardSearchChanged(this.query);
  final String query;

  @override
  List<Object?> get props => [query];
}

class BoardOpportunitySelected extends BoardEvent {
  const BoardOpportunitySelected(this.opportunityId);
  final String? opportunityId;

  @override
  List<Object?> get props => [opportunityId];
}

class BoardOpportunityMoved extends BoardEvent {
  const BoardOpportunityMoved({required this.opportunityId, required this.toStageId});
  final String opportunityId;
  final String toStageId;

  @override
  List<Object?> get props => [opportunityId, toStageId];
}

class BoardOpportunityCreated extends BoardEvent {
  const BoardOpportunityCreated(this.params);
  final CreateOpportunityParams params;

  @override
  List<Object?> get props => [params];
}

class BoardOpportunitySaved extends BoardEvent {
  const BoardOpportunitySaved(this.opportunity);
  final Opportunity opportunity;

  @override
  List<Object?> get props => [opportunity];
}

class BoardOpportunityDeleted extends BoardEvent {
  const BoardOpportunityDeleted(this.opportunityId);
  final String opportunityId;

  @override
  List<Object?> get props => [opportunityId];
}

class BoardExchangeRateArrived extends BoardEvent {
  const BoardExchangeRateArrived(this.rate);
  final ExchangeRate rate;

  @override
  List<Object?> get props => [rate];
}

/// La persona cambia la moneda en la que ve los valores.
class BoardCurrencyChanged extends BoardEvent {
  const BoardCurrencyChanged(this.currency);
  final Currency currency;

  @override
  List<Object?> get props => [currency];
}

/// La persona edita la tasa: pesos por dólar.
class BoardExchangeRateSubmitted extends BoardEvent {
  const BoardExchangeRateSubmitted(this.copPerUsd);
  final double copPerUsd;

  @override
  List<Object?> get props => [copPerUsd];
}

/// Administrador: ver los leads de un vendedor, sin asignar o todos.
class BoardOwnerFilterChanged extends BoardEvent {
  const BoardOwnerFilterChanged(this.filter);
  final OwnerFilter filter;

  @override
  List<Object?> get props => [filter];
}

class BoardOpportunityAssigned extends BoardEvent {
  const BoardOpportunityAssigned({
    required this.opportunityId,
    required this.ownerId,
    required this.ownerName,
  });
  final String opportunityId;
  final String ownerId;
  final String ownerName;

  @override
  List<Object?> get props => [opportunityId, ownerId, ownerName];
}
