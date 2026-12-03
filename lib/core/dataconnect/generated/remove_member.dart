part of 'crm.dart';

class RemoveMemberVariablesBuilder {
  String workspaceId;
  String userId;

  final FirebaseDataConnect _dataConnect;
  RemoveMemberVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.userId,});
  Deserializer<RemoveMemberData> dataDeserializer = (dynamic json)  => RemoveMemberData.fromJson(jsonDecode(json));
  Serializer<RemoveMemberVariables> varsSerializer = (RemoveMemberVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<RemoveMemberData, RemoveMemberVariables>> execute() {
    return ref().execute();
  }

  MutationRef<RemoveMemberData, RemoveMemberVariables> ref() {
    RemoveMemberVariables vars= RemoveMemberVariables(workspaceId: workspaceId,userId: userId,);
    return _dataConnect.mutation("RemoveMember", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class RemoveMemberWorkspaceMemberDelete {
  final String workspaceId;
  final String userId;
  RemoveMemberWorkspaceMemberDelete.fromJson(dynamic json):
  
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

    final RemoveMemberWorkspaceMemberDelete otherTyped = other as RemoveMemberWorkspaceMemberDelete;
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

  RemoveMemberWorkspaceMemberDelete({
    required this.workspaceId,
    required this.userId,
  });
}

@immutable
class RemoveMemberData {
  final RemoveMemberWorkspaceMemberDelete? workspaceMember_delete;
  RemoveMemberData.fromJson(dynamic json):
  
  workspaceMember_delete = json['workspaceMember_delete'] == null ? null : RemoveMemberWorkspaceMemberDelete.fromJson(json['workspaceMember_delete']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final RemoveMemberData otherTyped = other as RemoveMemberData;
    return workspaceMember_delete == otherTyped.workspaceMember_delete;
    
  }
  @override
  int get hashCode => workspaceMember_delete.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (workspaceMember_delete != null) {
      json['workspaceMember_delete'] = workspaceMember_delete!.toJson();
    }
    return json;
  }

  RemoveMemberData({
    this.workspaceMember_delete,
  });
}

@immutable
class RemoveMemberVariables {
  final String workspaceId;
  final String userId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  RemoveMemberVariables.fromJson(Map<String, dynamic> json):
  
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

    final RemoveMemberVariables otherTyped = other as RemoveMemberVariables;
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

  RemoveMemberVariables({
    required this.workspaceId,
    required this.userId,
  });
}

