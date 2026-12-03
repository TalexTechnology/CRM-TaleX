part of 'crm.dart';

class MyInvitationsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  MyInvitationsVariablesBuilder(this._dataConnect, );
  Deserializer<MyInvitationsData> dataDeserializer = (dynamic json)  => MyInvitationsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<MyInvitationsData, void>> execute() {
    return ref().execute();
  }

  QueryRef<MyInvitationsData, void> ref() {
    
    return _dataConnect.query("MyInvitations", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class MyInvitationsInvitations {
  final EnumValue<MemberRole> role;
  final MyInvitationsInvitationsWorkspace workspace;
  final MyInvitationsInvitationsInvitedBy? invitedBy;
  MyInvitationsInvitations.fromJson(dynamic json):
  
  role = memberRoleDeserializer(json['role']),
  workspace = MyInvitationsInvitationsWorkspace.fromJson(json['workspace']),
  invitedBy = json['invitedBy'] == null ? null : MyInvitationsInvitationsInvitedBy.fromJson(json['invitedBy']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyInvitationsInvitations otherTyped = other as MyInvitationsInvitations;
    return role == otherTyped.role && 
    workspace == otherTyped.workspace && 
    invitedBy == otherTyped.invitedBy;
    
  }
  @override
  int get hashCode => Object.hashAll([role.hashCode, workspace.hashCode, invitedBy.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['role'] = 
    memberRoleSerializer(role)
    ;
    json['workspace'] = workspace.toJson();
    if (invitedBy != null) {
      json['invitedBy'] = invitedBy!.toJson();
    }
    return json;
  }

  MyInvitationsInvitations({
    required this.role,
    required this.workspace,
    this.invitedBy,
  });
}

@immutable
class MyInvitationsInvitationsWorkspace {
  final String id;
  final String name;
  MyInvitationsInvitationsWorkspace.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyInvitationsInvitationsWorkspace otherTyped = other as MyInvitationsInvitationsWorkspace;
    return id == otherTyped.id && 
    name == otherTyped.name;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    return json;
  }

  MyInvitationsInvitationsWorkspace({
    required this.id,
    required this.name,
  });
}

@immutable
class MyInvitationsInvitationsInvitedBy {
  final String displayName;
  MyInvitationsInvitationsInvitedBy.fromJson(dynamic json):
  
  displayName = nativeFromJson<String>(json['displayName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyInvitationsInvitationsInvitedBy otherTyped = other as MyInvitationsInvitationsInvitedBy;
    return displayName == otherTyped.displayName;
    
  }
  @override
  int get hashCode => displayName.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['displayName'] = nativeToJson<String>(displayName);
    return json;
  }

  MyInvitationsInvitationsInvitedBy({
    required this.displayName,
  });
}

@immutable
class MyInvitationsData {
  final List<MyInvitationsInvitations> invitations;
  MyInvitationsData.fromJson(dynamic json):
  
  invitations = (json['invitations'] as List<dynamic>)
        .map((e) => MyInvitationsInvitations.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyInvitationsData otherTyped = other as MyInvitationsData;
    return invitations == otherTyped.invitations;
    
  }
  @override
  int get hashCode => invitations.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['invitations'] = invitations.map((e) => e.toJson()).toList();
    return json;
  }

  MyInvitationsData({
    required this.invitations,
  });
}

