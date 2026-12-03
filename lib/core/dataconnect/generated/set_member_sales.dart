part of 'crm.dart';

class SetMemberSalesVariablesBuilder {
  String workspaceId;
  String userId;

  final FirebaseDataConnect _dataConnect;
  SetMemberSalesVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.userId,});
  Deserializer<SetMemberSalesData> dataDeserializer = (dynamic json)  => SetMemberSalesData.fromJson(jsonDecode(json));
  Serializer<SetMemberSalesVariables> varsSerializer = (SetMemberSalesVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetMemberSalesData, SetMemberSalesVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetMemberSalesData, SetMemberSalesVariables> ref() {
    SetMemberSalesVariables vars= SetMemberSalesVariables(workspaceId: workspaceId,userId: userId,);
    return _dataConnect.mutation("SetMemberSales", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetMemberSalesWorkspaceMemberUpdate {
  final String workspaceId;
  final String userId;
  SetMemberSalesWorkspaceMemberUpdate.fromJson(dynamic json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  userId = nativeFromJson<String>(json['userId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMemberSalesWorkspaceMemberUpdate otherTyped = other as SetMemberSalesWorkspaceMemberUpdate;
    return workspaceId == otherTyped.workspaceId && 
    userId == otherTyped.userId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, userId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['userId'] = nativeToJson<String>(userId);
    return json;
  }

  SetMemberSalesWorkspaceMemberUpdate({
    required this.workspaceId,
    required this.userId,
  });
}

@immutable
class SetMemberSalesData {
  final SetMemberSalesWorkspaceMemberUpdate? workspaceMember_update;
  SetMemberSalesData.fromJson(dynamic json):
  
  workspaceMember_update = json['workspaceMember_update'] == null ? null : SetMemberSalesWorkspaceMemberUpdate.fromJson(json['workspaceMember_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMemberSalesData otherTyped = other as SetMemberSalesData;
    return workspaceMember_update == otherTyped.workspaceMember_update;
    
  }
  @override
  int get hashCode => workspaceMember_update.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (workspaceMember_update != null) {
      json['workspaceMember_update'] = workspaceMember_update!.toJson();
    }
    return json;
  }

  SetMemberSalesData({
    this.workspaceMember_update,
  });
}

@immutable
class SetMemberSalesVariables {
  final String workspaceId;
  final String userId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetMemberSalesVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  userId = nativeFromJson<String>(json['userId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMemberSalesVariables otherTyped = other as SetMemberSalesVariables;
    return workspaceId == otherTyped.workspaceId && 
    userId == otherTyped.userId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, userId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['userId'] = nativeToJson<String>(userId);
    return json;
  }

  SetMemberSalesVariables({
    required this.workspaceId,
    required this.userId,
  });
}

