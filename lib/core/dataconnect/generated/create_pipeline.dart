part of 'crm.dart';

class CreatePipelineVariablesBuilder {
  String workspaceId;
  String id;
  String name;

  final FirebaseDataConnect _dataConnect;
  CreatePipelineVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.name,});
  Deserializer<CreatePipelineData> dataDeserializer = (dynamic json)  => CreatePipelineData.fromJson(jsonDecode(json));
  Serializer<CreatePipelineVariables> varsSerializer = (CreatePipelineVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreatePipelineData, CreatePipelineVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreatePipelineData, CreatePipelineVariables> ref() {
    CreatePipelineVariables vars= CreatePipelineVariables(workspaceId: workspaceId,id: id,name: name,);
    return _dataConnect.mutation("CreatePipeline", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreatePipelinePipelineInsert {
  final String id;
  CreatePipelinePipelineInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreatePipelinePipelineInsert otherTyped = other as CreatePipelinePipelineInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreatePipelinePipelineInsert({
    required this.id,
  });
}

@immutable
class CreatePipelineData {
  final CreatePipelinePipelineInsert pipeline_insert;
  CreatePipelineData.fromJson(dynamic json):
  
  pipeline_insert = CreatePipelinePipelineInsert.fromJson(json['pipeline_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreatePipelineData otherTyped = other as CreatePipelineData;
    return pipeline_insert == otherTyped.pipeline_insert;
    
  }
  @override
  int get hashCode => pipeline_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['pipeline_insert'] = pipeline_insert.toJson();
    return json;
  }

  CreatePipelineData({
    required this.pipeline_insert,
  });
}

@immutable
class CreatePipelineVariables {
  final String workspaceId;
  final String id;
  final String name;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreatePipelineVariables.fromJson(Map<String, dynamic> json):
  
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

    final CreatePipelineVariables otherTyped = other as CreatePipelineVariables;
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

  CreatePipelineVariables({
    required this.workspaceId,
    required this.id,
    required this.name,
  });
}

