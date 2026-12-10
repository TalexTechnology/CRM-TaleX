part of 'crm.dart';

class SetMyRescheduleEmailContentVariablesBuilder {
  Optional<String> _content = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;
  SetMyRescheduleEmailContentVariablesBuilder content(String? t) {
   _content.value = t;
   return this;
  }

  SetMyRescheduleEmailContentVariablesBuilder(this._dataConnect, );
  Deserializer<SetMyRescheduleEmailContentData> dataDeserializer = (dynamic json)  => SetMyRescheduleEmailContentData.fromJson(jsonDecode(json));
  Serializer<SetMyRescheduleEmailContentVariables> varsSerializer = (SetMyRescheduleEmailContentVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetMyRescheduleEmailContentData, SetMyRescheduleEmailContentVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetMyRescheduleEmailContentData, SetMyRescheduleEmailContentVariables> ref() {
    SetMyRescheduleEmailContentVariables vars= SetMyRescheduleEmailContentVariables(content: _content,);
    return _dataConnect.mutation("SetMyRescheduleEmailContent", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetMyRescheduleEmailContentUserUpdate {
  final String id;
  SetMyRescheduleEmailContentUserUpdate.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMyRescheduleEmailContentUserUpdate otherTyped = other as SetMyRescheduleEmailContentUserUpdate;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  SetMyRescheduleEmailContentUserUpdate({
    required this.id,
  });
}

@immutable
class SetMyRescheduleEmailContentData {
  final SetMyRescheduleEmailContentUserUpdate? user_update;
  SetMyRescheduleEmailContentData.fromJson(dynamic json):
  
  user_update = json['user_update'] == null ? null : SetMyRescheduleEmailContentUserUpdate.fromJson(json['user_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMyRescheduleEmailContentData otherTyped = other as SetMyRescheduleEmailContentData;
    return user_update == otherTyped.user_update;
    
  }
  @override
  int get hashCode => user_update.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (user_update != null) {
      json['user_update'] = user_update!.toJson();
    }
    return json;
  }

  SetMyRescheduleEmailContentData({
    this.user_update,
  });
}

@immutable
class SetMyRescheduleEmailContentVariables {
  late final Optional<String>content;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetMyRescheduleEmailContentVariables.fromJson(Map<String, dynamic> json) {
  
  
    content = Optional.optional(nativeFromJson, nativeToJson);
    content.value = json['content'] == null ? null : nativeFromJson<String>(json['content']);
  
  }
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMyRescheduleEmailContentVariables otherTyped = other as SetMyRescheduleEmailContentVariables;
    return content == otherTyped.content;
    
  }
  @override
  int get hashCode => content.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if(content.state == OptionalState.set) {
      json['content'] = content.toJson();
    }
    return json;
  }

  SetMyRescheduleEmailContentVariables({
    required this.content,
  });
}

