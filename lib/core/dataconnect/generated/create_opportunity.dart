part of 'crm.dart';

class CreateOpportunityVariablesBuilder {
  String workspaceId;
  String id;
  String contactId;
  String pipelineId;
  String stageId;
  String name;
  Optional<String> _company = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _phone = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _email = Optional.optional(nativeFromJson, nativeToJson);
  double value;
  String currency;
  String notes;

  final FirebaseDataConnect _dataConnect;  CreateOpportunityVariablesBuilder company(String? t) {
   _company.value = t;
   return this;
  }
  CreateOpportunityVariablesBuilder phone(String? t) {
   _phone.value = t;
   return this;
  }
  CreateOpportunityVariablesBuilder email(String? t) {
   _email.value = t;
   return this;
  }

  CreateOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.contactId,required  this.pipelineId,required  this.stageId,required  this.name,required  this.value,required  this.currency,required  this.notes,});
  Deserializer<CreateOpportunityData> dataDeserializer = (dynamic json)  => CreateOpportunityData.fromJson(jsonDecode(json));
  Serializer<CreateOpportunityVariables> varsSerializer = (CreateOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<CreateOpportunityData, CreateOpportunityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<CreateOpportunityData, CreateOpportunityVariables> ref() {
    CreateOpportunityVariables vars= CreateOpportunityVariables(workspaceId: workspaceId,id: id,contactId: contactId,pipelineId: pipelineId,stageId: stageId,name: name,company: _company,phone: _phone,email: _email,value: value,currency: currency,notes: notes,);
    return _dataConnect.mutation("CreateOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class CreateOpportunityContactInsert {
  final String id;
  CreateOpportunityContactInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateOpportunityContactInsert otherTyped = other as CreateOpportunityContactInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateOpportunityContactInsert({
    required this.id,
  });
}

@immutable
class CreateOpportunityOpportunityInsert {
  final String id;
  CreateOpportunityOpportunityInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateOpportunityOpportunityInsert otherTyped = other as CreateOpportunityOpportunityInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateOpportunityOpportunityInsert({
    required this.id,
  });
}

@immutable
class CreateOpportunityOpportunityActivityInsert {
  final String id;
  CreateOpportunityOpportunityActivityInsert.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateOpportunityOpportunityActivityInsert otherTyped = other as CreateOpportunityOpportunityActivityInsert;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  CreateOpportunityOpportunityActivityInsert({
    required this.id,
  });
}

@immutable
class CreateOpportunityData {
  final CreateOpportunityContactInsert contact_insert;
  final CreateOpportunityOpportunityInsert opportunity_insert;
  final CreateOpportunityOpportunityActivityInsert opportunityActivity_insert;
  CreateOpportunityData.fromJson(dynamic json):
  
  contact_insert = CreateOpportunityContactInsert.fromJson(json['contact_insert']),
  opportunity_insert = CreateOpportunityOpportunityInsert.fromJson(json['opportunity_insert']),
  opportunityActivity_insert = CreateOpportunityOpportunityActivityInsert.fromJson(json['opportunityActivity_insert']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateOpportunityData otherTyped = other as CreateOpportunityData;
    return contact_insert == otherTyped.contact_insert && 
    opportunity_insert == otherTyped.opportunity_insert && 
    opportunityActivity_insert == otherTyped.opportunityActivity_insert;
    
  }
  @override
  int get hashCode => Object.hashAll([contact_insert.hashCode, opportunity_insert.hashCode, opportunityActivity_insert.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['contact_insert'] = contact_insert.toJson();
    json['opportunity_insert'] = opportunity_insert.toJson();
    json['opportunityActivity_insert'] = opportunityActivity_insert.toJson();
    return json;
  }

  CreateOpportunityData({
    required this.contact_insert,
    required this.opportunity_insert,
    required this.opportunityActivity_insert,
  });
}

@immutable
class CreateOpportunityVariables {
  final String workspaceId;
  final String id;
  final String contactId;
  final String pipelineId;
  final String stageId;
  final String name;
  late final Optional<String>company;
  late final Optional<String>phone;
  late final Optional<String>email;
  final double value;
  final String currency;
  final String notes;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  CreateOpportunityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  contactId = nativeFromJson<String>(json['contactId']),
  pipelineId = nativeFromJson<String>(json['pipelineId']),
  stageId = nativeFromJson<String>(json['stageId']),
  name = nativeFromJson<String>(json['name']),
  value = nativeFromJson<double>(json['value']),
  currency = nativeFromJson<String>(json['currency']),
  notes = nativeFromJson<String>(json['notes']) {
  
  
  
  
  
  
  
  
    company = Optional.optional(nativeFromJson, nativeToJson);
    company.value = json['company'] == null ? null : nativeFromJson<String>(json['company']);
  
  
    phone = Optional.optional(nativeFromJson, nativeToJson);
    phone.value = json['phone'] == null ? null : nativeFromJson<String>(json['phone']);
  
  
    email = Optional.optional(nativeFromJson, nativeToJson);
    email.value = json['email'] == null ? null : nativeFromJson<String>(json['email']);
  
  
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final CreateOpportunityVariables otherTyped = other as CreateOpportunityVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    contactId == otherTyped.contactId && 
    pipelineId == otherTyped.pipelineId && 
    stageId == otherTyped.stageId && 
    name == otherTyped.name && 
    company == otherTyped.company && 
    phone == otherTyped.phone && 
    email == otherTyped.email && 
    value == otherTyped.value && 
    currency == otherTyped.currency && 
    notes == otherTyped.notes;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, contactId.hashCode, pipelineId.hashCode, stageId.hashCode, name.hashCode, company.hashCode, phone.hashCode, email.hashCode, value.hashCode, currency.hashCode, notes.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['contactId'] = nativeToJson<String>(contactId);
    json['pipelineId'] = nativeToJson<String>(pipelineId);
    json['stageId'] = nativeToJson<String>(stageId);
    json['name'] = nativeToJson<String>(name);
    if(company.state == OptionalState.set) {
      json['company'] = company.toJson();
    }
    if(phone.state == OptionalState.set) {
      json['phone'] = phone.toJson();
    }
    if(email.state == OptionalState.set) {
      json['email'] = email.toJson();
    }
    json['value'] = nativeToJson<double>(value);
    json['currency'] = nativeToJson<String>(currency);
    json['notes'] = nativeToJson<String>(notes);
    return json;
  }

  CreateOpportunityVariables({
    required this.workspaceId,
    required this.id,
    required this.contactId,
    required this.pipelineId,
    required this.stageId,
    required this.name,
    required this.company,
    required this.phone,
    required this.email,
    required this.value,
    required this.currency,
    required this.notes,
  });
}

