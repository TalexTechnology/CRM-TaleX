part of 'crm.dart';

class DeletePipelineVariablesBuilder {
  String workspaceId;
  String id;

  final FirebaseDataConnect _dataConnect;
  DeletePipelineVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,});
  Deserializer<DeletePipelineData> dataDeserializer = (dynamic json)  => DeletePipelineData.fromJson(jsonDecode(json));
  Serializer<DeletePipelineVariables> varsSerializer = (DeletePipelineVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeletePipelineData, DeletePipelineVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeletePipelineData, DeletePipelineVariables> ref() {
    DeletePipelineVariables vars= DeletePipelineVariables(workspaceId: workspaceId,id: id,);
    return _dataConnect.mutation("DeletePipeline", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeletePipelineData {
  final int pipeline_deleteMany;
  DeletePipelineData.fromJson(dynamic json):
  
  pipeline_deleteMany = nativeFromJson<int>(json['pipeline_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeletePipelineData otherTyped = other as DeletePipelineData;
    return pipeline_deleteMany == otherTyped.pipeline_deleteMany;
    
  }
  @override
  int get hashCode => pipeline_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['pipeline_deleteMany'] = nativeToJson<int>(pipeline_deleteMany);
    return json;
  }

  DeletePipelineData({
    required this.pipeline_deleteMany,
  });
}

@immutable
class DeletePipelineVariables {
  final String workspaceId;
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeletePipelineVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeletePipelineVariables otherTyped = other as DeletePipelineVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  DeletePipelineVariables({
    required this.workspaceId,
    required this.id,
  });
}

