part of 'crm.dart';

class MyWorkspacesVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  MyWorkspacesVariablesBuilder(this._dataConnect, );
  Deserializer<MyWorkspacesData> dataDeserializer = (dynamic json)  => MyWorkspacesData.fromJson(jsonDecode(json));
  
  Future<QueryResult<MyWorkspacesData, void>> execute() {
    return ref().execute();
  }

  QueryRef<MyWorkspacesData, void> ref() {
    
    return _dataConnect.query("MyWorkspaces", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class MyWorkspacesWorkspaceMembers {
  final EnumValue<MemberRole> role;
  final MyWorkspacesWorkspaceMembersWorkspace workspace;
  MyWorkspacesWorkspaceMembers.fromJson(dynamic json):
  
  role = memberRoleDeserializer(json['role']),
  workspace = MyWorkspacesWorkspaceMembersWorkspace.fromJson(json['workspace']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyWorkspacesWorkspaceMembers otherTyped = other as MyWorkspacesWorkspaceMembers;
    return role == otherTyped.role && 
    workspace == otherTyped.workspace;
    
  }
  @override
  int get hashCode => Object.hashAll([role.hashCode, workspace.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['role'] = 
    memberRoleSerializer(role)
    ;
    json['workspace'] = workspace.toJson();
    return json;
  }

  MyWorkspacesWorkspaceMembers({
    required this.role,
    required this.workspace,
  });
}

@immutable
class MyWorkspacesWorkspaceMembersWorkspace {
  final String id;
  final String name;
  final double copPerUsd;
  MyWorkspacesWorkspaceMembersWorkspace.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  copPerUsd = nativeFromJson<double>(json['copPerUsd']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyWorkspacesWorkspaceMembersWorkspace otherTyped = other as MyWorkspacesWorkspaceMembersWorkspace;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    copPerUsd == otherTyped.copPerUsd;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, copPerUsd.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['copPerUsd'] = nativeToJson<double>(copPerUsd);
    return json;
  }

  MyWorkspacesWorkspaceMembersWorkspace({
    required this.id,
    required this.name,
    required this.copPerUsd,
  });
}

@immutable
class MyWorkspacesData {
  final List<MyWorkspacesWorkspaceMembers> workspaceMembers;
  MyWorkspacesData.fromJson(dynamic json):
  
  workspaceMembers = (json['workspaceMembers'] as List<dynamic>)
        .map((e) => MyWorkspacesWorkspaceMembers.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyWorkspacesData otherTyped = other as MyWorkspacesData;
    return workspaceMembers == otherTyped.workspaceMembers;
    
  }
  @override
  int get hashCode => workspaceMembers.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceMembers'] = workspaceMembers.map((e) => e.toJson()).toList();
    return json;
  }

  MyWorkspacesData({
    required this.workspaceMembers,
  });
}

