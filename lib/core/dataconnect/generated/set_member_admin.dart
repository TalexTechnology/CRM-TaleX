part of 'crm.dart';

class SetMemberAdminVariablesBuilder {
  String workspaceId;
  String userId;

  final FirebaseDataConnect _dataConnect;
  SetMemberAdminVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.userId,});
  Deserializer<SetMemberAdminData> dataDeserializer = (dynamic json)  => SetMemberAdminData.fromJson(jsonDecode(json));
  Serializer<SetMemberAdminVariables> varsSerializer = (SetMemberAdminVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetMemberAdminData, SetMemberAdminVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetMemberAdminData, SetMemberAdminVariables> ref() {
    SetMemberAdminVariables vars= SetMemberAdminVariables(workspaceId: workspaceId,userId: userId,);
    return _dataConnect.mutation("SetMemberAdmin", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetMemberAdminWorkspaceMemberUpdate {
  final String workspaceId;
  final String userId;
  SetMemberAdminWorkspaceMemberUpdate.fromJson(dynamic json):
  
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

    final SetMemberAdminWorkspaceMemberUpdate otherTyped = other as SetMemberAdminWorkspaceMemberUpdate;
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

  SetMemberAdminWorkspaceMemberUpdate({
    required this.workspaceId,
    required this.userId,
  });
}

@immutable
class SetMemberAdminData {
  final SetMemberAdminWorkspaceMemberUpdate? workspaceMember_update;
  SetMemberAdminData.fromJson(dynamic json):
  
  workspaceMember_update = json['workspaceMember_update'] == null ? null : SetMemberAdminWorkspaceMemberUpdate.fromJson(json['workspaceMember_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMemberAdminData otherTyped = other as SetMemberAdminData;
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

  SetMemberAdminData({
    this.workspaceMember_update,
  });
}

@immutable
class SetMemberAdminVariables {
  final String workspaceId;
  final String userId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetMemberAdminVariables.fromJson(Map<String, dynamic> json):
  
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

    final SetMemberAdminVariables otherTyped = other as SetMemberAdminVariables;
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

  SetMemberAdminVariables({
    required this.workspaceId,
    required this.userId,
  });
}

