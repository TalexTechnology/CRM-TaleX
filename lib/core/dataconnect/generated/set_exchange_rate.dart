part of 'crm.dart';

class SetExchangeRateVariablesBuilder {
  String workspaceId;
  double copPerUsd;

  final FirebaseDataConnect _dataConnect;
  SetExchangeRateVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.copPerUsd,});
  Deserializer<SetExchangeRateData> dataDeserializer = (dynamic json)  => SetExchangeRateData.fromJson(jsonDecode(json));
  Serializer<SetExchangeRateVariables> varsSerializer = (SetExchangeRateVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetExchangeRateData, SetExchangeRateVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetExchangeRateData, SetExchangeRateVariables> ref() {
    SetExchangeRateVariables vars= SetExchangeRateVariables(workspaceId: workspaceId,copPerUsd: copPerUsd,);
    return _dataConnect.mutation("SetExchangeRate", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetExchangeRateWorkspaceUpdate {
  final String id;
  SetExchangeRateWorkspaceUpdate.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetExchangeRateWorkspaceUpdate otherTyped = other as SetExchangeRateWorkspaceUpdate;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  SetExchangeRateWorkspaceUpdate({
    required this.id,
  });
}

@immutable
class SetExchangeRateData {
  final SetExchangeRateWorkspaceUpdate? workspace_update;
  SetExchangeRateData.fromJson(dynamic json):
  
  workspace_update = json['workspace_update'] == null ? null : SetExchangeRateWorkspaceUpdate.fromJson(json['workspace_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetExchangeRateData otherTyped = other as SetExchangeRateData;
    return workspace_update == otherTyped.workspace_update;
    
  }
  @override
  int get hashCode => workspace_update.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (workspace_update != null) {
      json['workspace_update'] = workspace_update!.toJson();
    }
    return json;
  }

  SetExchangeRateData({
    this.workspace_update,
  });
}

@immutable
class SetExchangeRateVariables {
  final String workspaceId;
  final double copPerUsd;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetExchangeRateVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  copPerUsd = nativeFromJson<double>(json['copPerUsd']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetExchangeRateVariables otherTyped = other as SetExchangeRateVariables;
    return workspaceId == otherTyped.workspaceId && 
    copPerUsd == otherTyped.copPerUsd;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, copPerUsd.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['copPerUsd'] = nativeToJson<double>(copPerUsd);
    return json;
  }

  SetExchangeRateVariables({
    required this.workspaceId,
    required this.copPerUsd,
  });
}

