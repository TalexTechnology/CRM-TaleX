part of 'crm.dart';

class InviteSalesVariablesBuilder {
  String workspaceId;
  String email;

  final FirebaseDataConnect _dataConnect;
  InviteSalesVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.email,});
  Deserializer<InviteSalesData> dataDeserializer = (dynamic json)  => InviteSalesData.fromJson(jsonDecode(json));
  Serializer<InviteSalesVariables> varsSerializer = (InviteSalesVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<InviteSalesData, InviteSalesVariables>> execute() {
    return ref().execute();
  }

  MutationRef<InviteSalesData, InviteSalesVariables> ref() {
    InviteSalesVariables vars= InviteSalesVariables(workspaceId: workspaceId,email: email,);
    return _dataConnect.mutation("InviteSales", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class InviteSalesInvitationUpsert {
  final String workspaceId;
  final String email;
  InviteSalesInvitationUpsert.fromJson(dynamic json):
  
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

    final InviteSalesInvitationUpsert otherTyped = other as InviteSalesInvitationUpsert;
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

  InviteSalesInvitationUpsert({
    required this.workspaceId,
    required this.email,
  });
}

@immutable
class InviteSalesData {
  final InviteSalesInvitationUpsert invitation_upsert;
  InviteSalesData.fromJson(dynamic json):
  
  invitation_upsert = InviteSalesInvitationUpsert.fromJson(json['invitation_upsert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final InviteSalesData otherTyped = other as InviteSalesData;
    return invitation_upsert == otherTyped.invitation_upsert;
    
  }
  @override
  int get hashCode => invitation_upsert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['invitation_upsert'] = invitation_upsert.toJson();
    return json;
  }

  InviteSalesData({
    required this.invitation_upsert,
  });
}

@immutable
class InviteSalesVariables {
  final String workspaceId;
  final String email;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  InviteSalesVariables.fromJson(Map<String, dynamic> json):
  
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

    final InviteSalesVariables otherTyped = other as InviteSalesVariables;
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

  InviteSalesVariables({
    required this.workspaceId,
    required this.email,
  });
}

