part of 'crm.dart';

class GetOpportunityVariablesBuilder {
  String workspaceId;
  String id;

  final FirebaseDataConnect _dataConnect;
  GetOpportunityVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.id,});
  Deserializer<GetOpportunityData> dataDeserializer = (dynamic json)  => GetOpportunityData.fromJson(jsonDecode(json));
  Serializer<GetOpportunityVariables> varsSerializer = (GetOpportunityVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<GetOpportunityData, GetOpportunityVariables>> execute() {
    return ref().execute();
  }

  QueryRef<GetOpportunityData, GetOpportunityVariables> ref() {
    GetOpportunityVariables vars= GetOpportunityVariables(workspaceId: workspaceId,id: id,);
    return _dataConnect.query("GetOpportunity", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class GetOpportunityOpportunities {
  final String id;
  final String pipelineId;
  final String stageId;
  final double value;
  final String currency;
  final Timestamp? scheduledAt;
  final String notes;
  final Timestamp createdAt;
  final Timestamp stageChangedAt;
  final GetOpportunityOpportunitiesOwner? owner;
  final GetOpportunityOpportunitiesContact contact;
  final List<GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity> opportunityActivities_on_opportunity;
  final List<GetOpportunityOpportunitiesCreation> creation;
  GetOpportunityOpportunities.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  pipelineId = nativeFromJson<String>(json['pipelineId']),
  stageId = nativeFromJson<String>(json['stageId']),
  value = nativeFromJson<double>(json['value']),
  currency = nativeFromJson<String>(json['currency']),
  scheduledAt = json['scheduledAt'] == null ? null : Timestamp.fromJson(json['scheduledAt']),
  notes = nativeFromJson<String>(json['notes']),
  createdAt = Timestamp.fromJson(json['createdAt']),
  stageChangedAt = Timestamp.fromJson(json['stageChangedAt']),
  owner = json['owner'] == null ? null : GetOpportunityOpportunitiesOwner.fromJson(json['owner']),
  contact = GetOpportunityOpportunitiesContact.fromJson(json['contact']),
  opportunityActivities_on_opportunity = (json['opportunityActivities_on_opportunity'] as List<dynamic>)
        .map((e) => GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity.fromJson(e))
        .toList(),
  creation = (json['creation'] as List<dynamic>)
        .map((e) => GetOpportunityOpportunitiesCreation.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOpportunityOpportunities otherTyped = other as GetOpportunityOpportunities;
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
    opportunityActivities_on_opportunity == otherTyped.opportunityActivities_on_opportunity &&
    creation == otherTyped.creation;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, pipelineId.hashCode, stageId.hashCode, value.hashCode, currency.hashCode, scheduledAt.hashCode, notes.hashCode, createdAt.hashCode, stageChangedAt.hashCode, owner.hashCode, contact.hashCode, opportunityActivities_on_opportunity.hashCode, creation.hashCode]);
  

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
    json['creation'] = creation.map((e) => e.toJson()).toList();
    return json;
  }

  GetOpportunityOpportunities({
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
    required this.creation,
  });
}

@immutable
class GetOpportunityOpportunitiesOwner {
  final String id;
  final String displayName;
  GetOpportunityOpportunitiesOwner.fromJson(dynamic json):
  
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

    final GetOpportunityOpportunitiesOwner otherTyped = other as GetOpportunityOpportunitiesOwner;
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

  GetOpportunityOpportunitiesOwner({
    required this.id,
    required this.displayName,
  });
}

@immutable
class GetOpportunityOpportunitiesContact {
  final String id;
  final String name;
  final String? company;
  final String? phone;
  final String? email;
  GetOpportunityOpportunitiesContact.fromJson(dynamic json):
  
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

    final GetOpportunityOpportunitiesContact otherTyped = other as GetOpportunityOpportunitiesContact;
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

  GetOpportunityOpportunitiesContact({
    required this.id,
    required this.name,
    this.company,
    this.phone,
    this.email,
  });
}

@immutable
class GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity {
  final Timestamp at;
  final EnumValue<ActivityType> type;
  final String text;
  final String? automationName;
  GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity.fromJson(dynamic json):
  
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

    final GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity otherTyped = other as GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity;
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

  GetOpportunityOpportunitiesOpportunityActivitiesOnOpportunity({
    required this.at,
    required this.type,
    required this.text,
    this.automationName,
  });
}

@immutable
class GetOpportunityOpportunitiesCreation {
  final Timestamp at;
  final GetOpportunityOpportunitiesCreationAuthor? author;
  GetOpportunityOpportunitiesCreation.fromJson(dynamic json):

  at = Timestamp.fromJson(json['at']),
  author = json['author'] == null ? null : GetOpportunityOpportunitiesCreationAuthor.fromJson(json['author']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOpportunityOpportunitiesCreation otherTyped = other as GetOpportunityOpportunitiesCreation;
    return at == otherTyped.at &&
    author == otherTyped.author;

  }
  @override
  int get hashCode => Object.hashAll([at.hashCode, author.hashCode]);


  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['at'] = at.toJson();
    if (author != null) {
      json['author'] = author!.toJson();
    }
    return json;
  }

  GetOpportunityOpportunitiesCreation({
    required this.at,
    this.author,
  });
}

@immutable
class GetOpportunityOpportunitiesCreationAuthor {
  final String id;
  GetOpportunityOpportunitiesCreationAuthor.fromJson(dynamic json):

  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOpportunityOpportunitiesCreationAuthor otherTyped = other as GetOpportunityOpportunitiesCreationAuthor;
    return id == otherTyped.id;

  }
  @override
  int get hashCode => id.hashCode;


  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  GetOpportunityOpportunitiesCreationAuthor({
    required this.id,
  });
}

@immutable
class GetOpportunityData {
  final List<GetOpportunityOpportunities> opportunities;
  GetOpportunityData.fromJson(dynamic json):
  
  opportunities = (json['opportunities'] as List<dynamic>)
        .map((e) => GetOpportunityOpportunities.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final GetOpportunityData otherTyped = other as GetOpportunityData;
    return opportunities == otherTyped.opportunities;
    
  }
  @override
  int get hashCode => opportunities.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['opportunities'] = opportunities.map((e) => e.toJson()).toList();
    return json;
  }

  GetOpportunityData({
    required this.opportunities,
  });
}

@immutable
class GetOpportunityVariables {
  final String workspaceId;
  final String id;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  GetOpportunityVariables.fromJson(Map<String, dynamic> json):
  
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

    final GetOpportunityVariables otherTyped = other as GetOpportunityVariables;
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

  GetOpportunityVariables({
    required this.workspaceId,
    required this.id,
  });
}

