part of 'crm.dart';

class AcceptInvitationVariablesBuilder {
  String workspaceId;
  MemberRole role;
  String displayName;

  final FirebaseDataConnect _dataConnect;
  AcceptInvitationVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.role,required  this.displayName,});
  Deserializer<AcceptInvitationData> dataDeserializer = (dynamic json)  => AcceptInvitationData.fromJson(jsonDecode(json));
  Serializer<AcceptInvitationVariables> varsSerializer = (AcceptInvitationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AcceptInvitationData, AcceptInvitationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AcceptInvitationData, AcceptInvitationVariables> ref() {
    AcceptInvitationVariables vars= AcceptInvitationVariables(workspaceId: workspaceId,role: role,displayName: displayName,);
    return _dataConnect.mutation("AcceptInvitation", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class AcceptInvitationUserUpsert {
  final String id;
  AcceptInvitationUserUpsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AcceptInvitationUserUpsert otherTyped = other as AcceptInvitationUserUpsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  AcceptInvitationUserUpsert({
    required this.id,
  });
}

@immutable
class AcceptInvitationWorkspaceMemberUpsert {
  final String workspaceId;
  final String userId;
  AcceptInvitationWorkspaceMemberUpsert.fromJson(dynamic json):
  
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

    final AcceptInvitationWorkspaceMemberUpsert otherTyped = other as AcceptInvitationWorkspaceMemberUpsert;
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

  AcceptInvitationWorkspaceMemberUpsert({
    required this.workspaceId,
    required this.userId,
  });
}

@immutable
class AcceptInvitationData {
  final AcceptInvitationUserUpsert user_upsert;
  final AcceptInvitationWorkspaceMemberUpsert workspaceMember_upsert;
  final int invitation_deleteMany;
  AcceptInvitationData.fromJson(dynamic json):
  
  user_upsert = AcceptInvitationUserUpsert.fromJson(json['user_upsert']),
  workspaceMember_upsert = AcceptInvitationWorkspaceMemberUpsert.fromJson(json['workspaceMember_upsert']),
  invitation_deleteMany = nativeFromJson<int>(json['invitation_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AcceptInvitationData otherTyped = other as AcceptInvitationData;
    return user_upsert == otherTyped.user_upsert && 
    workspaceMember_upsert == otherTyped.workspaceMember_upsert && 
    invitation_deleteMany == otherTyped.invitation_deleteMany;
    
  }
  @override
  int get hashCode => Object.hashAll([user_upsert.hashCode, workspaceMember_upsert.hashCode, invitation_deleteMany.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['user_upsert'] = user_upsert.toJson();
    json['workspaceMember_upsert'] = workspaceMember_upsert.toJson();
    json['invitation_deleteMany'] = nativeToJson<int>(invitation_deleteMany);
    return json;
  }

  AcceptInvitationData({
    required this.user_upsert,
    required this.workspaceMember_upsert,
    required this.invitation_deleteMany,
  });
}

@immutable
class AcceptInvitationVariables {
  final String workspaceId;
  final MemberRole role;
  final String displayName;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AcceptInvitationVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  role = MemberRole.values.byName(json['role']),
  displayName = nativeFromJson<String>(json['displayName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AcceptInvitationVariables otherTyped = other as AcceptInvitationVariables;
    return workspaceId == otherTyped.workspaceId && 
    role == otherTyped.role && 
    displayName == otherTyped.displayName;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, role.hashCode, displayName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['role'] = 
    role.name
    ;
    json['displayName'] = nativeToJson<String>(displayName);
    return json;
  }

  AcceptInvitationVariables({
    required this.workspaceId,
    required this.role,
    required this.displayName,
  });
}

