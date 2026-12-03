# crm SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
CrmConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### MyWorkspaces
#### Required Arguments
```dart
// No required arguments
CrmConnector.instance.myWorkspaces().execute();
```



#### Return Type
`execute()` returns a `QueryResult<MyWorkspacesData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.myWorkspaces();
MyWorkspacesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = CrmConnector.instance.myWorkspaces().ref();
ref.execute();

ref.subscribe(...);
```


### ListPipelines
#### Required Arguments
```dart
String workspaceId = ...;
CrmConnector.instance.listPipelines(
  workspaceId: workspaceId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListPipelinesData, ListPipelinesVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listPipelines(
  workspaceId: workspaceId,
);
ListPipelinesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;

final ref = CrmConnector.instance.listPipelines(
  workspaceId: workspaceId,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListOpportunities
#### Required Arguments
```dart
String workspaceId = ...;
String pipelineId = ...;
CrmConnector.instance.listOpportunities(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListOpportunitiesData, ListOpportunitiesVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listOpportunities(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
);
ListOpportunitiesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String pipelineId = ...;

final ref = CrmConnector.instance.listOpportunities(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
).ref();
ref.execute();

ref.subscribe(...);
```


### GetOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
CrmConnector.instance.getOpportunity(
  workspaceId: workspaceId,
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<GetOpportunityData, GetOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.getOpportunity(
  workspaceId: workspaceId,
  id: id,
);
GetOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;

final ref = CrmConnector.instance.getOpportunity(
  workspaceId: workspaceId,
  id: id,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListAutomations
#### Required Arguments
```dart
String workspaceId = ...;
CrmConnector.instance.listAutomations(
  workspaceId: workspaceId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListAutomationsData, ListAutomationsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listAutomations(
  workspaceId: workspaceId,
);
ListAutomationsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;

final ref = CrmConnector.instance.listAutomations(
  workspaceId: workspaceId,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListRuns
#### Required Arguments
```dart
String workspaceId = ...;
int limit = ...;
CrmConnector.instance.listRuns(
  workspaceId: workspaceId,
  limit: limit,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListRunsData, ListRunsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listRuns(
  workspaceId: workspaceId,
  limit: limit,
);
ListRunsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
int limit = ...;

final ref = CrmConnector.instance.listRuns(
  workspaceId: workspaceId,
  limit: limit,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListMembers
#### Required Arguments
```dart
String workspaceId = ...;
CrmConnector.instance.listMembers(
  workspaceId: workspaceId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListMembersData, ListMembersVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listMembers(
  workspaceId: workspaceId,
);
ListMembersData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;

final ref = CrmConnector.instance.listMembers(
  workspaceId: workspaceId,
).ref();
ref.execute();

ref.subscribe(...);
```


### ListInvitations
#### Required Arguments
```dart
String workspaceId = ...;
CrmConnector.instance.listInvitations(
  workspaceId: workspaceId,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListInvitationsData, ListInvitationsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.listInvitations(
  workspaceId: workspaceId,
);
ListInvitationsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;

final ref = CrmConnector.instance.listInvitations(
  workspaceId: workspaceId,
).ref();
ref.execute();

ref.subscribe(...);
```


### MyInvitations
#### Required Arguments
```dart
// No required arguments
CrmConnector.instance.myInvitations().execute();
```



#### Return Type
`execute()` returns a `QueryResult<MyInvitationsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await CrmConnector.instance.myInvitations();
MyInvitationsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = CrmConnector.instance.myInvitations().ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### BootstrapWorkspace
#### Required Arguments
```dart
String workspaceId = ...;
String workspaceName = ...;
String displayName = ...;
String email = ...;
CrmConnector.instance.bootstrapWorkspace(
  workspaceId: workspaceId,
  workspaceName: workspaceName,
  displayName: displayName,
  email: email,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<BootstrapWorkspaceData, BootstrapWorkspaceVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.bootstrapWorkspace(
  workspaceId: workspaceId,
  workspaceName: workspaceName,
  displayName: displayName,
  email: email,
);
BootstrapWorkspaceData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String workspaceName = ...;
String displayName = ...;
String email = ...;

final ref = CrmConnector.instance.bootstrapWorkspace(
  workspaceId: workspaceId,
  workspaceName: workspaceName,
  displayName: displayName,
  email: email,
).ref();
ref.execute();
```


### SetExchangeRate
#### Required Arguments
```dart
String workspaceId = ...;
double copPerUsd = ...;
CrmConnector.instance.setExchangeRate(
  workspaceId: workspaceId,
  copPerUsd: copPerUsd,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<SetExchangeRateData, SetExchangeRateVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.setExchangeRate(
  workspaceId: workspaceId,
  copPerUsd: copPerUsd,
);
SetExchangeRateData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
double copPerUsd = ...;

final ref = CrmConnector.instance.setExchangeRate(
  workspaceId: workspaceId,
  copPerUsd: copPerUsd,
).ref();
ref.execute();
```


### CreatePipeline
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String name = ...;
CrmConnector.instance.createPipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<CreatePipelineData, CreatePipelineVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.createPipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
);
CreatePipelineData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String name = ...;

final ref = CrmConnector.instance.createPipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
).ref();
ref.execute();
```


### RenamePipeline
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String name = ...;
CrmConnector.instance.renamePipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<RenamePipelineData, RenamePipelineVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.renamePipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
);
RenamePipelineData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String name = ...;

final ref = CrmConnector.instance.renamePipeline(
  workspaceId: workspaceId,
  id: id,
  name: name,
).ref();
ref.execute();
```


### UpsertStage
#### Required Arguments
```dart
String workspaceId = ...;
String pipelineId = ...;
String id = ...;
String name = ...;
int position = ...;
StageKind kind = ...;
CrmConnector.instance.upsertStage(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  id: id,
  name: name,
  position: position,
  kind: kind,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<UpsertStageData, UpsertStageVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.upsertStage(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  id: id,
  name: name,
  position: position,
  kind: kind,
);
UpsertStageData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String pipelineId = ...;
String id = ...;
String name = ...;
int position = ...;
StageKind kind = ...;

final ref = CrmConnector.instance.upsertStage(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  id: id,
  name: name,
  position: position,
  kind: kind,
).ref();
ref.execute();
```


### DeleteStagesNotIn
#### Required Arguments
```dart
String workspaceId = ...;
String pipelineId = ...;
String keepIds = ...;
CrmConnector.instance.deleteStagesNotIn(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  keepIds: keepIds,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<DeleteStagesNotInData, DeleteStagesNotInVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.deleteStagesNotIn(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  keepIds: keepIds,
);
DeleteStagesNotInData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String pipelineId = ...;
String keepIds = ...;

final ref = CrmConnector.instance.deleteStagesNotIn(
  workspaceId: workspaceId,
  pipelineId: pipelineId,
  keepIds: keepIds,
).ref();
ref.execute();
```


### DeletePipeline
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
CrmConnector.instance.deletePipeline(
  workspaceId: workspaceId,
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<DeletePipelineData, DeletePipelineVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.deletePipeline(
  workspaceId: workspaceId,
  id: id,
);
DeletePipelineData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;

final ref = CrmConnector.instance.deletePipeline(
  workspaceId: workspaceId,
  id: id,
).ref();
ref.execute();
```


### CreateOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String contactId = ...;
String pipelineId = ...;
String stageId = ...;
String name = ...;
double value = ...;
String currency = ...;
String notes = ...;
CrmConnector.instance.createOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  pipelineId: pipelineId,
  stageId: stageId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateOpportunity, we created `CreateOpportunityBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateOpportunityVariablesBuilder {
  ...
   CreateOpportunityVariablesBuilder company(String? t) {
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

  ...
}
CrmConnector.instance.createOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  pipelineId: pipelineId,
  stageId: stageId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
)
.company(company)
.phone(phone)
.email(email)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateOpportunityData, CreateOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.createOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  pipelineId: pipelineId,
  stageId: stageId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
);
CreateOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String contactId = ...;
String pipelineId = ...;
String stageId = ...;
String name = ...;
double value = ...;
String currency = ...;
String notes = ...;

final ref = CrmConnector.instance.createOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  pipelineId: pipelineId,
  stageId: stageId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
).ref();
ref.execute();
```


### UpdateOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String contactId = ...;
String name = ...;
double value = ...;
String currency = ...;
String notes = ...;
CrmConnector.instance.updateOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
).execute();
```

#### Optional Arguments
We return a builder for each query. For UpdateOpportunity, we created `UpdateOpportunityBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class UpdateOpportunityVariablesBuilder {
  ...
   UpdateOpportunityVariablesBuilder company(String? t) {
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

  ...
}
CrmConnector.instance.updateOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
)
.company(company)
.phone(phone)
.email(email)
.scheduledAt(scheduledAt)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<UpdateOpportunityData, UpdateOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.updateOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
);
UpdateOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String contactId = ...;
String name = ...;
double value = ...;
String currency = ...;
String notes = ...;

final ref = CrmConnector.instance.updateOpportunity(
  workspaceId: workspaceId,
  id: id,
  contactId: contactId,
  name: name,
  value: value,
  currency: currency,
  notes: notes,
).ref();
ref.execute();
```


### MoveOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String stageId = ...;
CrmConnector.instance.moveOpportunity(
  workspaceId: workspaceId,
  id: id,
  stageId: stageId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<MoveOpportunityData, MoveOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.moveOpportunity(
  workspaceId: workspaceId,
  id: id,
  stageId: stageId,
);
MoveOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String stageId = ...;

final ref = CrmConnector.instance.moveOpportunity(
  workspaceId: workspaceId,
  id: id,
  stageId: stageId,
).ref();
ref.execute();
```


### AddActivity
#### Required Arguments
```dart
String workspaceId = ...;
String opportunityId = ...;
ActivityType type = ...;
String text = ...;
CrmConnector.instance.addActivity(
  workspaceId: workspaceId,
  opportunityId: opportunityId,
  type: type,
  text: text,
).execute();
```

#### Optional Arguments
We return a builder for each query. For AddActivity, we created `AddActivityBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class AddActivityVariablesBuilder {
  ...
   AddActivityVariablesBuilder fromStageId(String? t) {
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

  ...
}
CrmConnector.instance.addActivity(
  workspaceId: workspaceId,
  opportunityId: opportunityId,
  type: type,
  text: text,
)
.fromStageId(fromStageId)
.toStageId(toStageId)
.automationId(automationId)
.automationName(automationName)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<AddActivityData, AddActivityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.addActivity(
  workspaceId: workspaceId,
  opportunityId: opportunityId,
  type: type,
  text: text,
);
AddActivityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String opportunityId = ...;
ActivityType type = ...;
String text = ...;

final ref = CrmConnector.instance.addActivity(
  workspaceId: workspaceId,
  opportunityId: opportunityId,
  type: type,
  text: text,
).ref();
ref.execute();
```


### DeleteOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
CrmConnector.instance.deleteOpportunity(
  workspaceId: workspaceId,
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<DeleteOpportunityData, DeleteOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.deleteOpportunity(
  workspaceId: workspaceId,
  id: id,
);
DeleteOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;

final ref = CrmConnector.instance.deleteOpportunity(
  workspaceId: workspaceId,
  id: id,
).ref();
ref.execute();
```


### UpsertAutomation
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String name = ...;
bool active = ...;
TriggerType triggerType = ...;
String triggerPipelineId = ...;
CrmConnector.instance.upsertAutomation(
  workspaceId: workspaceId,
  id: id,
  name: name,
  active: active,
  triggerType: triggerType,
  triggerPipelineId: triggerPipelineId,
).execute();
```

#### Optional Arguments
We return a builder for each query. For UpsertAutomation, we created `UpsertAutomationBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class UpsertAutomationVariablesBuilder {
  ...
   UpsertAutomationVariablesBuilder triggerStageId(String? t) {
   _triggerStageId.value = t;
   return this;
  }

  ...
}
CrmConnector.instance.upsertAutomation(
  workspaceId: workspaceId,
  id: id,
  name: name,
  active: active,
  triggerType: triggerType,
  triggerPipelineId: triggerPipelineId,
)
.triggerStageId(triggerStageId)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<UpsertAutomationData, UpsertAutomationVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.upsertAutomation(
  workspaceId: workspaceId,
  id: id,
  name: name,
  active: active,
  triggerType: triggerType,
  triggerPipelineId: triggerPipelineId,
);
UpsertAutomationData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String name = ...;
bool active = ...;
TriggerType triggerType = ...;
String triggerPipelineId = ...;

final ref = CrmConnector.instance.upsertAutomation(
  workspaceId: workspaceId,
  id: id,
  name: name,
  active: active,
  triggerType: triggerType,
  triggerPipelineId: triggerPipelineId,
).ref();
ref.execute();
```


### ClearAutomationSteps
#### Required Arguments
```dart
String workspaceId = ...;
String automationId = ...;
CrmConnector.instance.clearAutomationSteps(
  workspaceId: workspaceId,
  automationId: automationId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<ClearAutomationStepsData, ClearAutomationStepsVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.clearAutomationSteps(
  workspaceId: workspaceId,
  automationId: automationId,
);
ClearAutomationStepsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String automationId = ...;

final ref = CrmConnector.instance.clearAutomationSteps(
  workspaceId: workspaceId,
  automationId: automationId,
).ref();
ref.execute();
```


### InsertAutomationStep
#### Required Arguments
```dart
String workspaceId = ...;
String automationId = ...;
String id = ...;
int position = ...;
StepType type = ...;
CrmConnector.instance.insertAutomationStep(
  workspaceId: workspaceId,
  automationId: automationId,
  id: id,
  position: position,
  type: type,
).execute();
```

#### Optional Arguments
We return a builder for each query. For InsertAutomationStep, we created `InsertAutomationStepBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class InsertAutomationStepVariablesBuilder {
  ...
   InsertAutomationStepVariablesBuilder waitAmount(int? t) {
   _waitAmount.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder waitUnit(WaitUnit? t) {
   _waitUnit.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder stageId(String? t) {
   _stageId.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder template(String? t) {
   _template.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder emailSubject(String? t) {
   _emailSubject.value = t;
   return this;
  }
  InsertAutomationStepVariablesBuilder emailBody(String? t) {
   _emailBody.value = t;
   return this;
  }

  ...
}
CrmConnector.instance.insertAutomationStep(
  workspaceId: workspaceId,
  automationId: automationId,
  id: id,
  position: position,
  type: type,
)
.waitAmount(waitAmount)
.waitUnit(waitUnit)
.stageId(stageId)
.template(template)
.emailSubject(emailSubject)
.emailBody(emailBody)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<InsertAutomationStepData, InsertAutomationStepVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.insertAutomationStep(
  workspaceId: workspaceId,
  automationId: automationId,
  id: id,
  position: position,
  type: type,
);
InsertAutomationStepData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String automationId = ...;
String id = ...;
int position = ...;
StepType type = ...;

final ref = CrmConnector.instance.insertAutomationStep(
  workspaceId: workspaceId,
  automationId: automationId,
  id: id,
  position: position,
  type: type,
).ref();
ref.execute();
```


### SetAutomationActive
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
bool active = ...;
CrmConnector.instance.setAutomationActive(
  workspaceId: workspaceId,
  id: id,
  active: active,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<SetAutomationActiveData, SetAutomationActiveVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.setAutomationActive(
  workspaceId: workspaceId,
  id: id,
  active: active,
);
SetAutomationActiveData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
bool active = ...;

final ref = CrmConnector.instance.setAutomationActive(
  workspaceId: workspaceId,
  id: id,
  active: active,
).ref();
ref.execute();
```


### DeleteAutomation
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
CrmConnector.instance.deleteAutomation(
  workspaceId: workspaceId,
  id: id,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<DeleteAutomationData, DeleteAutomationVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.deleteAutomation(
  workspaceId: workspaceId,
  id: id,
);
DeleteAutomationData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;

final ref = CrmConnector.instance.deleteAutomation(
  workspaceId: workspaceId,
  id: id,
).ref();
ref.execute();
```


### CreateRun
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String automationName = ...;
String opportunityId = ...;
String contactName = ...;
RunStatus status = ...;
int currentStep = ...;
int depth = ...;
Timestamp startedAt = ...;
CrmConnector.instance.createRun(
  workspaceId: workspaceId,
  id: id,
  automationName: automationName,
  opportunityId: opportunityId,
  contactName: contactName,
  status: status,
  currentStep: currentStep,
  depth: depth,
  startedAt: startedAt,
).execute();
```

#### Optional Arguments
We return a builder for each query. For CreateRun, we created `CreateRunBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class CreateRunVariablesBuilder {
  ...
   CreateRunVariablesBuilder automationId(String? t) {
   _automationId.value = t;
   return this;
  }

  ...
}
CrmConnector.instance.createRun(
  workspaceId: workspaceId,
  id: id,
  automationName: automationName,
  opportunityId: opportunityId,
  contactName: contactName,
  status: status,
  currentStep: currentStep,
  depth: depth,
  startedAt: startedAt,
)
.automationId(automationId)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<CreateRunData, CreateRunVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.createRun(
  workspaceId: workspaceId,
  id: id,
  automationName: automationName,
  opportunityId: opportunityId,
  contactName: contactName,
  status: status,
  currentStep: currentStep,
  depth: depth,
  startedAt: startedAt,
);
CreateRunData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String automationName = ...;
String opportunityId = ...;
String contactName = ...;
RunStatus status = ...;
int currentStep = ...;
int depth = ...;
Timestamp startedAt = ...;

final ref = CrmConnector.instance.createRun(
  workspaceId: workspaceId,
  id: id,
  automationName: automationName,
  opportunityId: opportunityId,
  contactName: contactName,
  status: status,
  currentStep: currentStep,
  depth: depth,
  startedAt: startedAt,
).ref();
ref.execute();
```


### UpdateRun
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
RunStatus status = ...;
int currentStep = ...;
CrmConnector.instance.updateRun(
  workspaceId: workspaceId,
  id: id,
  status: status,
  currentStep: currentStep,
).execute();
```

#### Optional Arguments
We return a builder for each query. For UpdateRun, we created `UpdateRunBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class UpdateRunVariablesBuilder {
  ...
   UpdateRunVariablesBuilder resumeAt(Timestamp? t) {
   _resumeAt.value = t;
   return this;
  }
  UpdateRunVariablesBuilder finishedAt(Timestamp? t) {
   _finishedAt.value = t;
   return this;
  }

  ...
}
CrmConnector.instance.updateRun(
  workspaceId: workspaceId,
  id: id,
  status: status,
  currentStep: currentStep,
)
.resumeAt(resumeAt)
.finishedAt(finishedAt)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<UpdateRunData, UpdateRunVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.updateRun(
  workspaceId: workspaceId,
  id: id,
  status: status,
  currentStep: currentStep,
);
UpdateRunData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
RunStatus status = ...;
int currentStep = ...;

final ref = CrmConnector.instance.updateRun(
  workspaceId: workspaceId,
  id: id,
  status: status,
  currentStep: currentStep,
).ref();
ref.execute();
```


### AddRunLog
#### Required Arguments
```dart
String workspaceId = ...;
String runId = ...;
Timestamp at = ...;
int stepIndex = ...;
String text = ...;
CrmConnector.instance.addRunLog(
  workspaceId: workspaceId,
  runId: runId,
  at: at,
  stepIndex: stepIndex,
  text: text,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<AddRunLogData, AddRunLogVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.addRunLog(
  workspaceId: workspaceId,
  runId: runId,
  at: at,
  stepIndex: stepIndex,
  text: text,
);
AddRunLogData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String runId = ...;
Timestamp at = ...;
int stepIndex = ...;
String text = ...;

final ref = CrmConnector.instance.addRunLog(
  workspaceId: workspaceId,
  runId: runId,
  at: at,
  stepIndex: stepIndex,
  text: text,
).ref();
ref.execute();
```


### AssignOpportunity
#### Required Arguments
```dart
String workspaceId = ...;
String id = ...;
String ownerId = ...;
CrmConnector.instance.assignOpportunity(
  workspaceId: workspaceId,
  id: id,
  ownerId: ownerId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<AssignOpportunityData, AssignOpportunityVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.assignOpportunity(
  workspaceId: workspaceId,
  id: id,
  ownerId: ownerId,
);
AssignOpportunityData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String id = ...;
String ownerId = ...;

final ref = CrmConnector.instance.assignOpportunity(
  workspaceId: workspaceId,
  id: id,
  ownerId: ownerId,
).ref();
ref.execute();
```


### InviteAdmin
#### Required Arguments
```dart
String workspaceId = ...;
String email = ...;
CrmConnector.instance.inviteAdmin(
  workspaceId: workspaceId,
  email: email,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<InviteAdminData, InviteAdminVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.inviteAdmin(
  workspaceId: workspaceId,
  email: email,
);
InviteAdminData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String email = ...;

final ref = CrmConnector.instance.inviteAdmin(
  workspaceId: workspaceId,
  email: email,
).ref();
ref.execute();
```


### InviteSales
#### Required Arguments
```dart
String workspaceId = ...;
String email = ...;
CrmConnector.instance.inviteSales(
  workspaceId: workspaceId,
  email: email,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<InviteSalesData, InviteSalesVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.inviteSales(
  workspaceId: workspaceId,
  email: email,
);
InviteSalesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String email = ...;

final ref = CrmConnector.instance.inviteSales(
  workspaceId: workspaceId,
  email: email,
).ref();
ref.execute();
```


### RevokeInvitation
#### Required Arguments
```dart
String workspaceId = ...;
String email = ...;
CrmConnector.instance.revokeInvitation(
  workspaceId: workspaceId,
  email: email,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<RevokeInvitationData, RevokeInvitationVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.revokeInvitation(
  workspaceId: workspaceId,
  email: email,
);
RevokeInvitationData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String email = ...;

final ref = CrmConnector.instance.revokeInvitation(
  workspaceId: workspaceId,
  email: email,
).ref();
ref.execute();
```


### SetMemberAdmin
#### Required Arguments
```dart
String workspaceId = ...;
String userId = ...;
CrmConnector.instance.setMemberAdmin(
  workspaceId: workspaceId,
  userId: userId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<SetMemberAdminData, SetMemberAdminVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.setMemberAdmin(
  workspaceId: workspaceId,
  userId: userId,
);
SetMemberAdminData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String userId = ...;

final ref = CrmConnector.instance.setMemberAdmin(
  workspaceId: workspaceId,
  userId: userId,
).ref();
ref.execute();
```


### SetMemberSales
#### Required Arguments
```dart
String workspaceId = ...;
String userId = ...;
CrmConnector.instance.setMemberSales(
  workspaceId: workspaceId,
  userId: userId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<SetMemberSalesData, SetMemberSalesVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.setMemberSales(
  workspaceId: workspaceId,
  userId: userId,
);
SetMemberSalesData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String userId = ...;

final ref = CrmConnector.instance.setMemberSales(
  workspaceId: workspaceId,
  userId: userId,
).ref();
ref.execute();
```


### RemoveMember
#### Required Arguments
```dart
String workspaceId = ...;
String userId = ...;
CrmConnector.instance.removeMember(
  workspaceId: workspaceId,
  userId: userId,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<RemoveMemberData, RemoveMemberVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.removeMember(
  workspaceId: workspaceId,
  userId: userId,
);
RemoveMemberData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
String userId = ...;

final ref = CrmConnector.instance.removeMember(
  workspaceId: workspaceId,
  userId: userId,
).ref();
ref.execute();
```


### AcceptInvitation
#### Required Arguments
```dart
String workspaceId = ...;
MemberRole role = ...;
String displayName = ...;
CrmConnector.instance.acceptInvitation(
  workspaceId: workspaceId,
  role: role,
  displayName: displayName,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<AcceptInvitationData, AcceptInvitationVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await CrmConnector.instance.acceptInvitation(
  workspaceId: workspaceId,
  role: role,
  displayName: displayName,
);
AcceptInvitationData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String workspaceId = ...;
MemberRole role = ...;
String displayName = ...;

final ref = CrmConnector.instance.acceptInvitation(
  workspaceId: workspaceId,
  role: role,
  displayName: displayName,
).ref();
ref.execute();
```

