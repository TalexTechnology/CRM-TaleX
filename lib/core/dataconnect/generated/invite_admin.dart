part of 'crm.dart';

class InviteAdminVariablesBuilder {
  String workspaceId;
  String email;

  final FirebaseDataConnect _dataConnect;
  InviteAdminVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.email,});
  Deserializer<InviteAdminData> dataDeserializer = (dynamic json)  => InviteAdminData.fromJson(jsonDecode(json));
  Serializer<InviteAdminVariables> varsSerializer = (InviteAdminVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<InviteAdminData, InviteAdminVariables>> execute() {
    return ref().execute();
  }

  MutationRef<InviteAdminData, InviteAdminVariables> ref() {
    InviteAdminVariables vars= InviteAdminVariables(workspaceId: workspaceId,email: email,);
    return _dataConnect.mutation("InviteAdmin", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class InviteAdminInvitationUpsert {
  final String workspaceId;
  final String email;
  InviteAdminInvitationUpsert.fromJson(dynamic json):
  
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

    final InviteAdminInvitationUpsert otherTyped = other as InviteAdminInvitationUpsert;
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

  InviteAdminInvitationUpsert({
    required this.workspaceId,
    required this.email,
  });
}

@immutable
class InviteAdminData {
  final InviteAdminInvitationUpsert invitation_upsert;
  InviteAdminData.fromJson(dynamic json):
  
  invitation_upsert = InviteAdminInvitationUpsert.fromJson(json['invitation_upsert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final InviteAdminData otherTyped = other as InviteAdminData;
    return invitation_upsert == otherTyped.invitation_upsert;
    
  }
  @override
  int get hashCode => invitation_upsert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['invitation_upsert'] = invitation_upsert.toJson();
    return json;
  }

  InviteAdminData({
    required this.invitation_upsert,
  });
}

@immutable
class InviteAdminVariables {
  final String workspaceId;
  final String email;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  InviteAdminVariables.fromJson(Map<String, dynamic> json):
  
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

    final InviteAdminVariables otherTyped = other as InviteAdminVariables;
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

  InviteAdminVariables({
    required this.workspaceId,
    required this.email,
  });
}

