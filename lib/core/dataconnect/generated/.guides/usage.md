# Basic Usage

```dart
CrmConnector.instance.BootstrapWorkspace(bootstrapWorkspaceVariables).execute();
CrmConnector.instance.SetExchangeRate(setExchangeRateVariables).execute();
CrmConnector.instance.CreatePipeline(createPipelineVariables).execute();
CrmConnector.instance.RenamePipeline(renamePipelineVariables).execute();
CrmConnector.instance.UpsertStage(upsertStageVariables).execute();
CrmConnector.instance.DeleteStagesNotIn(deleteStagesNotInVariables).execute();
CrmConnector.instance.DeletePipeline(deletePipelineVariables).execute();
CrmConnector.instance.CreateOpportunity(createOpportunityVariables).execute();
CrmConnector.instance.UpdateOpportunity(updateOpportunityVariables).execute();
CrmConnector.instance.MoveOpportunity(moveOpportunityVariables).execute();

```

## Optional Fields

Some operations may have optional fields. In these cases, the Flutter SDK exposes a builder method, and will have to be set separately.

Optional fields can be discovered based on classes that have `Optional` object types.

This is an example of a mutation with an optional field:

```dart
await CrmConnector.instance.UpdateRun({ ... })
.resumeAt(...)
.execute();
```

Note: the above example is a mutation, but the same logic applies to query operations as well. Additionally, `createMovie` is an example, and may not be available to the user.

