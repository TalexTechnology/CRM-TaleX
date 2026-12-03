part of 'crm.dart';

class DeleteStagesNotInVariablesBuilder {
  String workspaceId;
  String pipelineId;
  List<String> keepIds;

  final FirebaseDataConnect _dataConnect;
  DeleteStagesNotInVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.pipelineId,required  this.keepIds,});
  Deserializer<DeleteStagesNotInData> dataDeserializer = (dynamic json)  => DeleteStagesNotInData.fromJson(jsonDecode(json));
  Serializer<DeleteStagesNotInVariables> varsSerializer = (DeleteStagesNotInVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeleteStagesNotInData, DeleteStagesNotInVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeleteStagesNotInData, DeleteStagesNotInVariables> ref() {
    DeleteStagesNotInVariables vars= DeleteStagesNotInVariables(workspaceId: workspaceId,pipelineId: pipelineId,keepIds: keepIds,);
    return _dataConnect.mutation("DeleteStagesNotIn", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeleteStagesNotInData {
  final int stage_deleteMany;
  DeleteStagesNotInData.fromJson(dynamic json):
  
  stage_deleteMany = nativeFromJson<int>(json['stage_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteStagesNotInData otherTyped = other as DeleteStagesNotInData;
    return stage_deleteMany == otherTyped.stage_deleteMany;
    
  }
  @override
  int get hashCode => stage_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['stage_deleteMany'] = nativeToJson<int>(stage_deleteMany);
    return json;
  }

  DeleteStagesNotInData({
    required this.stage_deleteMany,
  });
}

@immutable
class DeleteStagesNotInVariables {
  final String workspaceId;
  final String pipelineId;
  final List<String> keepIds;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteStagesNotInVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  pipelineId = nativeFromJson<String>(json['pipelineId']),
  keepIds = (json['keepIds'] as List<dynamic>)
        .map((e) => nativeFromJson<String>(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteStagesNotInVariables otherTyped = other as DeleteStagesNotInVariables;
    return workspaceId == otherTyped.workspaceId && 
    pipelineId == otherTyped.pipelineId && 
    keepIds == otherTyped.keepIds;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, pipelineId.hashCode, keepIds.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['pipelineId'] = nativeToJson<String>(pipelineId);
    json['keepIds'] = keepIds.map((e) => nativeToJson<String>(e)).toList();
    return json;
  }

  DeleteStagesNotInVariables({
    required this.workspaceId,
    required this.pipelineId,
    required this.keepIds,
  });
}

