part of 'crm.dart';

class MyEmailTemplatesVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  MyEmailTemplatesVariablesBuilder(this._dataConnect, );
  Deserializer<MyEmailTemplatesData> dataDeserializer = (dynamic json)  => MyEmailTemplatesData.fromJson(jsonDecode(json));
  
  Future<QueryResult<MyEmailTemplatesData, void>> execute() {
    return ref().execute();
  }

  QueryRef<MyEmailTemplatesData, void> ref() {
    
    return _dataConnect.query("MyEmailTemplates", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class MyEmailTemplatesUser {
  final String? rescheduleEmailContent;
  final String? recontactEmailContent;
  MyEmailTemplatesUser.fromJson(dynamic json):
  
  rescheduleEmailContent = json['rescheduleEmailContent'] == null ? null : nativeFromJson<String>(json['rescheduleEmailContent']),
  recontactEmailContent = json['recontactEmailContent'] == null ? null : nativeFromJson<String>(json['recontactEmailContent']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyEmailTemplatesUser otherTyped = other as MyEmailTemplatesUser;
    return rescheduleEmailContent == otherTyped.rescheduleEmailContent && 
    recontactEmailContent == otherTyped.recontactEmailContent;
    
  }
  @override
  int get hashCode => Object.hashAll([rescheduleEmailContent.hashCode, recontactEmailContent.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (rescheduleEmailContent != null) {
      json['rescheduleEmailContent'] = nativeToJson<String?>(rescheduleEmailContent);
    }
    if (recontactEmailContent != null) {
      json['recontactEmailContent'] = nativeToJson<String?>(recontactEmailContent);
    }
    return json;
  }

  MyEmailTemplatesUser({
    this.rescheduleEmailContent,
    this.recontactEmailContent,
  });
}

@immutable
class MyEmailTemplatesData {
  final MyEmailTemplatesUser? user;
  MyEmailTemplatesData.fromJson(dynamic json):
  
  user = json['user'] == null ? null : MyEmailTemplatesUser.fromJson(json['user']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final MyEmailTemplatesData otherTyped = other as MyEmailTemplatesData;
    return user == otherTyped.user;
    
  }
  @override
  int get hashCode => user.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    if (user != null) {
      json['user'] = user!.toJson();
    }
    return json;
  }

  MyEmailTemplatesData({
    this.user,
  });
}

