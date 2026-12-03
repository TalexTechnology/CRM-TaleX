part of 'crm.dart';

class AssignOpportunityVariablesBuilder {
  String workspaceId;
  String id;
  String ownerId;

  final FirebaseDataConnect _dataConnect;
  AssignOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.ownerId,});
  Deserializer<AssignOpportunityData> dataDeserializer = (dynamic json)  => AssignOpportunityData.fromJson(jsonDecode(json));
  Serializer<AssignOpportunityVariables> varsSerializer = (AssignOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AssignOpportunityData, AssignOpportunityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AssignOpportunityData, AssignOpportunityVariables> ref() {
    AssignOpportunityVariables vars= AssignOpportunityVariables(workspaceId: workspaceId,id: id,ownerId: ownerId,);
    return _dataConnect.mutation("AssignOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class AssignOpportunityData {
  final int opportunity_updateMany;
  AssignOpportunityData.fromJson(dynamic json):
  
  opportunity_updateMany = nativeFromJson<int>(json['opportunity_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AssignOpportunityData otherTyped = other as AssignOpportunityData;
    return opportunity_updateMany == otherTyped.opportunity_updateMany;
    
  }
  @override
  int get hashCode => opportunity_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunity_updateMany'] = nativeToJson<int>(opportunity_updateMany);
    return json;
  }

  AssignOpportunityData({
    required this.opportunity_updateMany,
  });
}

@immutable
class AssignOpportunityVariables {
  final String workspaceId;
  final String id;
  final String ownerId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AssignOpportunityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  ownerId = nativeFromJson<String>(json['ownerId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AssignOpportunityVariables otherTyped = other as AssignOpportunityVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    ownerId == otherTyped.ownerId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, ownerId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['ownerId'] = nativeToJson<String>(ownerId);
    return json;
  }

  AssignOpportunityVariables({
    required this.workspaceId,
    required this.id,
    required this.ownerId,
  });
}

