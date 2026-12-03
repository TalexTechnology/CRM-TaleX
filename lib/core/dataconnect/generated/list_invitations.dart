part of 'crm.dart';

class ListInvitationsVariablesBuilder {
  String workspaceId;

  final FirebaseDataConnect _dataConnect;
  ListInvitationsVariablesBuilder(this._dataConnect, {required  this.workspaceId,});
  Deserializer<ListInvitationsData> dataDeserializer = (dynamic json)  => ListInvitationsData.fromJson(jsonDecode(json));
  Serializer<ListInvitationsVariables> varsSerializer = (ListInvitationsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListInvitationsData, ListInvitationsVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListInvitationsData, ListInvitationsVariables> ref() {
    ListInvitationsVariables vars= ListInvitationsVariables(workspaceId: workspaceId,);
    return _dataConnect.query("ListInvitations", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListInvitationsInvitations {
  final String email;
  final EnumValue<MemberRole> role;
  final Timestamp createdAt;
  ListInvitationsInvitations.fromJson(dynamic json):
  
  email = nativeFromJson<String>(json['email']),
  role = memberRoleDeserializer(json['role']),
  createdAt = Timestamp.fromJson(json['createdAt']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListInvitationsInvitations otherTyped = other as ListInvitationsInvitations;
    return email == otherTyped.email && 
    role == otherTyped.role && 
    createdAt == otherTyped.createdAt;
    
  }
  @override
  int get hashCode => Object.hashAll([email.hashCode, role.hashCode, createdAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['email'] = nativeToJson<String>(email);
    json['role'] = 
    memberRoleSerializer(role)
    ;
    json['createdAt'] = createdAt.toJson();
    return json;
  }

  ListInvitationsInvitations({
    required this.email,
    required this.role,
    required this.createdAt,
  });
}

@immutable
class ListInvitationsData {
  final List<ListInvitationsInvitations> invitations;
  ListInvitationsData.fromJson(dynamic json):
  
  invitations = (json['invitations'] as List<dynamic>)
        .map((e) => ListInvitationsInvitations.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListInvitationsData otherTyped = other as ListInvitationsData;
    return invitations == otherTyped.invitations;
    
  }
  @override
  int get hashCode => invitations.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['invitations'] = invitations.map((e) => e.toJson()).toList();
    return json;
  }

  ListInvitationsData({
    required this.invitations,
  });
}

@immutable
class ListInvitationsVariables {
  final String workspaceId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListInvitationsVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListInvitationsVariables otherTyped = other as ListInvitationsVariables;
    return workspaceId == otherTyped.workspaceId;
    
  }
  @override
  int get hashCode => workspaceId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    return json;
  }

  ListInvitationsVariables({
    required this.workspaceId,
  });
}

