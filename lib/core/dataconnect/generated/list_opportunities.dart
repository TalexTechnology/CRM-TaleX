part of 'crm.dart';

class ListOpportunitiesVariablesBuilder {
  String workspaceId;
  String pipelineId;

  final FirebaseDataConnect _dataConnect;
  ListOpportunitiesVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.pipelineId,});
  Deserializer<ListOpportunitiesData> dataDeserializer = (dynamic json)  => ListOpportunitiesData.fromJson(jsonDecode(json));
  Serializer<ListOpportunitiesVariables> varsSerializer = (ListOpportunitiesVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListOpportunitiesData, ListOpportunitiesVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListOpportunitiesData, ListOpportunitiesVariables> ref() {
    ListOpportunitiesVariables vars= ListOpportunitiesVariables(workspaceId: workspaceId,pipelineId: pipelineId,);
    return _dataConnect.query("ListOpportunities", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListOpportunitiesOpportunities {
  final String id;
  final String pipelineId;
  final String stageId;
  final double value;
  final String currency;
  final Timestamp? scheduledAt;
  final String notes;
  final Timestamp createdAt;
  final Timestamp stageChangedAt;
  final ListOpportunitiesOpportunitiesOwner? owner;
  final ListOpportunitiesOpportunitiesContact contact;
  final List<ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity> opportunityActivities_on_opportunity;
  ListOpportunitiesOpportunities.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  pipelineId = nativeFromJson<String>(json['pipelineId']),
  stageId = nativeFromJson<String>(json['stageId']),
  value = nativeFromJson<double>(json['value']),
  currency = nativeFromJson<String>(json['currency']),
  scheduledAt = json['scheduledAt'] == null ? null : Timestamp.fromJson(json['scheduledAt']),
  notes = nativeFromJson<String>(json['notes']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  stageChangedAt = Timestamp.fromJson(json['stageChangedAt']),
  owner = json['owner'] == null ? null : ListOpportunitiesOpportunitiesOwner.fromJson(json['owner']),
  contact = ListOpportunitiesOpportunitiesContact.fromJson(json['contact']),
  opportunityActivities_on_opportunity = (json['opportunityActivities_on_opportunity'] as List<dynamic>)
        .map((e) => ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesOpportunities otherTyped = other as ListOpportunitiesOpportunities;
    return id == otherTyped.id && 
    pipelineId == otherTyped.pipelineId && 
    stageId == otherTyped.stageId && 
    value == otherTyped.value && 
    currency == otherTyped.currency && 
    scheduledAt == otherTyped.scheduledAt && 
    notes == otherTyped.notes && 
    createdAt == otherTyped.createdAt && 
    stageChangedAt == otherTyped.stageChangedAt && 
    owner == otherTyped.owner && 
    contact == otherTyped.contact && 
    opportunityActivities_on_opportunity == otherTyped.opportunityActivities_on_opportunity;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, pipelineId.hashCode, stageId.hashCode, value.hashCode, currency.hashCode, scheduledAt.hashCode, notes.hashCode, createdAt.hashCode, stageChangedAt.hashCode, owner.hashCode, contact.hashCode, opportunityActivities_on_opportunity.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['pipelineId'] = nativeToJson<String>(pipelineId);
    json['stageId'] = nativeToJson<String>(stageId);
    json['value'] = nativeToJson<double>(value);
    json['currency'] = nativeToJson<String>(currency);
    if (scheduledAt != null) {
      json['scheduledAt'] = scheduledAt!.toJson();
    }
    json['notes'] = nativeToJson<String>(notes);
    json['createdAt'] = createdAt.toJson();
    json['stageChangedAt'] = stageChangedAt.toJson();
    if (owner != null) {
      json['owner'] = owner!.toJson();
    }
    json['contact'] = contact.toJson();
    json['opportunityActivities_on_opportunity'] = opportunityActivities_on_opportunity.map((e) => e.toJson()).toList();
    return json;
  }

  ListOpportunitiesOpportunities({
    required this.id,
    required this.pipelineId,
    required this.stageId,
    required this.value,
    required this.currency,
    this.scheduledAt,
    required this.notes,
    required this.createdAt,
    required this.stageChangedAt,
    this.owner,
    required this.contact,
    required this.opportunityActivities_on_opportunity,
  });
}

@immutable
class ListOpportunitiesOpportunitiesOwner {
  final String id;
  final String displayName;
  ListOpportunitiesOpportunitiesOwner.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  displayName = nativeFromJson<String>(json['displayName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesOpportunitiesOwner otherTyped = other as ListOpportunitiesOpportunitiesOwner;
    return id == otherTyped.id && 
    displayName == otherTyped.displayName;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, displayName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['displayName'] = nativeToJson<String>(displayName);
    return json;
  }

  ListOpportunitiesOpportunitiesOwner({
    required this.id,
    required this.displayName,
  });
}

@immutable
class ListOpportunitiesOpportunitiesContact {
  final String id;
  final String name;
  final String? company;
  final String? phone;
  final String? email;
  ListOpportunitiesOpportunitiesContact.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  company = json['company'] == null ? null : nativeFromJson<String>(json['company']),
  phone = json['phone'] == null ? null : nativeFromJson<String>(json['phone']),
  email = json['email'] == null ? null : nativeFromJson<String>(json['email']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesOpportunitiesContact otherTyped = other as ListOpportunitiesOpportunitiesContact;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    company == otherTyped.company && 
    phone == otherTyped.phone && 
    email == otherTyped.email;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, company.hashCode, phone.hashCode, email.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    if (company != null) {
      json['company'] = nativeToJson<String?>(company);
    }
    if (phone != null) {
      json['phone'] = nativeToJson<String?>(phone);
    }
    if (email != null) {
      json['email'] = nativeToJson<String?>(email);
    }
    return json;
  }

  ListOpportunitiesOpportunitiesContact({
    required this.id,
    required this.name,
    this.company,
    this.phone,
    this.email,
  });
}

@immutable
class ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity {
  final Timestamp at;
  final EnumValue<ActivityType> type;
  final String text;
  final String? automationName;
  ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity.fromJson(dynamic json):
  
  at = Timestamp.fromJson(json['at']),
  type = activityTypeDeserializer(json['type']),
  text = nativeFromJson<String>(json['text']),
  automationName = json['automationName'] == null ? null : nativeFromJson<String>(json['automationName']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity otherTyped = other as ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity;
    return at == otherTyped.at && 
    type == otherTyped.type && 
    text == otherTyped.text && 
    automationName == otherTyped.automationName;
    
  }
  @override
  int get hashCode => Object.hashAll([at.hashCode, type.hashCode, text.hashCode, automationName.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['at'] = at.toJson();
    json['type'] = 
    activityTypeSerializer(type)
    ;
    json['text'] = nativeToJson<String>(text);
    if (automationName != null) {
      json['automationName'] = nativeToJson<String?>(automationName);
    }
    return json;
  }

  ListOpportunitiesOpportunitiesOpportunityActivitiesOnOpportunity({
    required this.at,
    required this.type,
    required this.text,
    this.automationName,
  });
}

@immutable
class ListOpportunitiesData {
  final List<ListOpportunitiesOpportunities> opportunities;
  ListOpportunitiesData.fromJson(dynamic json):
  
  opportunities = (json['opportunities'] as List<dynamic>)
        .map((e) => ListOpportunitiesOpportunities.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesData otherTyped = other as ListOpportunitiesData;
    return opportunities == otherTyped.opportunities;
    
  }
  @override
  int get hashCode => opportunities.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunities'] = opportunities.map((e) => e.toJson()).toList();
    return json;
  }

  ListOpportunitiesData({
    required this.opportunities,
  });
}

@immutable
class ListOpportunitiesVariables {
  final String workspaceId;
  final String pipelineId;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListOpportunitiesVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  pipelineId = nativeFromJson<String>(json['pipelineId']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListOpportunitiesVariables otherTyped = other as ListOpportunitiesVariables;
    return workspaceId == otherTyped.workspaceId && 
    pipelineId == otherTyped.pipelineId;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, pipelineId.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['pipelineId'] = nativeToJson<String>(pipelineId);
    return json;
  }

  ListOpportunitiesVariables({
    required this.workspaceId,
    required this.pipelineId,
  });
}

