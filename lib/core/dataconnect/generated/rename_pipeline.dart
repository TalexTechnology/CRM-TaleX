part of 'crm.dart';

class RenamePipelineVariablesBuilder {
  String workspaceId;
  String id;
  String name;

  final FirebaseDataConnect _dataConnect;
  RenamePipelineVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.name,});
  Deserializer<RenamePipelineData> dataDeserializer = (dynamic json)  => RenamePipelineData.fromJson(jsonDecode(json));
  Serializer<RenamePipelineVariables> varsSerializer = (RenamePipelineVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<RenamePipelineData, RenamePipelineVariables>> execute() {
    return ref().execute();
  }

  MutationRef<RenamePipelineData, RenamePipelineVariables> ref() {
    RenamePipelineVariables vars= RenamePipelineVariables(workspaceId: workspaceId,id: id,name: name,);
    return _dataConnect.mutation("RenamePipeline", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class RenamePipelineData {
  final int pipeline_updateMany;
  RenamePipelineData.fromJson(dynamic json):
  
  pipeline_updateMany = nativeFromJson<int>(json['pipeline_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RenamePipelineData otherTyped = other as RenamePipelineData;
    return pipeline_updateMany == otherTyped.pipeline_updateMany;
    
  }
  @override
  int get hashCode => pipeline_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['pipeline_updateMany'] = nativeToJson<int>(pipeline_updateMany);
    return json;
  }

  RenamePipelineData({
    required this.pipeline_updateMany,
  });
}

@immutable
class RenamePipelineVariables {
  final String workspaceId;
  final String id;
  final String name;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  RenamePipelineVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RenamePipelineVariables otherTyped = other as RenamePipelineVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    name == otherTyped.name;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, name.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    return json;
  }

  RenamePipelineVariables({
    required this.workspaceId,
    required this.id,
    required this.name,
  });
}

