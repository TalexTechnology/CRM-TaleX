part of 'board_bloc.dart';

/// Estados del tablero. `board_bloc.g.dart` genera `map`, `maybeMap`
/// y `mapOrNull` para consumirlos en la UI.
@blocUnion
sealed class BoardState extends Equatable {
  const BoardState();

  @override
  List<Object?> get props => [];
}

class BoardLoading extends BoardState {
  const BoardLoading();
}

/// No hay pipelines todavía.
class BoardEmpty extends BoardState {
  const BoardEmpty();
}

class BoardFailure extends BoardState {
  const BoardFailure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

/// Mensaje de una sola vez para la UI (snackbar).
class BoardNotice extends Equatable {
  const BoardNotice({required this.id, required this.text, this.isError = false});
  final int id;
  final String text;
  final bool isError;

  @override
  List<Object?> get props => [id, text, isError];
}

class StageColumn {
  const StageColumn(this.stage, this.items, this.total);
  final Stage stage;
  final List<Opportunity> items;
  final double total;
}

class BoardLoaded extends BoardState {
  const BoardLoaded({
    required this.pipelines,
    required this.pipelineId,
    required this.opportunities,
    this.query = '',
    this.selectedId,
    this.notice,
  });

  final List<Pipeline> pipelines;
  final String pipelineId;
  final List<Opportunity> opportunities;
  final String query;
  final String? selectedId;
  final BoardNotice? notice;

  Pipeline get pipeline => pipelines.firstWhere((p) => p.id == pipelineId);

  Opportunity? get selected =>
      opportunities.where((o) => o.id == selectedId).firstOrNull;

  bool _matches(Opportunity o) {
    if (query.trim().isEmpty) return true;
    final q = query.toLowerCase();
    return o.contact.name.toLowerCase().contains(q) ||
        o.contact.company.toLowerCase().contains(q) ||
        o.contact.email.toLowerCase().contains(q);
  }

  /// Columnas en el orden del pipeline, ya filtradas por búsqueda.
  List<StageColumn> get columns {
    final visible = opportunities.where(_matches).toList()
      ..sort((a, b) => b.stageChangedAt.compareTo(a.stageChangedAt));
    return [
      for (final stage in pipeline.stages)
        () {
          final items = visible.where((o) => o.stageId == stage.id).toList();
          return StageColumn(stage, items, items.fold(0.0, (t, o) => t + o.value));
        }(),
    ];
  }

  double get openValue => opportunities
      .where((o) => pipeline.stageById(o.stageId)?.kind != StageKind.lost &&
          pipeline.stageById(o.stageId)?.kind != StageKind.won)
      .fold(0.0, (t, o) => t + o.value);

  double get wonValue => opportunities
      .where((o) => pipeline.stageById(o.stageId)?.kind == StageKind.won)
      .fold(0.0, (t, o) => t + o.value);

  BoardLoaded copyWith({
    List<Pipeline>? pipelines,
    String? pipelineId,
    List<Opportunity>? opportunities,
    String? query,
    String? Function()? selectedId,
    BoardNotice? notice,
  }) =>
      BoardLoaded(
        pipelines: pipelines ?? this.pipelines,
        pipelineId: pipelineId ?? this.pipelineId,
        opportunities: opportunities ?? this.opportunities,
        query: query ?? this.query,
        selectedId: selectedId != null ? selectedId() : this.selectedId,
        notice: notice ?? this.notice,
      );

  @override
  List<Object?> get props => [pipelines, pipelineId, opportunities, query, selectedId, notice];
}
