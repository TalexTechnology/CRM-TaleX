import 'package:firebase_data_connect/firebase_data_connect.dart';

import '../../../../core/dataconnect/generated/crm.dart' as dc;
import '../../../../core/dataconnect/live_cache.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/session/workspace_context.dart';
import '../../../../core/utils/id.dart';
import '../../domain/entities/activity.dart';
import '../../domain/entities/contact.dart';
import '../../domain/entities/opportunity.dart';
import '../../domain/entities/pipeline.dart';
import '../../domain/entities/stage.dart';
import '../../domain/repositories/opportunity_repository.dart';
import '../../domain/repositories/pipeline_repository.dart';

const _server = QueryFetchPolicy.serverOnly;

/// Pipelines y etapas en Firebase SQL Connect.
class PipelineRemoteRepository implements PipelineRepository {
  PipelineRemoteRepository(this._crm, this._ws) {
    _cache = LiveCache(_fetch, pollEvery: const Duration(seconds: 60));
  }

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  late final LiveCache<List<Pipeline>> _cache;

  Future<List<Pipeline>> _fetch() async {
    final res = await _crm.listPipelines(workspaceId: _ws.id).ref().execute(fetchPolicy: _server);
    return [
      for (final p in res.data.pipelines)
        Pipeline(
          id: p.id,
          name: p.name,
          stages: [
            for (final s in p.stages_on_pipeline)
              Stage(id: s.id, name: s.name, kind: _kindFromDc(s.kind)),
          ],
        ),
    ];
  }

  @override
  Stream<List<Pipeline>> watchAll() => _cache.watch();

  @override
  Future<List<Pipeline>> getAll() => _cache.get();

  @override
  Future<Pipeline> getById(String id) async {
    for (final p in await _cache.get()) {
      if (p.id == id) return p;
    }
    throw const NotFoundFailure('Pipeline no encontrado.');
  }

  @override
  Future<Pipeline> save(Pipeline pipeline) async {
    final ws = _ws.id;
    final exists = (await _cache.get()).any((p) => p.id == pipeline.id);
    if (exists) {
      await _crm.renamePipeline(workspaceId: ws, id: pipeline.id, name: pipeline.name).execute();
    } else {
      await _crm.createPipeline(workspaceId: ws, id: pipeline.id, name: pipeline.name).execute();
    }
    for (final (i, s) in pipeline.stages.indexed) {
      await _crm
          .upsertStage(
            workspaceId: ws,
            pipelineId: pipeline.id,
            id: s.id,
            name: s.name,
            position: i,
            kind: _kindToDc(s.kind),
          )
          .execute();
    }
    await _crm
        .deleteStagesNotIn(
          workspaceId: ws,
          pipelineId: pipeline.id,
          keepIds: [for (final s in pipeline.stages) s.id],
        )
        .execute();
    return _replace(pipeline);
  }

  Pipeline _replace(Pipeline pipeline) {
    final list = [...?_cache.valueOrNull];
    final i = list.indexWhere((p) => p.id == pipeline.id);
    i < 0 ? list.add(pipeline) : list[i] = pipeline;
    _cache.set(list);
    return pipeline;
  }

  @override
  Future<void> delete(String id) async {
    await _crm.deletePipeline(workspaceId: _ws.id, id: id).execute();
    _cache.set([...?_cache.valueOrNull?.where((p) => p.id != id)]);
  }

  void dispose() => _cache.dispose();
}

/// Oportunidades, contacto e historial en Firebase SQL Connect.
class OpportunityRemoteRepository implements OpportunityRepository {
  OpportunityRemoteRepository(this._crm, this._ws);

  final dc.CrmConnector _crm;
  final WorkspaceContext _ws;
  final _byPipeline = <String, LiveCache<List<Opportunity>>>{};

  /// La entidad de dominio no lleva id de contacto: se recuerda aquí.
  final _contactIds = <String, String>{};
  final _writes = SerialQueue();

  LiveCache<List<Opportunity>> _cacheFor(String pipelineId) =>
      _byPipeline.putIfAbsent(
        pipelineId,
        () => LiveCache(() => _fetch(pipelineId), pollEvery: const Duration(seconds: 15)),
      );

  Future<List<Opportunity>> _fetch(String pipelineId) async {
    final res = await _crm
        .listOpportunities(workspaceId: _ws.id, pipelineId: pipelineId)
        .ref()
        .execute(fetchPolicy: _server);
    return [
      for (final o in res.data.opportunities)
        _toEntity(
          id: o.id,
          pipelineId: o.pipelineId,
          stageId: o.stageId,
          value: o.value,
          currency: o.currency,
          scheduledAt: o.scheduledAt,
          notes: o.notes,
          createdAt: o.createdAt,
          stageChangedAt: o.stageChangedAt,
          contactId: o.contact.id,
          ownerId: o.owner?.id,
          ownerName: o.owner?.displayName ?? '',
          contact: Contact(
            name: o.contact.name,
            company: o.contact.company ?? '',
            phone: o.contact.phone ?? '',
            email: o.contact.email ?? '',
          ),
          activity: [
            for (final a in o.opportunityActivities_on_opportunity)
              Activity(
                at: a.at.toDateTime(),
                type: _activityFromDc(a.type),
                text: a.text,
                byAutomation: a.automationName,
              ),
          ],
        ),
    ];
  }

  Opportunity _toEntity({
    required String id,
    required String pipelineId,
    required String stageId,
    required double value,
    required String currency,
    required Timestamp? scheduledAt,
    required String notes,
    required Timestamp createdAt,
    required Timestamp stageChangedAt,
    required String contactId,
    required Contact contact,
    required List<Activity> activity,
    String? ownerId,
    String ownerName = '',
  }) {
    _contactIds[id] = contactId;
    return Opportunity(
      id: id,
      pipelineId: pipelineId,
      stageId: stageId,
      contact: contact,
      value: value,
      currency: currency,
      scheduledAt: scheduledAt?.toDateTime(),
      notes: notes,
      createdAt: createdAt.toDateTime(),
      stageChangedAt: stageChangedAt.toDateTime(),
      activity: activity,
      ownerId: ownerId,
      ownerName: ownerName,
    );
  }

  @override
  Stream<List<Opportunity>> watchByPipeline(String pipelineId) => _cacheFor(pipelineId).watch();

  @override
  Future<List<Opportunity>> getByPipeline(String pipelineId) => _cacheFor(pipelineId).get();

  Opportunity? _cached(String id) {
    for (final c in _byPipeline.values) {
      for (final o in c.valueOrNull ?? const <Opportunity>[]) {
        if (o.id == id) return o;
      }
    }
    return null;
  }

  @override
  Future<Opportunity> getById(String id) async {
    final hit = _cached(id);
    if (hit != null) return hit;
    final res = await _crm.getOpportunity(workspaceId: _ws.id, id: id).ref().execute(fetchPolicy: _server);
    if (res.data.opportunities.isEmpty) {
      throw const NotFoundFailure('Oportunidad no encontrada.');
    }
    final o = res.data.opportunities.first;
    return _toEntity(
      id: o.id,
      pipelineId: o.pipelineId,
      stageId: o.stageId,
      value: o.value,
      currency: o.currency,
      scheduledAt: o.scheduledAt,
      notes: o.notes,
      createdAt: o.createdAt,
      stageChangedAt: o.stageChangedAt,
      contactId: o.contact.id,
      ownerId: o.owner?.id,
      ownerName: o.owner?.displayName ?? '',
      contact: Contact(
        name: o.contact.name,
        company: o.contact.company ?? '',
        phone: o.contact.phone ?? '',
        email: o.contact.email ?? '',
      ),
      activity: [
        for (final a in o.opportunityActivities_on_opportunity)
          Activity(
            at: a.at.toDateTime(),
            type: _activityFromDc(a.type),
            text: a.text,
            byAutomation: a.automationName,
          ),
      ],
    );
  }

  @override
  Future<Opportunity> save(Opportunity input) => _writes.run(() async {
        var o = input;
        final ws = _ws.id;
        final prev = _cached(o.id);
        final List<Activity> fresh;

        if (prev == null) {
          final contactId = newId();
          await _crm
              .createOpportunity(
                workspaceId: ws,
                id: o.id,
                contactId: contactId,
                pipelineId: o.pipelineId,
                stageId: o.stageId,
                name: o.contact.name,
                value: o.value,
                currency: o.currency,
                notes: o.notes,
              )
              .company(_nullIfEmpty(o.contact.company))
              .phone(_nullIfEmpty(o.contact.phone))
              .email(_nullIfEmpty(o.contact.email))
              .execute();
          _contactIds[o.id] = contactId;
          // El servidor deja como responsable a quien la crea.
          o = o.copyWith(ownerId: () => _ws.userId, ownerName: o.ownerName);
          if (o.scheduledAt != null) await _update(ws, o);
          // La mutación ya escribe "Oportunidad creada".
          fresh = o.activity.where((a) => a.type != ActivityType.created).toList();
        } else {
          if (prev.stageId != o.stageId) {
            await _crm.moveOpportunity(workspaceId: ws, id: o.id, stageId: o.stageId).execute();
          }
          final dataChanged = prev.contact != o.contact ||
              prev.value != o.value ||
              prev.currency != o.currency ||
              prev.notes != o.notes ||
              prev.scheduledAt != o.scheduledAt;
          if (dataChanged) await _update(ws, o);
          // Historial: lo nuevo va al frente de la lista.
          final added = o.activity.length - prev.activity.length;
          fresh = added > 0 ? o.activity.take(added).toList() : const [];
        }

        // Se guardan del más viejo al más nuevo.
        for (final a in fresh.reversed) {
          await _crm
              .addActivity(
                workspaceId: ws,
                opportunityId: o.id,
                type: _activityToDc(a.type),
                text: a.text,
              )
              .automationName(a.byAutomation)
              .execute();
        }

        final cache = _cacheFor(o.pipelineId);
        final list = [...?cache.valueOrNull];
        final i = list.indexWhere((x) => x.id == o.id);
        i < 0 ? list.insert(0, o) : list[i] = o;
        cache.set(list);
        return o;
      });

  Future<void> _update(String ws, Opportunity o) async {
    final contactId = _contactIds[o.id];
    if (contactId == null) throw const NotFoundFailure('Contacto no encontrado.');
    await _crm
        .updateOpportunity(
          workspaceId: ws,
          id: o.id,
          contactId: contactId,
          name: o.contact.name,
          value: o.value,
          currency: o.currency,
          notes: o.notes,
        )
        .company(_nullIfEmpty(o.contact.company))
        .phone(_nullIfEmpty(o.contact.phone))
        .email(_nullIfEmpty(o.contact.email))
        .scheduledAt(o.scheduledAt == null ? null : Timestamp.fromJson(o.scheduledAt!.toUtc().toIso8601String()))
        .execute();
  }

  @override
  Future<Opportunity> assign(String id, {required String ownerId, required String ownerName}) =>
      _writes.run(() async {
        await _crm.assignOpportunity(workspaceId: _ws.id, id: id, ownerId: ownerId).execute();
        final current = _cached(id) ?? await getById(id);
        final updated = current.copyWith(ownerId: () => ownerId, ownerName: ownerName);
        final cache = _cacheFor(updated.pipelineId);
        cache.set([
          for (final o in cache.valueOrNull ?? const <Opportunity>[]) o.id == id ? updated : o,
        ]);
        return updated;
      });

  @override
  Future<void> delete(String id) => _writes.run(() async {
        await _crm.deleteOpportunity(workspaceId: _ws.id, id: id).execute();
        for (final c in _byPipeline.values) {
          final list = c.valueOrNull;
          if (list != null && list.any((o) => o.id == id)) {
            c.set(list.where((o) => o.id != id).toList());
          }
        }
        _contactIds.remove(id);
      });

  void dispose() {
    for (final c in _byPipeline.values) {
      c.dispose();
    }
  }
}

String? _nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();

StageKind _kindFromDc(dc.EnumValue<dc.StageKind> k) => switch (k) {
      dc.Known(value: dc.StageKind.RISK) => StageKind.risk,
      dc.Known(value: dc.StageKind.WON) => StageKind.won,
      dc.Known(value: dc.StageKind.LOST) => StageKind.lost,
      _ => StageKind.open,
    };

dc.StageKind _kindToDc(StageKind k) => switch (k) {
      StageKind.open => dc.StageKind.OPEN,
      StageKind.risk => dc.StageKind.RISK,
      StageKind.won => dc.StageKind.WON,
      StageKind.lost => dc.StageKind.LOST,
    };

ActivityType _activityFromDc(dc.EnumValue<dc.ActivityType> t) => switch (t) {
      dc.Known(value: dc.ActivityType.CREATED) => ActivityType.created,
      dc.Known(value: dc.ActivityType.STAGE_CHANGED) => ActivityType.stageChanged,
      dc.Known(value: dc.ActivityType.MESSAGE) => ActivityType.message,
      dc.Known(value: dc.ActivityType.EDITED) => ActivityType.edited,
      _ => ActivityType.note,
    };

dc.ActivityType _activityToDc(ActivityType t) => switch (t) {
      ActivityType.created => dc.ActivityType.CREATED,
      ActivityType.stageChanged => dc.ActivityType.STAGE_CHANGED,
      ActivityType.message => dc.ActivityType.MESSAGE,
      ActivityType.note => dc.ActivityType.NOTE,
      ActivityType.edited => dc.ActivityType.EDITED,
    };
