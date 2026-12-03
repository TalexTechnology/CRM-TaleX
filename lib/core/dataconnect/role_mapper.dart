import '../session/member_role.dart';
import 'generated/crm.dart' as dc;

MemberRole roleFromDc(dc.EnumValue<dc.MemberRole> r) => switch (r) {
      dc.Known(value: dc.MemberRole.OWNER) => MemberRole.owner,
      dc.Known(value: dc.MemberRole.ADMIN) => MemberRole.admin,
      _ => MemberRole.sales,
    };

dc.MemberRole roleToDc(MemberRole r) => switch (r) {
      MemberRole.owner => dc.MemberRole.OWNER,
      MemberRole.admin => dc.MemberRole.ADMIN,
      MemberRole.sales => dc.MemberRole.SALES,
    };
