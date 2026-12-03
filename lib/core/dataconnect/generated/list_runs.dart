part of 'crm.dart';

class ListRunsVariablesBuilder {
  String workspaceId;
  int limit;

  final FirebaseDataConnect _dataConnect;
  ListRunsVariablesBuilder(this._dataConnect, {required  this.workspaceId,required  this.limit,});
  Deserializer<ListRunsData> dataDeserializer = (dynamic json)  => ListRunsData.fromJson(jsonDecode(json));
  Serializer<ListRunsVariables> varsSerializer = (ListRunsVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListRunsData, ListRunsVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListRunsData, ListRunsVariables> ref() {
    ListRunsVariables vars= ListRunsVariables(workspaceId: workspaceId,limit: limit,);
    return _dataConnect.query("ListRuns", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListRunsAutomationRuns {
  final String id;
  final String? automationId;
  final String automationName;
  final String opportunityId;
  final String contactName;
  final EnumValue<RunStatus> status;
  final int currentStep;
  final int depth;
  final Timestamp startedAt;
  final Timestamp? resumeAt;
  final List<ListRunsAutomationRunsAutomationRunLogsOnRun> automationRunLogs_on_run;
  ListRunsAutomationRuns.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  automationId = json['automationId'] == null ? null : nativeFromJson<String>(json['automationId']),
  automationName = nativeFromJson<String>(json['automationName']),
  opportunityId = nativeFromJson<String>(json['opportunityId']),
  contactName = nativeFromJson<String>(json['contactName']),
  status = runStatusDeserializer(json['status']),
  currentStep = nativeFromJson<int>(json['currentStep']),
  depth = nativeFromJson<int>(json['depth']),
  startedAt = Timestamp.fromJson(json['startedAt']),
  resumeAt = json['resumeAt'] == null ? null : Timestamp.fromJson(json['resumeAt']),
  automationRunLogs_on_run = (json['automationRunLogs_on_run'] as List<dynamic>)
        .map((e) => ListRunsAutomationRunsAutomationRunLogsOnRun.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListRunsAutomationRuns otherTyped = other as ListRunsAutomationRuns;
    return id == otherTyped.id && 
    automationId == otherTyped.automationId && 
    automationName == otherTyped.automationName && 
    opportunityId == otherTyped.opportunityId && 
    contactName == otherTyped.contactName && 
    status == otherTyped.status && 
    currentStep == otherTyped.currentStep && 
    depth == otherTyped.depth && 
    startedAt == otherTyped.startedAt && 
    resumeAt == otherTyped.resumeAt && 
    automationRunLogs_on_run == otherTyped.automationRunLogs_on_run;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, automationId.hashCode, automationName.hashCode, opportunityId.hashCode, contactName.hashCode, status.hashCode, currentStep.hashCode, depth.hashCode, startedAt.hashCode, resumeAt.hashCode, automationRunLogs_on_run.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    if (automationId != null) {
      json['automationId'] = nativeToJson<String?>(automationId);
    }
    json['automationName'] = nativeToJson<String>(automationName);
    json['opportunityId'] = nativeToJson<String>(opportunityId);
    json['contactName'] = nativeToJson<String>(contactName);
    json['status'] = 
    runStatusSerializer(status)
    ;
    json['currentStep'] = nativeToJson<int>(currentStep);
    json['depth'] = nativeToJson<int>(depth);
    json['startedAt'] = startedAt.toJson();
    if (resumeAt != null) {
      json['resumeAt'] = resumeAt!.toJson();
    }
    json['automationRunLogs_on_run'] = automationRunLogs_on_run.map((e) => e.toJson()).toList();
    return json;
  }

  ListRunsAutomationRuns({
    required this.id,
    this.automationId,
    required this.automationName,
    required this.opportunityId,
    required this.contactName,
    required this.status,
    required this.currentStep,
    required this.depth,
    required this.startedAt,
    this.resumeAt,
    required this.automationRunLogs_on_run,
  });
}

@immutable
class ListRunsAutomationRunsAutomationRunLogsOnRun {
  final Timestamp at;
  final int stepIndex;
  final String text;
  ListRunsAutomationRunsAutomationRunLogsOnRun.fromJson(dynamic json):
  
  at = Timestamp.fromJson(json['at']),
  stepIndex = nativeFromJson<int>(json['stepIndex']),
  text = nativeFromJson<String>(json['text']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListRunsAutomationRunsAutomationRunLogsOnRun otherTyped = other as ListRunsAutomationRunsAutomationRunLogsOnRun;
    return at == otherTyped.at && 
    stepIndex == otherTyped.stepIndex && 
    text == otherTyped.text;
    
  }
  @override
  int get hashCode => Object.hashAll([at.hashCode, stepIndex.hashCode, text.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['at'] = at.toJson();
    json['stepIndex'] = nativeToJson<int>(stepIndex);
    json['text'] = nativeToJson<String>(text);
    return json;
  }

  ListRunsAutomationRunsAutomationRunLogsOnRun({
    required this.at,
    required this.stepIndex,
    required this.text,
  });
}

@immutable
class ListRunsData {
  final List<ListRunsAutomationRuns> automationRuns;
  ListRunsData.fromJson(dynamic json):
  
  automationRuns = (json['automationRuns'] as List<dynamic>)
        .map((e) => ListRunsAutomationRuns.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListRunsData otherTyped = other as ListRunsData;
    return automationRuns == otherTyped.automationRuns;
    
  }
  @override
  int get hashCode => automationRuns.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['automationRuns'] = automationRuns.map((e) => e.toJson()).toList();
    return json;
  }

  ListRunsData({
    required this.automationRuns,
  });
}

@immutable
class ListRunsVariables {
  final String workspaceId;
  final int limit;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListRunsVariables.fromJson(Map<String, dynamic> json):
  
  workspaceId = nativeFromJson<String>(json['workspaceId']),
  limit = nativeFromJson<int>(json['limit']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListRunsVariables otherTyped = other as ListRunsVariables;
    return workspaceId == otherTyped.workspaceId && 
    limit == otherTyped.limit;
    
  }
  @override
  int get hashCode => Object.hashAll([workspaceId.hashCode, limit.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['workspaceId'] = nativeToJson<String>(workspaceId);
    json['limit'] = nativeToJson<int>(limit);
    return json;
  }

  ListRunsVariables({
    required this.workspaceId,
    required this.limit,
  });
}

