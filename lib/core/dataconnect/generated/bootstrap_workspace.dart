part of 'crm.dart';

class BootstrapWorkspaceVariablesBuilder {
  String workspaceId;
  String workspaceName;
  String displayName;
  String email;

  final FirebaseDataConnect _dataConnect;
  BootstrapWorkspaceVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.workspaceName,required  this.displayName,required  this.email,});
  Deserializer<BootstrapWorkspaceData> dataDeserializer = (dynamic json)  => BootstrapWorkspaceData.fromJson(jsonDecode(json));
  Serializer<BootstrapWorkspaceVariables> varsSerializer = (BootstrapWorkspaceVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<BootstrapWorkspaceData, BootstrapWorkspaceVariables>> execute() {
    return ref().execute();
  }

  MutationRef<BootstrapWorkspaceData, BootstrapWorkspaceVariables> ref() {
    BootstrapWorkspaceVariables vars= BootstrapWorkspaceVariables(workspaceId: workspaceId,workspaceName: workspaceName,displayName: displayName,email: email,);
    return _dataConnect.mutation("BootstrapWorkspace", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class BootstrapWorkspaceUserUpsert {
  final String id;
  BootstrapWorkspaceUserUpsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BootstrapWorkspaceUserUpsert otherTyped = other as BootstrapWorkspaceUserUpsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  BootstrapWorkspaceUserUpsert({
    required this.id,
  });
}

@immutable
class BootstrapWorkspaceWorkspaceInsert {
  final String id;
  BootstrapWorkspaceWorkspaceInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BootstrapWorkspaceWorkspaceInsert otherTyped = other as BootstrapWorkspaceWorkspaceInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  BootstrapWorkspaceWorkspaceInsert({
    required this.id,
  });
}

@immutable
class BootstrapWorkspaceWorkspaceMemberInsert {
  final String workspaceId;
  final String userId;
  BootstrapWorkspaceWorkspaceMemberInsert.fromJson(dynamic json):
  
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

    final BootstrapWorkspaceWorkspaceMemberInsert otherTyped = other as BootstrapWorkspaceWorkspaceMemberInsert;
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

  BootstrapWorkspaceWorkspaceMemberInsert({
    required this.workspaceId,
    required this.userId,
  });
}

@immutable
class BootstrapWorkspaceData {
  final BootstrapWorkspaceUserUpsert user_upsert;
  final BootstrapWorkspaceWorkspaceInsert workspace_insert;
  final BootstrapWorkspaceWorkspaceMemberInsert workspaceMember_insert;
  BootstrapWorkspaceData.fromJson(dynamic json):
  
  user_upsert = BootstrapWorkspaceUserUpsert.fromJson(json['user_upsert']),
  workspace_insert = BootstrapWorkspaceWorkspaceInsert.fromJson(json['workspace_insert']),
  workspaceMember_insert = BootstrapWorkspaceWorkspaceMemberInsert.fromJson(json['workspaceMember_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final BootstrapWorkspaceData otherTyped = other as BootstrapWorkspaceData;
    return user_upsert == otherTyped.user_upsert && 
    workspace_insert == otherTyped.workspace_insert && 
    workspaceMember_insert == otherTyped.workspaceMember_insert;
    
  }
  @override
  int get hashCode => Object.hashAll([user_upsert.hashCode, workspace_insert.hashCode, workspaceMember_insert.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['user_upsert'] = user_upsert.toJson();
    json['workspace_insert'] = workspace_insert.toJson();
    json['workspaceMember_insert'] = workspaceMember_insert.toJson();
    return json;
  }

  BootstrapWorkspaceData({
    required this.user_upsert,
    required this.workspace_insert,
    required this.workspaceMember_insert,
  });
}

@immutable
class BootstrapWorkspaceVariables {
  final String workspaceId;
  final String workspaceName;
  final String displayName;
  final String email;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  BootstrapWorkspaceVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  workspaceName = nativeFromJson<String>(json['workspaceName']),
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

    final BootstrapWorkspaceVariables otherTyped = other as BootstrapWorkspaceVariables;
    return workspaceId == otherTyped.workspaceId && 
    workspaceName == otherTyped.workspaceName && 
    displayName == otherTyped.displayName && 
    email == otherTyped.email;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, workspaceName.hashCode, displayName.hashCode, email.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['workspaceName'] = nativeToJson<String>(workspaceName);
    json['displayName'] = nativeToJson<String>(displayName);
    json['email'] = nativeToJson<String>(email);
    return json;
  }

  BootstrapWorkspaceVariables({
    required this.workspaceId,
    required this.workspaceName,
    required this.displayName,
    required this.email,
  });
}

