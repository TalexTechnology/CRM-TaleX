part of 'crm.dart';

class InsertAutomationStepVariablesBuilder {
  String workspaceId;
  String automationId;
  String id;
  int position;
  StepType type;
  Optional<int> _waitAmount = Optional.optional(nativeFromJson, nativeToJson);
  Optional<WaitUnit> _waitUnit = Optional.optional((data) => WaitUnit.values.byName(data), enumSerializer);
  Optional<String> _stageId = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _template = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _emailSubject = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _emailBody = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  InsertAutomationStepVariablesBuilder waitAmount(int? t) {
   _waitAmount.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder waitUnit(WaitUnit? t) {
   _waitUnit.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder stageId(String? t) {
   _stageId.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder template(String? t) {
   _template.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder emailSubject(String? t) {
   _emailSubject.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder emailBody(String? t) {
   _emailBody.value = t;
   return this;
  }

  InsertAutomationStepVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.automationId,required  this.id,required  this.position,required  this.type,});
  Deserializer<InsertAutomationStepData> dataDeserializer = (dynamic json)  => InsertAutomationStepData.fromJson(jsonDecode(json));
  Serializer<InsertAutomationStepVariables> varsSerializer = (InsertAutomationStepVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<InsertAutomationStepData, InsertAutomationStepVariables>> execute() {
    return ref().execute();
  }

  MutationRef<InsertAutomationStepData, InsertAutomationStepVariables> ref() {
    InsertAutomationStepVariables vars= InsertAutomationStepVariables(workspaceId: workspaceId,automationId: automationId,id: id,position: position,type: type,waitAmount: _waitAmount,waitUnit: _waitUnit,stageId: _stageId,template: _template,emailSubject: _emailSubject,emailBody: _emailBody,);
    return _dataConnect.mutation("InsertAutomationStep", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class InsertAutomationStepAutomationStepInsert {
  final String id;
  InsertAutomationStepAutomationStepInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final InsertAutomationStepAutomationStepInsert otherTyped = other as InsertAutomationStepAutomationStepInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  InsertAutomationStepAutomationStepInsert({
    required this.id,
  });
}

@immutable
class InsertAutomationStepData {
  final InsertAutomationStepAutomationStepInsert automationStep_insert;
  InsertAutomationStepData.fromJson(dynamic json):
  
  automationStep_insert = InsertAutomationStepAutomationStepInsert.fromJson(json['automationStep_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final InsertAutomationStepData otherTyped = other as InsertAutomationStepData;
    return automationStep_insert == otherTyped.automationStep_insert;
    
  }
  @override
  int get hashCode => automationStep_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationStep_insert'] = automationStep_insert.toJson();
    return json;
  }

  InsertAutomationStepData({
    required this.automationStep_insert,
  });
}

@immutable
class InsertAutomationStepVariables {
  final String workspaceId;
  final String automationId;
  final String id;
  final int position;
  final StepType type;
  late final Optional<int>waitAmount;
  late final Optional<WaitUnit>waitUnit;
  late final Optional<String>stageId;
  late final Optional<String>template;
  late final Optional<String>emailSubject;
  late final Optional<String>emailBody;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  InsertAutomationStepVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  automationId = nativeFromJson<String>(json['automationId']),
  id = nativeFromJson<String>(json['id']),
  position = nativeFromJson<int>(json['position']),
  type = StepType.values.byName(json['type']) {
  
  
  
  
  
  
  
    waitAmount = Optional.optional(nativeFromJson, nativeToJson);
    waitAmount.value = json['waitAmount'] == null ? null : nativeFromJson<int>(json['waitAmount']);
  
  
    waitUnit = Optional.optional((data) => WaitUnit.values.byName(data), enumSerializer);
    waitUnit.value = json['waitUnit'] == null ? null : WaitUnit.values.byName(json['waitUnit']);
  
  
    stageId = Optional.optional(nativeFromJson, nativeToJson);
    stageId.value = json['stageId'] == null ? null : nativeFromJson<String>(json['stageId']);
  
  
    template = Optional.optional(nativeFromJson, nativeToJson);
    template.value = json['template'] == null ? null : nativeFromJson<String>(json['template']);
  
  
    emailSubject = Optional.optional(nativeFromJson, nativeToJson);
    emailSubject.value = json['emailSubject'] == null ? null : nativeFromJson<String>(json['emailSubject']);
  
  
    emailBody = Optional.optional(nativeFromJson, nativeToJson);
    emailBody.value = json['emailBody'] == null ? null : nativeFromJson<String>(json['emailBody']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final InsertAutomationStepVariables otherTyped = other as InsertAutomationStepVariables;
    return workspaceId == otherTyped.workspaceId && 
    automationId == otherTyped.automationId && 
    id == otherTyped.id && 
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
  int get hashCode => Object.hashAll([workspaceId.hashCode, automationId.hashCode, id.hashCode, position.hashCode, type.hashCode, waitAmount.hashCode, waitUnit.hashCode, stageId.hashCode, template.hashCode, emailSubject.hashCode, emailBody.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['automationId'] = nativeToJson<String>(automationId);
    json['id'] = nativeToJson<String>(id);
    json['position'] = nativeToJson<int>(position);
    json['type'] = 
    type.name
    ;
    if(waitAmount.state == OptionalState.set) {
      json['waitAmount'] = waitAmount.toJson();
    }
    if(waitUnit.state == OptionalState.set) {
      json['waitUnit'] = waitUnit.toJson();
    }
    if(stageId.state == OptionalState.set) {
      json['stageId'] = stageId.toJson();
    }
    if(template.state == OptionalState.set) {
      json['template'] = template.toJson();
    }
    if(emailSubject.state == OptionalState.set) {
      json['emailSubject'] = emailSubject.toJson();
    }
    if(emailBody.state == OptionalState.set) {
      json['emailBody'] = emailBody.toJson();
    }
    return json;
  }

  InsertAutomationStepVariables({
    required this.workspaceId,
    required this.automationId,
    required this.id,
    required this.position,
    required this.type,
    required this.waitAmount,
    required this.waitUnit,
    required this.stageId,
    required this.template,
    required this.emailSubject,
    required this.emailBody,
  });
}

