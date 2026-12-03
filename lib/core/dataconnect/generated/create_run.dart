part of 'crm.dart';

class CreateRunVariablesBuilder {
  String workspaceId;
  String id;
  Optional<String> _automationId = Optional.optional(nativeFromJson, nativeToJson);
  String automationName;
  String opportunityId;
  String contactName;
  RunStatus status;
  int currentStep;
  int depth;
  Timestamp startedAt;

  final FirebaseDataConnect _dataConnect;  CreateRunVariablesBuilder automationId(String? t) {
   _automationId.value = t;
   return this;
  }

  CreateRunVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.automationName,required  this.opportunityId,required  this.contactName,required  this.status,required  this.currentStep,required  this.depth,required  this.startedAt,});
  Deserializer<CreateRunData> dataDeserializer = (dynamic json)  => CreateRunData.fromJson(jsonDecode(json));
  Serializer<CreateRunVariables> varsSerializer = (CreateRunVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateRunData, CreateRunVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateRunData, CreateRunVariables> ref() {
    CreateRunVariables vars= CreateRunVariables(workspaceId: workspaceId,id: id,automationId: _automationId,automationName: automationName,opportunityId: opportunityId,contactName: contactName,status: status,currentStep: currentStep,depth: depth,startedAt: startedAt,);
    return _dataConnect.mutation("CreateRun", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateRunAutomationRunInsert {
  final String id;
  CreateRunAutomationRunInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateRunAutomationRunInsert otherTyped = other as CreateRunAutomationRunInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateRunAutomationRunInsert({
    required this.id,
  });
}

@immutable
class CreateRunData {
  final CreateRunAutomationRunInsert automationRun_insert;
  CreateRunData.fromJson(dynamic json):
  
  automationRun_insert = CreateRunAutomationRunInsert.fromJson(json['automationRun_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateRunData otherTyped = other as CreateRunData;
    return automationRun_insert == otherTyped.automationRun_insert;
    
  }
  @override
  int get hashCode => automationRun_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationRun_insert'] = automationRun_insert.toJson();
    return json;
  }

  CreateRunData({
    required this.automationRun_insert,
  });
}

@immutable
class CreateRunVariables {
  final String workspaceId;
  final String id;
  late final Optional<String>automationId;
  final String automationName;
  final String opportunityId;
  final String contactName;
  final RunStatus status;
  final int currentStep;
  final int depth;
  final Timestamp startedAt;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateRunVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  automationName = nativeFromJson<String>(json['automationName']),
  opportunityId = nativeFromJson<String>(json['opportunityId']),
  contactName = nativeFromJson<String>(json['contactName']),
  status = RunStatus.values.byName(json['status']),
  currentStep = nativeFromJson<int>(json['currentStep']),
  depth = nativeFromJson<int>(json['depth']),
  startedAt = Timestamp.fromJson(json['startedAt']) {
  
  
  
  
    automationId = Optional.optional(nativeFromJson, nativeToJson);
    automationId.value = json['automationId'] == null ? null : nativeFromJson<String>(json['automationId']);
  
  
  
  
  
  
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateRunVariables otherTyped = other as CreateRunVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    automationId == otherTyped.automationId && 
    automationName == otherTyped.automationName && 
    opportunityId == otherTyped.opportunityId && 
    contactName == otherTyped.contactName && 
    status == otherTyped.status && 
    currentStep == otherTyped.currentStep && 
    depth == otherTyped.depth && 
    startedAt == otherTyped.startedAt;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, automationId.hashCode, automationName.hashCode, opportunityId.hashCode, contactName.hashCode, status.hashCode, currentStep.hashCode, depth.hashCode, startedAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    if(automationId.state == OptionalState.set) {
      json['automationId'] = automationId.toJson();
    }
    json['automationName'] = nativeToJson<String>(automationName);
    json['opportunityId'] = nativeToJson<String>(opportunityId);
    json['contactName'] = nativeToJson<String>(contactName);
    json['status'] = 
    status.name
    ;
    json['currentStep'] = nativeToJson<int>(currentStep);
    json['depth'] = nativeToJson<int>(depth);
    json['startedAt'] = startedAt.toJson();
    return json;
  }

  CreateRunVariables({
    required this.workspaceId,
    required this.id,
    required this.automationId,
    required this.automationName,
    required this.opportunityId,
    required this.contactName,
    required this.status,
    required this.currentStep,
    required this.depth,
    required this.startedAt,
  });
}

