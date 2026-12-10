part of 'crm.dart';

class SetMyRecontactEmailContentVariablesBuilder {
  Optional<String> _content = Optional.optional(nativeFromJson, nativeToJson);

  final FirebaseDataConnect _dataConnect;
  SetMyRecontactEmailContentVariablesBuilder content(String? t) {
   _content.value = t;
   return this;
  }

  SetMyRecontactEmailContentVariablesBuilder(this._dataConnect, );
  Deserializer<SetMyRecontactEmailContentData> dataDeserializer = (dynamic json)  => SetMyRecontactEmailContentData.fromJson(jsonDecode(json));
  Serializer<SetMyRecontactEmailContentVariables> varsSerializer = (SetMyRecontactEmailContentVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<SetMyRecontactEmailContentData, SetMyRecontactEmailContentVariables>> execute() {
    return ref().execute();
  }

  MutationRef<SetMyRecontactEmailContentData, SetMyRecontactEmailContentVariables> ref() {
    SetMyRecontactEmailContentVariables vars= SetMyRecontactEmailContentVariables(content: _content,);
    return _dataConnect.mutation("SetMyRecontactEmailContent", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class SetMyRecontactEmailContentUserUpdate {
  final String id;
  SetMyRecontactEmailContentUserUpdate.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMyRecontactEmailContentUserUpdate otherTyped = other as SetMyRecontactEmailContentUserUpdate;
    return id == otherTyped.id;
    
  }
  @override
  int get hashCode => id.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  SetMyRecontactEmailContentUserUpdate({
    required this.id,
  });
}

@immutable
class SetMyRecontactEmailContentData {
  final SetMyRecontactEmailContentUserUpdate? user_update;
  SetMyRecontactEmailContentData.fromJson(dynamic json):
  
  user_update = json['user_update'] == null ? null : SetMyRecontactEmailContentUserUpdate.fromJson(json['user_update']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final SetMyRecontactEmailContentData otherTyped = other as SetMyRecontactEmailContentData;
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

  SetMyRecontactEmailContentData({
    this.user_update,
  });
}

@immutable
class SetMyRecontactEmailContentVariables {
  late final Optional<String>content;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  SetMyRecontactEmailContentVariables.fromJson(Map<String, dynamic> json) {
  
  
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

    final SetMyRecontactEmailContentVariables otherTyped = other as SetMyRecontactEmailContentVariables;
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

  SetMyRecontactEmailContentVariables({
    required this.content,
  });
}

