part of 'crm.dart';

class UpdateRunVariablesBuilder {
  String workspaceId;
  String id;
  RunStatus status;
  int currentStep;
  Optional<Timestamp> _resumeAt = Optional.optional((json) => json['resumeAt'] = Timestamp.fromJson(json['resumeAt']), defaultSerializer);
  Optional<Timestamp> _finishedAt = Optional.optional((json) => json['finishedAt'] = Timestamp.fromJson(json['finishedAt']), defaultSerializer);

  final FirebaseDataConnect _dataConnect;  UpdateRunVariablesBuilder resumeAt(Timestamp? t) {
   _resumeAt.value = t;
   return this;
  }
  UpdateRunVariablesBuilder finishedAt(Timestamp? t) {
   _finishedAt.value = t;
   return this;
  }

  UpdateRunVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.status,required  this.currentStep,});
  Deserializer<UpdateRunData> dataDeserializer = (dynamic json)  => UpdateRunData.fromJson(jsonDecode(json));
  Serializer<UpdateRunVariables> varsSerializer = (UpdateRunVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpdateRunData, UpdateRunVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpdateRunData, UpdateRunVariables> ref() {
    UpdateRunVariables vars= UpdateRunVariables(workspaceId: workspaceId,id: id,status: status,currentStep: currentStep,resumeAt: _resumeAt,finishedAt: _finishedAt,);
    return _dataConnect.mutation("UpdateRun", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpdateRunData {
  final int automationRun_updateMany;
  UpdateRunData.fromJson(dynamic json):
  
  automationRun_updateMany = nativeFromJson<int>(json['automationRun_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateRunData otherTyped = other as UpdateRunData;
    return automationRun_updateMany == otherTyped.automationRun_updateMany;
    
  }
  @override
  int get hashCode => automationRun_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationRun_updateMany'] = nativeToJson<int>(automationRun_updateMany);
    return json;
  }

  UpdateRunData({
    required this.automationRun_updateMany,
  });
}

@immutable
class UpdateRunVariables {
  final String workspaceId;
  final String id;
  final RunStatus status;
  final int currentStep;
  late final Optional<Timestamp>resumeAt;
  late final Optional<Timestamp>finishedAt;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpdateRunVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  status = RunStatus.values.byName(json['status']),
  currentStep = nativeFromJson<int>(json['currentStep']) {
  
  
  
  
  
  
    resumeAt = Optional.optional((json) => json['resumeAt'] = Timestamp.fromJson(json['resumeAt']), defaultSerializer);
    resumeAt.value = json['resumeAt'] == null ? null : Timestamp.fromJson(json['resumeAt']);
  
  
    finishedAt = Optional.optional((json) => json['finishedAt'] = Timestamp.fromJson(json['finishedAt']), defaultSerializer);
    finishedAt.value = json['finishedAt'] == null ? null : Timestamp.fromJson(json['finishedAt']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateRunVariables otherTyped = other as UpdateRunVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    status == otherTyped.status && 
    currentStep == otherTyped.currentStep && 
    resumeAt == otherTyped.resumeAt && 
    finishedAt == otherTyped.finishedAt;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, status.hashCode, currentStep.hashCode, resumeAt.hashCode, finishedAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['status'] = 
    status.name
    ;
    json['currentStep'] = nativeToJson<int>(currentStep);
    if(resumeAt.state == OptionalState.set) {
      json['resumeAt'] = resumeAt.toJson();
    }
    if(finishedAt.state == OptionalState.set) {
      json['finishedAt'] = finishedAt.toJson();
    }
    return json;
  }

  UpdateRunVariables({
    required this.workspaceId,
    required this.id,
    required this.status,
    required this.currentStep,
    required this.resumeAt,
    required this.finishedAt,
  });
}

