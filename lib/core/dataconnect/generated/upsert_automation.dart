part of 'crm.dart';

class UpsertAutomationVariablesBuilder {
  String workspaceId;
  String id;
  String name;
  bool active;
  TriggerType triggerType;
  String triggerPipelineId;
  Optional<String> _triggerStageId = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  UpsertAutomationVariablesBuilder triggerStageId(String? t) {
   _triggerStageId.value = t;
   return this;
  }

  UpsertAutomationVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.name,required  this.active,required  this.triggerType,required  this.triggerPipelineId,});
  Deserializer<UpsertAutomationData> dataDeserializer = (dynamic json)  => UpsertAutomationData.fromJson(jsonDecode(json));
  Serializer<UpsertAutomationVariables> varsSerializer = (UpsertAutomationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpsertAutomationData, UpsertAutomationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpsertAutomationData, UpsertAutomationVariables> ref() {
    UpsertAutomationVariables vars= UpsertAutomationVariables(workspaceId: workspaceId,id: id,name: name,active: active,triggerType: triggerType,triggerPipelineId: triggerPipelineId,triggerStageId: _triggerStageId,);
    return _dataConnect.mutation("UpsertAutomation", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpsertAutomationAutomationUpsert {
  final String id;
  UpsertAutomationAutomationUpsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertAutomationAutomationUpsert otherTyped = other as UpsertAutomationAutomationUpsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  UpsertAutomationAutomationUpsert({
    required this.id,
  });
}

@immutable
class UpsertAutomationData {
  final UpsertAutomationAutomationUpsert automation_upsert;
  UpsertAutomationData.fromJson(dynamic json):
  
  automation_upsert = UpsertAutomationAutomationUpsert.fromJson(json['automation_upsert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertAutomationData otherTyped = other as UpsertAutomationData;
    return automation_upsert == otherTyped.automation_upsert;
    
  }
  @override
  int get hashCode => automation_upsert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automation_upsert'] = automation_upsert.toJson();
    return json;
  }

  UpsertAutomationData({
    required this.automation_upsert,
  });
}

@immutable
class UpsertAutomationVariables {
  final String workspaceId;
  final String id;
  final String name;
  final bool active;
  final TriggerType triggerType;
  final String triggerPipelineId;
  late final Optional<String>triggerStageId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpsertAutomationVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  active = nativeFromJson<bool>(json['active']),
  triggerType = TriggerType.values.byName(json['triggerType']),
  triggerPipelineId = nativeFromJson<String>(json['triggerPipelineId']) {
  
  
  
  
  
  
  
  
    triggerStageId = Optional.optional(nativeFromJson, nativeToJson);
    triggerStageId.value = json['triggerStageId'] == null ? null : nativeFromJson<String>(json['triggerStageId']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpsertAutomationVariables otherTyped = other as UpsertAutomationVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    name == otherTyped.name && 
    active == otherTyped.active && 
    triggerType == otherTyped.triggerType && 
    triggerPipelineId == otherTyped.triggerPipelineId && 
    triggerStageId == otherTyped.triggerStageId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, name.hashCode, active.hashCode, triggerType.hashCode, triggerPipelineId.hashCode, triggerStageId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['active'] = nativeToJson<bool>(active);
    json['triggerType'] = 
    triggerType.name
    ;
    json['triggerPipelineId'] = nativeToJson<String>(triggerPipelineId);
    if(triggerStageId.state == OptionalState.set) {
      json['triggerStageId'] = triggerStageId.toJson();
    }
    return json;
  }

  UpsertAutomationVariables({
    required this.workspaceId,
    required this.id,
    required this.name,
    required this.active,
    required this.triggerType,
    required this.triggerPipelineId,
    required this.triggerStageId,
  });
}

