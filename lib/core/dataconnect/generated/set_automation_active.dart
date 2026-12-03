part of 'crm.dart';

class SetAutomationActiveVariablesBuilder {
  String workspaceId;
  String id;
  bool active;

  final FirebaseDataConnect _dataConnect;
  SetAutomationActiveVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.active,});
  Deserializer<SetAutomationActiveData> dataDeserializer = (dynamic json)  => SetAutomationActiveData.fromJson(jsonDecode(json));
  Serializer<SetAutomationActiveVariables> varsSerializer = (SetAutomationActiveVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetAutomationActiveData, SetAutomationActiveVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetAutomationActiveData, SetAutomationActiveVariables> ref() {
    SetAutomationActiveVariables vars= SetAutomationActiveVariables(workspaceId: workspaceId,id: id,active: active,);
    return _dataConnect.mutation("SetAutomationActive", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetAutomationActiveData {
  final int automation_updateMany;
  SetAutomationActiveData.fromJson(dynamic json):
  
  automation_updateMany = nativeFromJson<int>(json['automation_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetAutomationActiveData otherTyped = other as SetAutomationActiveData;
    return automation_updateMany == otherTyped.automation_updateMany;
    
  }
  @override
  int get hashCode => automation_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automation_updateMany'] = nativeToJson<int>(automation_updateMany);
    return json;
  }

  SetAutomationActiveData({
    required this.automation_updateMany,
  });
}

@immutable
class SetAutomationActiveVariables {
  final String workspaceId;
  final String id;
  final bool active;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetAutomationActiveVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  active = nativeFromJson<bool>(json['active']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetAutomationActiveVariables otherTyped = other as SetAutomationActiveVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    active == otherTyped.active;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, active.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['active'] = nativeToJson<bool>(active);
    return json;
  }

  SetAutomationActiveVariables({
    required this.workspaceId,
    required this.id,
    required this.active,
  });
}

