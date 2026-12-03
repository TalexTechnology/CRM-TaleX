part of 'crm.dart';

class RevokeInvitationVariablesBuilder {
  String workspaceId;
  String email;

  final FirebaseDataConnect _dataConnect;
  RevokeInvitationVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.email,});
  Deserializer<RevokeInvitationData> dataDeserializer = (dynamic json)  => RevokeInvitationData.fromJson(jsonDecode(json));
  Serializer<RevokeInvitationVariables> varsSerializer = (RevokeInvitationVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<RevokeInvitationData, RevokeInvitationVariables>> execute() {
    return ref().execute();
  }

  MutationRef<RevokeInvitationData, RevokeInvitationVariables> ref() {
    RevokeInvitationVariables vars= RevokeInvitationVariables(workspaceId: workspaceId,email: email,);
    return _dataConnect.mutation("RevokeInvitation", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class RevokeInvitationInvitationDelete {
  final String workspaceId;
  final String email;
  RevokeInvitationInvitationDelete.fromJson(dynamic json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  email = nativeFromJson<String>(json['email']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RevokeInvitationInvitationDelete otherTyped = other as RevokeInvitationInvitationDelete;
    return workspaceId == otherTyped.workspaceId && 
    email == otherTyped.email;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, email.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['email'] = nativeToJson<String>(email);
    return json;
  }

  RevokeInvitationInvitationDelete({
    required this.workspaceId,
    required this.email,
  });
}

@immutable
class RevokeInvitationData {
  final RevokeInvitationInvitationDelete? invitation_delete;
  RevokeInvitationData.fromJson(dynamic json):
  
  invitation_delete = json['invitation_delete'] == null ? null : RevokeInvitationInvitationDelete.fromJson(json['invitation_delete']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RevokeInvitationData otherTyped = other as RevokeInvitationData;
    return invitation_delete == otherTyped.invitation_delete;
    
  }
  @override
  int get hashCode => invitation_delete.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (invitation_delete != null) {
      json['invitation_delete'] = invitation_delete!.toJson();
    }
    return json;
  }

  RevokeInvitationData({
    this.invitation_delete,
  });
}

@immutable
class RevokeInvitationVariables {
  final String workspaceId;
  final String email;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  RevokeInvitationVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  email = nativeFromJson<String>(json['email']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RevokeInvitationVariables otherTyped = other as RevokeInvitationVariables;
    return workspaceId == otherTyped.workspaceId && 
    email == otherTyped.email;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, email.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['email'] = nativeToJson<String>(email);
    return json;
  }

  RevokeInvitationVariables({
    required this.workspaceId,
    required this.email,
  });
}

