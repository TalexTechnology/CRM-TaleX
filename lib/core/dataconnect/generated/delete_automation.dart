part of 'crm.dart';

class DeleteAutomationVariablesBuilder {
  String workspaceId;
  String id;

  final FirebaseDataConnect _dataConnect;
  DeleteAutomationVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,});
  Deserializer<DeleteAutomationData> dataDeserializer = (dynamic json)  => DeleteAutomationData.fromJson(jsonDecode(json));
  Serializer<DeleteAutomationVariables> varsSerializer = (DeleteAutomationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeleteAutomationData, DeleteAutomationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeleteAutomationData, DeleteAutomationVariables> ref() {
    DeleteAutomationVariables vars= DeleteAutomationVariables(workspaceId: workspaceId,id: id,);
    return _dataConnect.mutation("DeleteAutomation", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeleteAutomationData {
  final int automation_deleteMany;
  DeleteAutomationData.fromJson(dynamic json):
  
  automation_deleteMany = nativeFromJson<int>(json['automation_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteAutomationData otherTyped = other as DeleteAutomationData;
    return automation_deleteMany == otherTyped.automation_deleteMany;
    
  }
  @override
  int get hashCode => automation_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automation_deleteMany'] = nativeToJson<int>(automation_deleteMany);
    return json;
  }

  DeleteAutomationData({
    required this.automation_deleteMany,
  });
}

@immutable
class DeleteAutomationVariables {
  final String workspaceId;
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteAutomationVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteAutomationVariables otherTyped = other as DeleteAutomationVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  DeleteAutomationVariables({
    required this.workspaceId,
    required this.id,
  });
}

