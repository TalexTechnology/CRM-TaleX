part of 'crm.dart';

class AddRunLogVariablesBuilder {
  String workspaceId;
  String runId;
  Timestamp at;
  int stepIndex;
  String text;

  final FirebaseDataConnect _dataConnect;
  AddRunLogVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.runId,required  this.at,required  this.stepIndex,required  this.text,});
  Deserializer<AddRunLogData> dataDeserializer = (dynamic json)  => AddRunLogData.fromJson(jsonDecode(json));
  Serializer<AddRunLogVariables> varsSerializer = (AddRunLogVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AddRunLogData, AddRunLogVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AddRunLogData, AddRunLogVariables> ref() {
    AddRunLogVariables vars= AddRunLogVariables(workspaceId: workspaceId,runId: runId,at: at,stepIndex: stepIndex,text: text,);
    return _dataConnect.mutation("AddRunLog", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class AddRunLogAutomationRunLogInsert {
  final String id;
  AddRunLogAutomationRunLogInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddRunLogAutomationRunLogInsert otherTyped = other as AddRunLogAutomationRunLogInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  AddRunLogAutomationRunLogInsert({
    required this.id,
  });
}

@immutable
class AddRunLogData {
  final AddRunLogAutomationRunLogInsert automationRunLog_insert;
  AddRunLogData.fromJson(dynamic json):
  
  automationRunLog_insert = AddRunLogAutomationRunLogInsert.fromJson(json['automationRunLog_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddRunLogData otherTyped = other as AddRunLogData;
    return automationRunLog_insert == otherTyped.automationRunLog_insert;
    
  }
  @override
  int get hashCode => automationRunLog_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationRunLog_insert'] = automationRunLog_insert.toJson();
    return json;
  }

  AddRunLogData({
    required this.automationRunLog_insert,
  });
}

@immutable
class AddRunLogVariables {
  final String workspaceId;
  final String runId;
  final Timestamp at;
  final int stepIndex;
  final String text;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AddRunLogVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  runId = nativeFromJson<String>(json['runId']),
  at = Timestamp.fromJson(json['at']),
  stepIndex = nativeFromJson<int>(json['stepIndex']),
  text = nativeFromJson<String>(json['text']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddRunLogVariables otherTyped = other as AddRunLogVariables;
    return workspaceId == otherTyped.workspaceId && 
    runId == otherTyped.runId && 
    at == otherTyped.at && 
    stepIndex == otherTyped.stepIndex && 
    text == otherTyped.text;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, runId.hashCode, at.hashCode, stepIndex.hashCode, text.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['runId'] = nativeToJson<String>(runId);
    json['at'] = at.toJson();
    json['stepIndex'] = nativeToJson<int>(stepIndex);
    json['text'] = nativeToJson<String>(text);
    return json;
  }

  AddRunLogVariables({
    required this.workspaceId,
    required this.runId,
    required this.at,
    required this.stepIndex,
    required this.text,
  });
}

