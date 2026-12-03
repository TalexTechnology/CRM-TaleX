part of 'crm.dart';

class ListPipelinesVariablesBuilder {
  String workspaceId;

  final FirebaseDataConnect _dataConnect;
  ListPipelinesVariablesBuilder(this._dataConnect, {required  this.workspaceId,});
  Deserializer<ListPipelinesData> dataDeserializer = (dynamic json)  => ListPipelinesData.fromJson(jsonDecode(json));
  Serializer<ListPipelinesVariables> varsSerializer = (ListPipelinesVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListPipelinesData, ListPipelinesVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListPipelinesData, ListPipelinesVariables> ref() {
    ListPipelinesVariables vars= ListPipelinesVariables(workspaceId: workspaceId,);
    return _dataConnect.query("ListPipelines", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListPipelinesPipelines {
  final String id;
  final String name;
  final List<ListPipelinesPipelinesStagesOnPipeline> stages_on_pipeline;
  final List<ListPipelinesPipelinesOpportunitiesOnPipeline> opportunities_on_pipeline;
  ListPipelinesPipelines.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  stages_on_pipeline = (json['stages_on_pipeline'] as List<dynamic>)
        .map((e) => ListPipelinesPipelinesStagesOnPipeline.fromJson(e))
        .toList(),
  opportunities_on_pipeline = (json['opportunities_on_pipeline'] as List<dynamic>)
        .map((e) => ListPipelinesPipelinesOpportunitiesOnPipeline.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListPipelinesPipelines otherTyped = other as ListPipelinesPipelines;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    stages_on_pipeline == otherTyped.stages_on_pipeline && 
    opportunities_on_pipeline == otherTyped.opportunities_on_pipeline;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, stages_on_pipeline.hashCode, opportunities_on_pipeline.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['stages_on_pipeline'] = stages_on_pipeline.map((e) => e.toJson()).toList();
    json['opportunities_on_pipeline'] = opportunities_on_pipeline.map((e) => e.toJson()).toList();
    return json;
  }

  ListPipelinesPipelines({
    required this.id,
    required this.name,
    required this.stages_on_pipeline,
    required this.opportunities_on_pipeline,
  });
}

@immutable
class ListPipelinesPipelinesStagesOnPipeline {
  final String id;
  final String name;
  final int position;
  final EnumValue<StageKind> kind;
  ListPipelinesPipelinesStagesOnPipeline.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  position = nativeFromJson<int>(json['position']),
  kind = stageKindDeserializer(json['kind']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListPipelinesPipelinesStagesOnPipeline otherTyped = other as ListPipelinesPipelinesStagesOnPipeline;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    position == otherTyped.position && 
    kind == otherTyped.kind;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, position.hashCode, kind.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['position'] = nativeToJson<int>(position);
    json['kind'] = 
    stageKindSerializer(kind)
    ;
    return json;
  }

  ListPipelinesPipelinesStagesOnPipeline({
    required this.id,
    required this.name,
    required this.position,
    required this.kind,
  });
}

@immutable
class ListPipelinesPipelinesOpportunitiesOnPipeline {
  final String id;
  ListPipelinesPipelinesOpportunitiesOnPipeline.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListPipelinesPipelinesOpportunitiesOnPipeline otherTyped = other as ListPipelinesPipelinesOpportunitiesOnPipeline;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  ListPipelinesPipelinesOpportunitiesOnPipeline({
    required this.id,
  });
}

@immutable
class ListPipelinesData {
  final List<ListPipelinesPipelines> pipelines;
  ListPipelinesData.fromJson(dynamic json):
  
  pipelines = (json['pipelines'] as List<dynamic>)
        .map((e) => ListPipelinesPipelines.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListPipelinesData otherTyped = other as ListPipelinesData;
    return pipelines == otherTyped.pipelines;
    
  }
  @override
  int get hashCode => pipelines.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['pipelines'] = pipelines.map((e) => e.toJson()).toList();
    return json;
  }

  ListPipelinesData({
    required this.pipelines,
  });
}

@immutable
class ListPipelinesVariables {
  final String workspaceId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListPipelinesVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListPipelinesVariables otherTyped = other as ListPipelinesVariables;
    return workspaceId == otherTyped.workspaceId;
    
  }
  @override
  int get hashCode => workspaceId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    return json;
  }

  ListPipelinesVariables({
    required this.workspaceId,
  });
}

