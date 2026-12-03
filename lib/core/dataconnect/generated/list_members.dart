part of 'crm.dart';

class ListMembersVariablesBuilder {
  String workspaceId;

  final FirebaseDataConnect _dataConnect;
  ListMembersVariablesBuilder(this._dataConnect, {required  this.workspaceId,});
  Deserializer<ListMembersData> dataDeserializer = (dynamic json)  => ListMembersData.fromJson(jsonDecode(json));
  Serializer<ListMembersVariables> varsSerializer = (ListMembersVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListMembersData, ListMembersVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListMembersData, ListMembersVariables> ref() {
    ListMembersVariables vars= ListMembersVariables(workspaceId: workspaceId,);
    return _dataConnect.query("ListMembers", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListMembersWorkspaceMembers {
  final EnumValue<MemberRole> role;
  final Timestamp joinedAt;
  final ListMembersWorkspaceMembersUser user;
  ListMembersWorkspaceMembers.fromJson(dynamic json):
  
  role = memberRoleDeserializer(json['role']),
  joinedAt = Timestamp.fromJson(json['joinedAt']),
  user = ListMembersWorkspaceMembersUser.fromJson(json['user']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListMembersWorkspaceMembers otherTyped = other as ListMembersWorkspaceMembers;
    return role == otherTyped.role && 
    joinedAt == otherTyped.joinedAt && 
    user == otherTyped.user;
    
  }
  @override
  int get hashCode => Object.hashAll([role.hashCode, joinedAt.hashCode, user.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['role'] = 
    memberRoleSerializer(role)
    ;
    json['joinedAt'] = joinedAt.toJson();
    json['user'] = user.toJson();
    return json;
  }

  ListMembersWorkspaceMembers({
    required this.role,
    required this.joinedAt,
    required this.user,
  });
}

@immutable
class ListMembersWorkspaceMembersUser {
  final String id;
  final String displayName;
  final String email;
  ListMembersWorkspaceMembersUser.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  displayName = nativeFromJson<String>(json['displayName']),
  email = nativeFromJson<String>(json['email']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListMembersWorkspaceMembersUser otherTyped = other as ListMembersWorkspaceMembersUser;
    return id == otherTyped.id && 
    displayName == otherTyped.displayName && 
    email == otherTyped.email;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, displayName.hashCode, email.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['displayName'] = nativeToJson<String>(displayName);
    json['email'] = nativeToJson<String>(email);
    return json;
  }

  ListMembersWorkspaceMembersUser({
    required this.id,
    required this.displayName,
    required this.email,
  });
}

@immutable
class ListMembersData {
  final List<ListMembersWorkspaceMembers> workspaceMembers;
  ListMembersData.fromJson(dynamic json):
  
  workspaceMembers = (json['workspaceMembers'] as List<dynamic>)
        .map((e) => ListMembersWorkspaceMembers.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListMembersData otherTyped = other as ListMembersData;
    return workspaceMembers == otherTyped.workspaceMembers;
    
  }
  @override
  int get hashCode => workspaceMembers.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceMembers'] = workspaceMembers.map((e) => e.toJson()).toList();
    return json;
  }

  ListMembersData({
    required this.workspaceMembers,
  });
}

@immutable
class ListMembersVariables {
  final String workspaceId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListMembersVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListMembersVariables otherTyped = other as ListMembersVariables;
    return workspaceId == otherTyped.workspaceId;
    
  }
  @override
  int get hashCode => workspaceId.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    return json;
  }

  ListMembersVariables({
    required this.workspaceId,
  });
}

