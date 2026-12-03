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

/// Filtro por responsable.
class OwnerFilter extends Equatable {
  const OwnerFilter.all() : ownerId = null, unassigned = false;
  const OwnerFilter.unassigned() : ownerId = null, unassigned = true;
  const OwnerFilter.of(String this.ownerId) : unassigned = false;

  final String? ownerId;
  final bool unassigned;

  bool get isAll => ownerId == null && !unassigned;

  bool matches(Opportunity o) =>
      isAll || (unassigned ? o.ownerId == null : o.ownerId == ownerId);

  @override
  List<Object?> get props => [ownerId, unassigned];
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
    this.displayCurrency = Currency.usd,
    this.rate,
    this.ownerFilter = const OwnerFilter.all(),
  });

  final List<Pipeline> pipelines;
  final String pipelineId;
  final List<Opportunity> opportunities;
  final String query;
  final String? selectedId;
  final BoardNotice? notice;

  /// Moneda en la que se muestran todos los valores.
  final Currency displayCurrency;

  /// Null hasta que llega la tasa: se muestra cada valor en su moneda.
  final ExchangeRate? rate;

  final OwnerFilter ownerFilter;

  /// Oportunidades del responsable elegido (todas si no hay filtro).
  List<Opportunity> get scoped => opportunities.where(ownerFilter.matches).toList();

  /// Valor de [o] en la moneda elegida.
  double valueOf(Opportunity o) {
    final from = Currency.fromCode(o.currency);
    final r = rate;
    if (r == null) return o.value;
    return r.convert(o.value, from, displayCurrency);
  }

  /// Texto del valor de [o] en la moneda elegida.
  String priceOf(Opportunity o) => rate == null
      ? formatMoney(o.value, o.currency)
      : formatMoney(valueOf(o), displayCurrency.code);

  String format(double amount) => formatMoney(amount, displayCurrency.code);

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
    final visible = scoped.where(_matches).toList()
      ..sort((a, b) => b.stageChangedAt.compareTo(a.stageChangedAt));
    return [
      for (final stage in pipeline.stages)
        () {
          final items = visible.where((o) => o.stageId == stage.id).toList();
          return StageColumn(stage, items, items.fold(0.0, (t, o) => t + valueOf(o)));
        }(),
    ];
  }

  double get openValue => scoped
      .where((o) => pipeline.stageById(o.stageId)?.kind != StageKind.lost &&
          pipeline.stageById(o.stageId)?.kind != StageKind.won)
      .fold(0.0, (t, o) => t + valueOf(o));

  double get wonValue => scoped
      .where((o) => pipeline.stageById(o.stageId)?.kind == StageKind.won)
      .fold(0.0, (t, o) => t + valueOf(o));

  BoardLoaded copyWith({
    List<Pipeline>? pipelines,
    String? pipelineId,
    List<Opportunity>? opportunities,
    String? query,
    String? Function()? selectedId,
    BoardNotice? notice,
    Currency? displayCurrency,
    ExchangeRate? rate,
    OwnerFilter? ownerFilter,
  }) =>
      BoardLoaded(
        pipelines: pipelines ?? this.pipelines,
        pipelineId: pipelineId ?? this.pipelineId,
        opportunities: opportunities ?? this.opportunities,
        query: query ?? this.query,
        selectedId: selectedId != null ? selectedId() : this.selectedId,
        notice: notice ?? this.notice,
        displayCurrency: displayCurrency ?? this.displayCurrency,
        rate: rate ?? this.rate,
        ownerFilter: ownerFilter ?? this.ownerFilter,
      );

  @override
  List<Object?> get props =>
      [pipelines, pipelineId, opportunities, query, selectedId, notice, displayCurrency, rate, ownerFilter];
}
