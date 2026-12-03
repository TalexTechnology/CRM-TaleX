part of 'crm.dart';

class ClearAutomationStepsVariablesBuilder {
  String workspaceId;
  String automationId;

  final FirebaseDataConnect _dataConnect;
  ClearAutomationStepsVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.automationId,});
  Deserializer<ClearAutomationStepsData> dataDeserializer = (dynamic json)  => ClearAutomationStepsData.fromJson(jsonDecode(json));
  Serializer<ClearAutomationStepsVariables> varsSerializer = (ClearAutomationStepsVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<ClearAutomationStepsData, ClearAutomationStepsVariables>> execute() {
    return ref().execute();
  }

  MutationRef<ClearAutomationStepsData, ClearAutomationStepsVariables> ref() {
    ClearAutomationStepsVariables vars= ClearAutomationStepsVariables(workspaceId: workspaceId,automationId: automationId,);
    return _dataConnect.mutation("ClearAutomationSteps", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ClearAutomationStepsData {
  final int automationStep_deleteMany;
  ClearAutomationStepsData.fromJson(dynamic json):
  
  automationStep_deleteMany = nativeFromJson<int>(json['automationStep_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ClearAutomationStepsData otherTyped = other as ClearAutomationStepsData;
    return automationStep_deleteMany == otherTyped.automationStep_deleteMany;
    
  }
  @override
  int get hashCode => automationStep_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationStep_deleteMany'] = nativeToJson<int>(automationStep_deleteMany);
    return json;
  }

  ClearAutomationStepsData({
    required this.automationStep_deleteMany,
  });
}

@immutable
class ClearAutomationStepsVariables {
  final String workspaceId;
  final String automationId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ClearAutomationStepsVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  automationId = nativeFromJson<String>(json['automationId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ClearAutomationStepsVariables otherTyped = other as ClearAutomationStepsVariables;
    return workspaceId == otherTyped.workspaceId && 
    automationId == otherTyped.automationId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, automationId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['automationId'] = nativeToJson<String>(automationId);
    return json;
  }

  ClearAutomationStepsVariables({
    required this.workspaceId,
    required this.automationId,
  });
}

