part of 'crm.dart';

class MoveOpportunityVariablesBuilder {
  String workspaceId;
  String id;
  String stageId;

  final FirebaseDataConnect _dataConnect;
  MoveOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.stageId,});
  Deserializer<MoveOpportunityData> dataDeserializer = (dynamic json)  => MoveOpportunityData.fromJson(jsonDecode(json));
  Serializer<MoveOpportunityVariables> varsSerializer = (MoveOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<MoveOpportunityData, MoveOpportunityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<MoveOpportunityData, MoveOpportunityVariables> ref() {
    MoveOpportunityVariables vars= MoveOpportunityVariables(workspaceId: workspaceId,id: id,stageId: stageId,);
    return _dataConnect.mutation("MoveOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class MoveOpportunityData {
  final int opportunity_updateMany;
  MoveOpportunityData.fromJson(dynamic json):
  
  opportunity_updateMany = nativeFromJson<int>(json['opportunity_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MoveOpportunityData otherTyped = other as MoveOpportunityData;
    return opportunity_updateMany == otherTyped.opportunity_updateMany;
    
  }
  @override
  int get hashCode => opportunity_updateMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunity_updateMany'] = nativeToJson<int>(opportunity_updateMany);
    return json;
  }

  MoveOpportunityData({
    required this.opportunity_updateMany,
  });
}

@immutable
class MoveOpportunityVariables {
  final String workspaceId;
  final String id;
  final String stageId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  MoveOpportunityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  stageId = nativeFromJson<String>(json['stageId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MoveOpportunityVariables otherTyped = other as MoveOpportunityVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    stageId == otherTyped.stageId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, stageId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['stageId'] = nativeToJson<String>(stageId);
    return json;
  }

  MoveOpportunityVariables({
    required this.workspaceId,
    required this.id,
    required this.stageId,
  });
}

