part of 'crm.dart';

class DeleteOpportunityVariablesBuilder {
  String workspaceId;
  String id;

  final FirebaseDataConnect _dataConnect;
  DeleteOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,});
  Deserializer<DeleteOpportunityData> dataDeserializer = (dynamic json)  => DeleteOpportunityData.fromJson(jsonDecode(json));
  Serializer<DeleteOpportunityVariables> varsSerializer = (DeleteOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<DeleteOpportunityData, DeleteOpportunityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<DeleteOpportunityData, DeleteOpportunityVariables> ref() {
    DeleteOpportunityVariables vars= DeleteOpportunityVariables(workspaceId: workspaceId,id: id,);
    return _dataConnect.mutation("DeleteOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class DeleteOpportunityData {
  final int opportunity_deleteMany;
  DeleteOpportunityData.fromJson(dynamic json):
  
  opportunity_deleteMany = nativeFromJson<int>(json['opportunity_deleteMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteOpportunityData otherTyped = other as DeleteOpportunityData;
    return opportunity_deleteMany == otherTyped.opportunity_deleteMany;
    
  }
  @override
  int get hashCode => opportunity_deleteMany.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunity_deleteMany'] = nativeToJson<int>(opportunity_deleteMany);
    return json;
  }

  DeleteOpportunityData({
    required this.opportunity_deleteMany,
  });
}

@immutable
class DeleteOpportunityVariables {
  final String workspaceId;
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  DeleteOpportunityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final DeleteOpportunityVariables otherTyped = other as DeleteOpportunityVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  DeleteOpportunityVariables({
    required this.workspaceId,
    required this.id,
  });
}

