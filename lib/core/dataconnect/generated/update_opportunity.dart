part of 'crm.dart';

class UpdateOpportunityVariablesBuilder {
  String workspaceId;
  String id;
  String contactId;
  String name;
  Optional<String> _company = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _phone = Optional.optional(nativeFromJson, nativeToJson);
  Optional<String> _email = Optional.optional(nativeFromJson, nativeToJson);
  double value;
  String currency;
  Optional<Timestamp> _scheduledAt = Optional.optional((json) => json['scheduledAt'] = Timestamp.fromJson(json['scheduledAt']), defaultSerializer);
  String notes;

  final FirebaseDataConnect _dataConnect;  UpdateOpportunityVariablesBuilder company(String? t) {
   _company.value = t;
   return this;
  }
  UpdateOpportunityVariablesBuilder phone(String? t) {
   _phone.value = t;
   return this;
  }
  UpdateOpportunityVariablesBuilder email(String? t) {
   _email.value = t;
   return this;
  }
  UpdateOpportunityVariablesBuilder scheduledAt(Timestamp? t) {
   _scheduledAt.value = t;
   return this;
  }

  UpdateOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,required  this.contactId,required  this.name,required  this.value,required  this.currency,required  this.notes,});
  Deserializer<UpdateOpportunityData> dataDeserializer = (dynamic json)  => UpdateOpportunityData.fromJson(jsonDecode(json));
  Serializer<UpdateOpportunityVariables> varsSerializer = (UpdateOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<UpdateOpportunityData, UpdateOpportunityVariables>> execute() {
    return ref().execute();
  }

  MutationRef<UpdateOpportunityData, UpdateOpportunityVariables> ref() {
    UpdateOpportunityVariables vars= UpdateOpportunityVariables(workspaceId: workspaceId,id: id,contactId: contactId,name: name,company: _company,phone: _phone,email: _email,value: value,currency: currency,scheduledAt: _scheduledAt,notes: notes,);
    return _dataConnect.mutation("UpdateOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class UpdateOpportunityData {
  final int opportunity_updateMany;
  final int contact_updateMany;
  UpdateOpportunityData.fromJson(dynamic json):
  
  opportunity_updateMany = nativeFromJson<int>(json['opportunity_updateMany']),
  contact_updateMany = nativeFromJson<int>(json['contact_updateMany']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateOpportunityData otherTyped = other as UpdateOpportunityData;
    return opportunity_updateMany == otherTyped.opportunity_updateMany && 
    contact_updateMany == otherTyped.contact_updateMany;
    
  }
  @override
  int get hashCode => Object.hashAll([opportunity_updateMany.hashCode, contact_updateMany.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunity_updateMany'] = nativeToJson<int>(opportunity_updateMany);
    json['contact_updateMany'] = nativeToJson<int>(contact_updateMany);
    return json;
  }

  UpdateOpportunityData({
    required this.opportunity_updateMany,
    required this.contact_updateMany,
  });
}

@immutable
class UpdateOpportunityVariables {
  final String workspaceId;
  final String id;
  final String contactId;
  final String name;
  late final Optional<String>company;
  late final Optional<String>phone;
  late final Optional<String>email;
  final double value;
  final String currency;
  late final Optional<Timestamp>scheduledAt;
  final String notes;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  UpdateOpportunityVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  id = nativeFromJson<String>(json['id']),
  contactId = nativeFromJson<String>(json['contactId']),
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
  
  
  
  
    scheduledAt = Optional.optional((json) => json['scheduledAt'] = Timestamp.fromJson(json['scheduledAt']), defaultSerializer);
    scheduledAt.value = json['scheduledAt'] == null ? null : Timestamp.fromJson(json['scheduledAt']);
  
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final UpdateOpportunityVariables otherTyped = other as UpdateOpportunityVariables;
    return workspaceId == otherTyped.workspaceId && 
    id == otherTyped.id && 
    contactId == otherTyped.contactId && 
    name == otherTyped.name && 
    company == otherTyped.company && 
    phone == otherTyped.phone && 
    email == otherTyped.email && 
    value == otherTyped.value && 
    currency == otherTyped.currency && 
    scheduledAt == otherTyped.scheduledAt && 
    notes == otherTyped.notes;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, id.hashCode, contactId.hashCode, name.hashCode, company.hashCode, phone.hashCode, email.hashCode, value.hashCode, currency.hashCode, scheduledAt.hashCode, notes.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['id'] = nativeToJson<String>(id);
    json['contactId'] = nativeToJson<String>(contactId);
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
    if(scheduledAt.state == OptionalState.set) {
      json['scheduledAt'] = scheduledAt.toJson();
    }
    json['notes'] = nativeToJson<String>(notes);
    return json;
  }

  UpdateOpportunityVariables({
    required this.workspaceId,
    required this.id,
    required this.contactId,
    required this.name,
    required this.company,
    required this.phone,
    required this.email,
    required this.value,
    required this.currency,
    required this.scheduledAt,
    required this.notes,
  });
}

