library crm;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

part 'bootstrap_workspace.dart';

part 'set_exchange_rate.dart';

part 'create_pipeline.dart';

part 'rename_pipeline.dart';

part 'upsert_stage.dart';

part 'delete_stages_not_in.dart';

part 'delete_pipeline.dart';

part 'create_opportunity.dart';

part 'update_opportunity.dart';

part 'move_opportunity.dart';

part 'add_activity.dart';

part 'delete_opportunity.dart';

part 'upsert_automation.dart';

part 'clear_automation_steps.dart';

part 'insert_automation_step.dart';

part 'set_automation_active.dart';

part 'delete_automation.dart';

part 'create_run.dart';

part 'update_run.dart';

part 'add_run_log.dart';

part 'assign_opportunity.dart';

part 'invite_admin.dart';

part 'invite_sales.dart';

part 'revoke_invitation.dart';

part 'set_member_admin.dart';

part 'set_member_sales.dart';

part 'remove_member.dart';

part 'accept_invitation.dart';

part 'set_my_reschedule_email_content.dart';

part 'set_my_recontact_email_content.dart';

part 'my_workspaces.dart';

part 'list_pipelines.dart';

part 'list_opportunities.dart';

part 'get_opportunity.dart';

part 'list_automations.dart';

part 'list_runs.dart';

part 'list_members.dart';

part 'list_invitations.dart';

part 'my_invitations.dart';

part 'my_email_templates.dart';



  enum ActivityType {
    
      CREATED,
    
      STAGE_CHANGED,
    
      MESSAGE,
    
      NOTE,
    
      EDITED,
    
  }
  
  String activityTypeSerializer(EnumValue<ActivityType> e) {
    return e.stringValue;
  }
  EnumValue<ActivityType> activityTypeDeserializer(dynamic data) {
    switch (data) {
      
      case 'CREATED':
        return const Known(ActivityType.CREATED);
      
      case 'STAGE_CHANGED':
        return const Known(ActivityType.STAGE_CHANGED);
      
      case 'MESSAGE':
        return const Known(ActivityType.MESSAGE);
      
      case 'NOTE':
        return const Known(ActivityType.NOTE);
      
      case 'EDITED':
        return const Known(ActivityType.EDITED);
      
      default:
        return Unknown(data);
    }
  }
  

  enum MemberRole {
    
      OWNER,
    
      ADMIN,
    
      SALES,
    
  }
  
  String memberRoleSerializer(EnumValue<MemberRole> e) {
    return e.stringValue;
  }
  EnumValue<MemberRole> memberRoleDeserializer(dynamic data) {
    switch (data) {
      
      case 'OWNER':
        return const Known(MemberRole.OWNER);
      
      case 'ADMIN':
        return const Known(MemberRole.ADMIN);
      
      case 'SALES':
        return const Known(MemberRole.SALES);
      
      default:
        return Unknown(data);
    }
  }
  

  enum RunStatus {
    
      RUNNING,
    
      WAITING,
    
      COMPLETED,
    
      STOPPED,
    
      CANCELLED,
    
      FAILED,
    
  }
  
  String runStatusSerializer(EnumValue<RunStatus> e) {
    return e.stringValue;
  }
  EnumValue<RunStatus> runStatusDeserializer(dynamic data) {
    switch (data) {
      
      case 'RUNNING':
        return const Known(RunStatus.RUNNING);
      
      case 'WAITING':
        return const Known(RunStatus.WAITING);
      
      case 'COMPLETED':
        return const Known(RunStatus.COMPLETED);
      
      case 'STOPPED':
        return const Known(RunStatus.STOPPED);
      
      case 'CANCELLED':
        return const Known(RunStatus.CANCELLED);
      
      case 'FAILED':
        return const Known(RunStatus.FAILED);
      
      default:
        return Unknown(data);
    }
  }
  

  enum StageKind {
    
      OPEN,
    
      RISK,
    
      WON,
    
      LOST,
    
  }
  
  String stageKindSerializer(EnumValue<StageKind> e) {
    return e.stringValue;
  }
  EnumValue<StageKind> stageKindDeserializer(dynamic data) {
    switch (data) {
      
      case 'OPEN':
        return const Known(StageKind.OPEN);
      
      case 'RISK':
        return const Known(StageKind.RISK);
      
      case 'WON':
        return const Known(StageKind.WON);
      
      case 'LOST':
        return const Known(StageKind.LOST);
      
      default:
        return Unknown(data);
    }
  }
  

  enum StepType {
    
      WAIT,
    
      CONTINUE_IF_IN_STAGE,
    
      SEND_WHATSAPP,
    
      SEND_EMAIL,
    
      MOVE_STAGE,
    
  }
  
  String stepTypeSerializer(EnumValue<StepType> e) {
    return e.stringValue;
  }
  EnumValue<StepType> stepTypeDeserializer(dynamic data) {
    switch (data) {
      
      case 'WAIT':
        return const Known(StepType.WAIT);
      
      case 'CONTINUE_IF_IN_STAGE':
        return const Known(StepType.CONTINUE_IF_IN_STAGE);
      
      case 'SEND_WHATSAPP':
        return const Known(StepType.SEND_WHATSAPP);
      
      case 'SEND_EMAIL':
        return const Known(StepType.SEND_EMAIL);
      
      case 'MOVE_STAGE':
        return const Known(StepType.MOVE_STAGE);
      
      default:
        return Unknown(data);
    }
  }
  

  enum TriggerType {
    
      STAGE_ENTERED,
    
      OPPORTUNITY_CREATED,
    
  }
  
  String triggerTypeSerializer(EnumValue<TriggerType> e) {
    return e.stringValue;
  }
  EnumValue<TriggerType> triggerTypeDeserializer(dynamic data) {
    switch (data) {
      
      case 'STAGE_ENTERED':
        return const Known(TriggerType.STAGE_ENTERED);
      
      case 'OPPORTUNITY_CREATED':
        return const Known(TriggerType.OPPORTUNITY_CREATED);
      
      default:
        return Unknown(data);
    }
  }
  

  enum WaitUnit {
    
      MINUTES,
    
      HOURS,
    
      DAYS,
    
  }
  
  String waitUnitSerializer(EnumValue<WaitUnit> e) {
    return e.stringValue;
  }
  EnumValue<WaitUnit> waitUnitDeserializer(dynamic data) {
    switch (data) {
      
      case 'MINUTES':
        return const Known(WaitUnit.MINUTES);
      
      case 'HOURS':
        return const Known(WaitUnit.HOURS);
      
      case 'DAYS':
        return const Known(WaitUnit.DAYS);
      
      default:
        return Unknown(data);
    }
  }
  



String enumSerializer(Enum e) {
  return e.name;
}



/// A sealed class representing either a known enum value or an unknown string value.
@immutable
sealed class EnumValue<T extends Enum> {
  const EnumValue();

  

  /// The string representation of the value.
  String get stringValue;
  @override
  String toString() {
    return "EnumValue($stringValue)";
  }
}

/// Represents a known, valid enum value.
class Known<T extends Enum> extends EnumValue<T> {
  /// The actual enum value.
  final T value;

  const Known(this.value);

  @override
  String get stringValue => value.name;

  @override
  String toString() {
    return "Known($stringValue)";
  }
}
/// Represents an unknown or unrecognized enum value.
class Unknown extends EnumValue<Never> {
  /// The raw string value that couldn't be mapped to a known enum.
  @override
  final String stringValue;

  const Unknown(this.stringValue);
  @override
  String toString() {
    return "Unknown($stringValue)";
  }
}

class CrmConnector {
  
  
  BootstrapWorkspaceVariablesBuilder bootstrapWorkspace ({required String workspaceId, required String workspaceName, required String displayName, required String email, }) {
    return BootstrapWorkspaceVariablesBuilder(dataConnect, workspaceId: workspaceId,workspaceName: workspaceName,displayName: displayName,email: email,);
  }
  
  
  SetExchangeRateVariablesBuilder setExchangeRate ({required String workspaceId, required double copPerUsd, }) {
    return SetExchangeRateVariablesBuilder(dataConnect, workspaceId: workspaceId,copPerUsd: copPerUsd,);
  }
  
  
  CreatePipelineVariablesBuilder createPipeline ({required String workspaceId, required String id, required String name, }) {
    return CreatePipelineVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,name: name,);
  }
  
  
  RenamePipelineVariablesBuilder renamePipeline ({required String workspaceId, required String id, required String name, }) {
    return RenamePipelineVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,name: name,);
  }
  
  
  UpsertStageVariablesBuilder upsertStage ({required String workspaceId, required String pipelineId, required String id, required String name, required int position, required StageKind kind, }) {
    return UpsertStageVariablesBuilder(dataConnect, workspaceId: workspaceId,pipelineId: pipelineId,id: id,name: name,position: position,kind: kind,);
  }
  
  
  DeleteStagesNotInVariablesBuilder deleteStagesNotIn ({required String workspaceId, required String pipelineId, required List<String> keepIds, }) {
    return DeleteStagesNotInVariablesBuilder(dataConnect, workspaceId: workspaceId,pipelineId: pipelineId,keepIds: keepIds,);
  }
  
  
  DeletePipelineVariablesBuilder deletePipeline ({required String workspaceId, required String id, }) {
    return DeletePipelineVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,);
  }
  
  
  CreateOpportunityVariablesBuilder createOpportunity ({required String workspaceId, required String id, required String contactId, required String pipelineId, required String stageId, required String name, required double value, required String currency, required String notes, }) {
    return CreateOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,contactId: contactId,pipelineId: pipelineId,stageId: stageId,name: name,value: value,currency: currency,notes: notes,);
  }
  
  
  UpdateOpportunityVariablesBuilder updateOpportunity ({required String workspaceId, required String id, required String contactId, required String name, required double value, required String currency, required String notes, }) {
    return UpdateOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,contactId: contactId,name: name,value: value,currency: currency,notes: notes,);
  }
  
  
  MoveOpportunityVariablesBuilder moveOpportunity ({required String workspaceId, required String id, required String stageId, }) {
    return MoveOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,stageId: stageId,);
  }
  
  
  AddActivityVariablesBuilder addActivity ({required String workspaceId, required String opportunityId, required ActivityType type, required String text, }) {
    return AddActivityVariablesBuilder(dataConnect, workspaceId: workspaceId,opportunityId: opportunityId,type: type,text: text,);
  }
  
  
  DeleteOpportunityVariablesBuilder deleteOpportunity ({required String workspaceId, required String id, }) {
    return DeleteOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,);
  }
  
  
  UpsertAutomationVariablesBuilder upsertAutomation ({required String workspaceId, required String id, required String name, required bool active, required TriggerType triggerType, required String triggerPipelineId, }) {
    return UpsertAutomationVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,name: name,active: active,triggerType: triggerType,triggerPipelineId: triggerPipelineId,);
  }
  
  
  ClearAutomationStepsVariablesBuilder clearAutomationSteps ({required String workspaceId, required String automationId, }) {
    return ClearAutomationStepsVariablesBuilder(dataConnect, workspaceId: workspaceId,automationId: automationId,);
  }
  
  
  InsertAutomationStepVariablesBuilder insertAutomationStep ({required String workspaceId, required String automationId, required String id, required int position, required StepType type, }) {
    return InsertAutomationStepVariablesBuilder(dataConnect, workspaceId: workspaceId,automationId: automationId,id: id,position: position,type: type,);
  }
  
  
  SetAutomationActiveVariablesBuilder setAutomationActive ({required String workspaceId, required String id, required bool active, }) {
    return SetAutomationActiveVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,active: active,);
  }
  
  
  DeleteAutomationVariablesBuilder deleteAutomation ({required String workspaceId, required String id, }) {
    return DeleteAutomationVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,);
  }
  
  
  CreateRunVariablesBuilder createRun ({required String workspaceId, required String id, required String automationName, required String opportunityId, required String contactName, required RunStatus status, required int currentStep, required int depth, required Timestamp startedAt, }) {
    return CreateRunVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,automationName: automationName,opportunityId: opportunityId,contactName: contactName,status: status,currentStep: currentStep,depth: depth,startedAt: startedAt,);
  }
  
  
  UpdateRunVariablesBuilder updateRun ({required String workspaceId, required String id, required RunStatus status, required int currentStep, }) {
    return UpdateRunVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,status: status,currentStep: currentStep,);
  }
  
  
  AddRunLogVariablesBuilder addRunLog ({required String workspaceId, required String runId, required Timestamp at, required int stepIndex, required String text, }) {
    return AddRunLogVariablesBuilder(dataConnect, workspaceId: workspaceId,runId: runId,at: at,stepIndex: stepIndex,text: text,);
  }
  
  
  AssignOpportunityVariablesBuilder assignOpportunity ({required String workspaceId, required String id, required String ownerId, }) {
    return AssignOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,ownerId: ownerId,);
  }
  
  
  InviteAdminVariablesBuilder inviteAdmin ({required String workspaceId, required String email, }) {
    return InviteAdminVariablesBuilder(dataConnect, workspaceId: workspaceId,email: email,);
  }
  
  
  InviteSalesVariablesBuilder inviteSales ({required String workspaceId, required String email, }) {
    return InviteSalesVariablesBuilder(dataConnect, workspaceId: workspaceId,email: email,);
  }
  
  
  RevokeInvitationVariablesBuilder revokeInvitation ({required String workspaceId, required String email, }) {
    return RevokeInvitationVariablesBuilder(dataConnect, workspaceId: workspaceId,email: email,);
  }
  
  
  SetMemberAdminVariablesBuilder setMemberAdmin ({required String workspaceId, required String userId, }) {
    return SetMemberAdminVariablesBuilder(dataConnect, workspaceId: workspaceId,userId: userId,);
  }
  
  
  SetMemberSalesVariablesBuilder setMemberSales ({required String workspaceId, required String userId, }) {
    return SetMemberSalesVariablesBuilder(dataConnect, workspaceId: workspaceId,userId: userId,);
  }
  
  
  RemoveMemberVariablesBuilder removeMember ({required String workspaceId, required String userId, }) {
    return RemoveMemberVariablesBuilder(dataConnect, workspaceId: workspaceId,userId: userId,);
  }
  
  
  AcceptInvitationVariablesBuilder acceptInvitation ({required String workspaceId, required MemberRole role, required String displayName, }) {
    return AcceptInvitationVariablesBuilder(dataConnect, workspaceId: workspaceId,role: role,displayName: displayName,);
  }
  
  
  SetMyRescheduleEmailContentVariablesBuilder setMyRescheduleEmailContent () {
    return SetMyRescheduleEmailContentVariablesBuilder(dataConnect, );
  }

  SetMyRecontactEmailContentVariablesBuilder setMyRecontactEmailContent () {
    return SetMyRecontactEmailContentVariablesBuilder(dataConnect, );
  }

  MyWorkspacesVariablesBuilder myWorkspaces () {
    return MyWorkspacesVariablesBuilder(dataConnect, );
  }
  
  
  ListPipelinesVariablesBuilder listPipelines ({required String workspaceId, }) {
    return ListPipelinesVariablesBuilder(dataConnect, workspaceId: workspaceId,);
  }
  
  
  ListOpportunitiesVariablesBuilder listOpportunities ({required String workspaceId, required String pipelineId, }) {
    return ListOpportunitiesVariablesBuilder(dataConnect, workspaceId: workspaceId,pipelineId: pipelineId,);
  }
  
  
  GetOpportunityVariablesBuilder getOpportunity ({required String workspaceId, required String id, }) {
    return GetOpportunityVariablesBuilder(dataConnect, workspaceId: workspaceId,id: id,);
  }
  
  
  ListAutomationsVariablesBuilder listAutomations ({required String workspaceId, }) {
    return ListAutomationsVariablesBuilder(dataConnect, workspaceId: workspaceId,);
  }
  
  
  ListRunsVariablesBuilder listRuns ({required String workspaceId, required int limit, }) {
    return ListRunsVariablesBuilder(dataConnect, workspaceId: workspaceId,limit: limit,);
  }
  
  
  ListMembersVariablesBuilder listMembers ({required String workspaceId, }) {
    return ListMembersVariablesBuilder(dataConnect, workspaceId: workspaceId,);
  }
  
  
  ListInvitationsVariablesBuilder listInvitations ({required String workspaceId, }) {
    return ListInvitationsVariablesBuilder(dataConnect, workspaceId: workspaceId,);
  }
  
  
  MyInvitationsVariablesBuilder myInvitations () {
    return MyInvitationsVariablesBuilder(dataConnect, );
  }

  MyEmailTemplatesVariablesBuilder myEmailTemplates () {
    return MyEmailTemplatesVariablesBuilder(dataConnect, );
  }

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'crm',
    'talex-crm-d74e8-3-service',
  );

  CrmConnector({required this.dataConnect});
  static CrmConnector get instance {
    
    return CrmConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
