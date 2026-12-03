part of 'crm.dart';

class UpsertStageVariablesBuilder {
  String workspaceId;
  String pipelineId;
  String id;
  String name;
  int position;
  StageKind kind;

  final FirebaseDataConnect _dataConnect;
  UpsertStageVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.pipelineId,required  this.id,required  this.name,required  this.position,required  this.kind,});
  Deserializer<UpsertStageData> dataDeserializer = (dynamic json)  => UpsertStageData.fromJson(jsonDecode(json));
  Serializer<UpsertStageVariables> varsSerializer = (UpsertStageVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpsertStageData, UpsertStageVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpsertStageData, UpsertStageVariables> ref() {
    UpsertStageVariables vars= UpsertStageVariables(workspaceId: workspaceId,pipelineId: pipelineId,id: id,name: name,position: position,kind: kind,);
    return _dataConnect.mutation("UpsertStage", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpsertStageStageUpsert {
  final String id;
  UpsertStageStageUpsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertStageStageUpsert otherTyped = other as UpsertStageStageUpsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  UpsertStageStageUpsert({
    required this.id,
  });
}

@immutable
class UpsertStageData {
  final UpsertStageStageUpsert stage_upsert;
  UpsertStageData.fromJson(dynamic json):
  
  stage_upsert = UpsertStageStageUpsert.fromJson(json['stage_upsert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertStageData otherTyped = other as UpsertStageData;
    return stage_upsert == otherTyped.stage_upsert;
    
  }
  @override
  int get hashCode => stage_upsert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['stage_upsert'] = stage_upsert.toJson();
    return json;
  }

  UpsertStageData({
    required this.stage_upsert,
  });
}

@immutable
class UpsertStageVariables {
  final String workspaceId;
  final String pipelineId;
  final String id;
  final String name;
  final int position;
  final StageKind kind;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpsertStageVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  pipelineId = nativeFromJson<String>(json['pipelineId']),
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  position = nativeFromJson<int>(json['position']),
  kind = StageKind.values.byName(json['kind']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertStageVariables otherTyped = other as UpsertStageVariables;
    return workspaceId == otherTyped.workspaceId && 
    pipelineId == otherTyped.pipelineId && 
    id == otherTyped.id && 
    name == otherTyped.name && 
    position == otherTyped.position && 
    kind == otherTyped.kind;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, pipelineId.hashCode, id.hashCode, name.hashCode, position.hashCode, kind.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['pipelineId'] = nativeToJson<String>(pipelineId);
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['position'] = nativeToJson<int>(position);
    json['kind'] = 
    kind.name
    ;
    return json;
  }

  UpsertStageVariables({
    required this.workspaceId,
    required this.pipelineId,
    required this.id,
    required this.name,
    required this.position,
    required this.kind,
  });
}

