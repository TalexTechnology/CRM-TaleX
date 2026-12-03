part of 'crm.dart';

class ListAutomationsVariablesBuilder {
  String workspaceId;

  final FirebaseDataConnect _dataConnect;
  ListAutomationsVariablesBuilder(this._dataConnect, {required  this.workspaceId,});
  Deserializer<ListAutomationsData> dataDeserializer = (dynamic json)  => ListAutomationsData.fromJson(jsonDecode(json));
  Serializer<ListAutomationsVariables> varsSerializer = (ListAutomationsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListAutomationsData, ListAutomationsVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListAutomationsData, ListAutomationsVariables> ref() {
    ListAutomationsVariables vars= ListAutomationsVariables(workspaceId: workspaceId,);
    return _dataConnect.query("ListAutomations", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListAutomationsAutomations {
  final String id;
  final String name;
  final bool active;
  final EnumValue<TriggerType> triggerType;
  final String triggerPipelineId;
  final String? triggerStageId;
  final List<ListAutomationsAutomationsAutomationStepsOnAutomation> automationSteps_on_automation;
  ListAutomationsAutomations.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  active = nativeFromJson<bool>(json['active']),
  triggerType = triggerTypeDeserializer(json['triggerType']),
  triggerPipelineId = nativeFromJson<String>(json['triggerPipelineId']),
  triggerStageId = json['triggerStageId'] == null ? null : nativeFromJson<String>(json['triggerStageId']),
  automationSteps_on_automation = (json['automationSteps_on_automation'] as List<dynamic>)
        .map((e) => ListAutomationsAutomationsAutomationStepsOnAutomation.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAutomationsAutomations otherTyped = other as ListAutomationsAutomations;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    active == otherTyped.active && 
    triggerType == otherTyped.triggerType && 
    triggerPipelineId == otherTyped.triggerPipelineId && 
    triggerStageId == otherTyped.triggerStageId && 
    automationSteps_on_automation == otherTyped.automationSteps_on_automation;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, active.hashCode, triggerType.hashCode, triggerPipelineId.hashCode, triggerStageId.hashCode, automationSteps_on_automation.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['active'] = nativeToJson<bool>(active);
    json['triggerType'] = 
    triggerTypeSerializer(triggerType)
    ;
    json['triggerPipelineId'] = nativeToJson<String>(triggerPipelineId);
    if (triggerStageId != null) {
      json['triggerStageId'] = nativeToJson<String?>(triggerStageId);
    }
    json['automationSteps_on_automation'] = automationSteps_on_automation.map((e) => e.toJson()).toList();
    return json;
  }

  ListAutomationsAutomations({
    required this.id,
    required this.name,
    required this.active,
    required this.triggerType,
    required this.triggerPipelineId,
    this.triggerStageId,
    required this.automationSteps_on_automation,
  });
}

@immutable
class ListAutomationsAutomationsAutomationStepsOnAutomation {
  final String id;
  final int position;
  final EnumValue<StepType> type;
  final int? waitAmount;
  final EnumValue<WaitUnit>? waitUnit;
  final String? stageId;
  final String? template;
  final String? emailSubject;
  final String? emailBody;
  ListAutomationsAutomationsAutomationStepsOnAutomation.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  position = nativeFromJson<int>(json['position']),
  type = stepTypeDeserializer(json['type']),
  waitAmount = json['waitAmount'] == null ? null : nativeFromJson<int>(json['waitAmount']),
  waitUnit = json['waitUnit'] == null ? null : waitUnitDeserializer(json['waitUnit']),
  stageId = json['stageId'] == null ? null : nativeFromJson<String>(json['stageId']),
  template = json['template'] == null ? null : nativeFromJson<String>(json['template']),
  emailSubject = json['emailSubject'] == null ? null : nativeFromJson<String>(json['emailSubject']),
  emailBody = json['emailBody'] == null ? null : nativeFromJson<String>(json['emailBody']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAutomationsAutomationsAutomationStepsOnAutomation otherTyped = other as ListAutomationsAutomationsAutomationStepsOnAutomation;
    return id == otherTyped.id && 
    position == otherTyped.position && 
    type == otherTyped.type && 
    waitAmount == otherTyped.waitAmount && 
    waitUnit == otherTyped.waitUnit && 
    stageId == otherTyped.stageId && 
    template == otherTyped.template && 
    emailSubject == otherTyped.emailSubject && 
    emailBody == otherTyped.emailBody;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, position.hashCode, type.hashCode, waitAmount.hashCode, waitUnit.hashCode, stageId.hashCode, template.hashCode, emailSubject.hashCode, emailBody.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['position'] = nativeToJson<int>(position);
    json['type'] = 
    stepTypeSerializer(type)
    ;
    if (waitAmount != null) {
      json['waitAmount'] = nativeToJson<int?>(waitAmount);
    }
    if (waitUnit != null) {
      json['waitUnit'] = 
    waitUnitSerializer(waitUnit!)
    ;
    }
    if (stageId != null) {
      json['stageId'] = nativeToJson<String?>(stageId);
    }
    if (template != null) {
      json['template'] = nativeToJson<String?>(template);
    }
    if (emailSubject != null) {
      json['emailSubject'] = nativeToJson<String?>(emailSubject);
    }
    if (emailBody != null) {
      json['emailBody'] = nativeToJson<String?>(emailBody);
    }
    return json;
  }

  ListAutomationsAutomationsAutomationStepsOnAutomation({
    required this.id,
    required this.position,
    required this.type,
    this.waitAmount,
    this.waitUnit,
    this.stageId,
    this.template,
    this.emailSubject,
    this.emailBody,
  });
}

@immutable
class ListAutomationsData {
  final List<ListAutomationsAutomations> automations;
  ListAutomationsData.fromJson(dynamic json):
  
  automations = (json['automations'] as List<dynamic>)
        .map((e) => ListAutomationsAutomations.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAutomationsData otherTyped = other as ListAutomationsData;
    return automations == otherTyped.automations;
    
  }
  @override
  int get hashCode => automations.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automations'] = automations.map((e) => e.toJson()).toList();
    return json;
  }

  ListAutomationsData({
    required this.automations,
  });
}

@immutable
class ListAutomationsVariables {
  final String workspaceId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListAutomationsVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAutomationsVariables otherTyped = other as ListAutomationsVariables;
    return workspaceId == otherTyped.workspaceId;
    
  }
  @override
  int get hashCode => workspaceId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    return json;
  }

  ListAutomationsVariables({
    required this.workspaceId,
  });
}

