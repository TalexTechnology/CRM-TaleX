part of 'crm.dart';

class AddActivityVariablesBuilder {
  String workspaceId;
  String opportunityId;
  ActivityType type;
  String text;
  Optional<String> _fromStageId = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _toStageId = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _automationId = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _automationName = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;  AddActivityVariablesBuilder fromStageId(String? t) {
   _fromStageId.value = t;
   return this;
  }
  AddActivityVariablesBuilder toStageId(String? t) {
   _toStageId.value = t;
   return this;
  }
  AddActivityVariablesBuilder automationId(String? t) {
   _automationId.value = t;
   return this;
  }
  AddActivityVariablesBuilder automationName(String? t) {
   _automationName.value = t;
   return this;
  }

  AddActivityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.opportunityId,required  this.type,required  this.text,});
  Deserializer<AddActivityData> dataDeserializer = (dynamic json)  => AddActivityData.fromJson(jsonDecode(json));
  Serializer<AddActivityVariables> varsSerializer = (AddActivityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AddActivityData, AddActivityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AddActivityData, AddActivityVariables> ref() {
    AddActivityVariables vars= AddActivityVariables(workspaceId: workspaceId,opportunityId: opportunityId,type: type,text: text,fromStageId: _fromStageId,toStageId: _toStageId,automationId: _automationId,automationName: _automationName,);
    return _dataConnect.mutation("AddActivity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class AddActivityOpportunityActivityInsert {
  final String id;
  AddActivityOpportunityActivityInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddActivityOpportunityActivityInsert otherTyped = other as AddActivityOpportunityActivityInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  AddActivityOpportunityActivityInsert({
    required this.id,
  });
}

@immutable
class AddActivityData {
  final AddActivityOpportunityActivityInsert opportunityActivity_insert;
  AddActivityData.fromJson(dynamic json):
  
  opportunityActivity_insert = AddActivityOpportunityActivityInsert.fromJson(json['opportunityActivity_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddActivityData otherTyped = other as AddActivityData;
    return opportunityActivity_insert == otherTyped.opportunityActivity_insert;
    
  }
  @override
  int get hashCode => opportunityActivity_insert.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunityActivity_insert'] = opportunityActivity_insert.toJson();
    return json;
  }

  AddActivityData({
    required this.opportunityActivity_insert,
  });
}

@immutable
class AddActivityVariables {
  final String workspaceId;
  final String opportunityId;
  final ActivityType type;
  final String text;
  late final Optional<String>fromStageId;
  late final Optional<String>toStageId;
  late final Optional<String>automationId;
  late final Optional<String>automationName;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  AddActivityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  opportunityId = nativeFromJson<String>(json['opportunityId']),
  type = ActivityType.values.byName(json['type']),
  text = nativeFromJson<String>(json['text']) {
  
  
  
  
  
  
    fromStageId = Optional.optional(nativeFromJson, nativeToJson);
    fromStageId.value = json['fromStageId'] == null ? null : nativeFromJson<String>(json['fromStageId']);
  
  
    toStageId = Optional.optional(nativeFromJson, nativeToJson);
    toStageId.value = json['toStageId'] == null ? null : nativeFromJson<String>(json['toStageId']);
  
  
    automationId = Optional.optional(nativeFromJson, nativeToJson);
    automationId.value = json['automationId'] == null ? null : nativeFromJson<String>(json['automationId']);
  
  
    automationName = Optional.optional(nativeFromJson, nativeToJson);
    automationName.value = json['automationName'] == null ? null : nativeFromJson<String>(json['automationName']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final AddActivityVariables otherTyped = other as AddActivityVariables;
    return workspaceId == otherTyped.workspaceId && 
    opportunityId == otherTyped.opportunityId && 
    type == otherTyped.type && 
    text == otherTyped.text && 
    fromStageId == otherTyped.fromStageId && 
    toStageId == otherTyped.toStageId && 
    automationId == otherTyped.automationId && 
    automationName == otherTyped.automationName;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, opportunityId.hashCode, type.hashCode, text.hashCode, fromStageId.hashCode, toStageId.hashCode, automationId.hashCode, automationName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['opportunityId'] = nativeToJson<String>(opportunityId);
    json['type'] = 
    type.name
    ;
    json['text'] = nativeToJson<String>(text);
    if(fromStageId.state == OptionalState.set) {
      json['fromStageId'] = fromStageId.toJson();
    }
    if(toStageId.state == OptionalState.set) {
      json['toStageId'] = toStageId.toJson();
    }
    if(automationId.state == OptionalState.set) {
      json['automationId'] = automationId.toJson();
    }
    if(automationName.state == OptionalState.set) {
      json['automationName'] = automationName.toJson();
    }
    return json;
  }

  AddActivityVariables({
    required this.workspaceId,
    required this.opportunityId,
    required this.type,
    required this.text,
    required this.fromStageId,
    required this.toStageId,
    required this.automationId,
    required this.automationName,
  });
}

