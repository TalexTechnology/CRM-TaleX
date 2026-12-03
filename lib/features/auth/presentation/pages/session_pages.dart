import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../bloc/session_bloc.dart';

/// Marco común: franja de marca a la izquierda, formulario a la derecha.
class _AuthFrame extends StatelessWidget {
  const _AuthFrame({required this.title, required this.subtitle, required this.child});
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final wide = MediaQuery.sizeOf(context).width > 880;
    final form = Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!wide) ...[
                Text('TaleX',
                    style: GoogleFonts.getFont(Tx.display,
                        fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -1.2, color: Tx.ink)),
                const SizedBox(height: 28),
              ],
              Text(title, style: t.headlineSmall),
              const SizedBox(height: 6),
              Text(subtitle, style: t.bodyMedium?.copyWith(color: Tx.inkSoft)),
              const SizedBox(height: 28),
              child,
            ],
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: Tx.paper,
      body: wide
          ? Row(
              children: [
                Container(
                  width: 420,
                  color: Tx.ink,
                  padding: const EdgeInsets.fromLTRB(44, 48, 44, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TaleX',
                          style: GoogleFonts.getFont(Tx.display,
                              fontSize: 34, fontWeight: FontWeight.w800, letterSpacing: -1.4, color: Colors.white)),
                      const Spacer(),
                      Text('Cada lead en su etapa.\nCada seguimiento, a tiempo.',
                          style: GoogleFonts.getFont(Tx.display,
                              fontSize: 30, height: 1.15, fontWeight: FontWeight.w700, color: Colors.white)),
                      const SizedBox(height: 16),
                      Text('Pipelines, oportunidades y reglas automáticas guardadas en tu workspace.',
                          style: t.bodyMedium?.copyWith(color: Colors.white70)),
                      const SizedBox(height: 40),
                      Container(height: 3, width: 56, color: Tx.pulse),
                    ],
                  ),
                ),
                Expanded(child: form),
              ],
            )
          : form,
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);
  final String? text;

  @override
  Widget build(BuildContext context) {
    if (text == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: Tx.crimsonTint, borderRadius: BorderRadius.circular(Tx.r1)),
      child: Text(text!, style: const TextStyle(color: Tx.crimson)),
    );
  }
}

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.state});
  final SessionSignedOut state;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _registering = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<SessionBloc>();
    bloc.add(_registering
        ? SessionRegisterRequested(name: _name.text, email: _email.text, password: _password.text)
        : SessionSignInRequested(email: _email.text, password: _password.text));
  }

  @override
  Widget build(BuildContext context) {
    final busy = widget.state.busy;
    return _AuthFrame(
      title: _registering ? 'Crea tu cuenta' : 'Entra a tu CRM',
      subtitle: _registering ? 'Luego creas el workspace de tu equipo.' : 'Usa tu correo y contraseña.',
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ErrorText(widget.state.error),
            if (_registering) ...[
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Tu nombre'),
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
            ],
            TextField(
              controller: _email,
              decoration: const InputDecoration(labelText: 'Correo'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Contraseña'),
              obscureText: true,
              autofillHints: [_registering ? AutofillHints.newPassword : AutofillHints.password],
              onSubmitted: (_) => busy ? null : _submit(),
            ),
            const SizedBox(height: 22),
            FilledButton(
              onPressed: busy ? null : _submit,
              child: busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_registering ? 'Crear cuenta' : 'Entrar'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: busy ? null : () => setState(() => _registering = !_registering),
              child: Text(_registering ? 'Ya tengo cuenta' : 'No tengo cuenta: registrarme'),
            ),
          ],
        ),
      ),
    );
  }
}

class CreateWorkspacePage extends StatefulWidget {
  const CreateWorkspacePage({super.key, required this.state});
  final SessionNeedsWorkspace state;

  @override
  State<CreateWorkspacePage> createState() => _CreateWorkspacePageState();
}

class _CreateWorkspacePageState extends State<CreateWorkspacePage> {
  late final _name = TextEditingController(text: widget.state.suggestedName);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() => context.read<SessionBloc>().add(SessionWorkspaceCreateRequested(_name.text));

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final s = widget.state;
    final bloc = context.read<SessionBloc>();
    final busy = s.busy;
    return _AuthFrame(
      title: s.invitations.isEmpty ? 'Elige cómo empezar' : 'Te invitaron a un equipo',
      subtitle: 'Sesión: ${s.user.email}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ErrorText(s.error),
          if (s.info != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: Tx.petrolTint, borderRadius: BorderRadius.circular(Tx.r1)),
              child: Text(s.info!, style: const TextStyle(color: Tx.petrol)),
            ),

          // --- Unirse a un equipo ---
          Text('UNIRME A MI EQUIPO', style: t.labelSmall?.copyWith(color: Tx.inkSoft, letterSpacing: 1.2)),
          const SizedBox(height: 10),
          if (!s.user.emailVerified)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: Tx.line),
                borderRadius: BorderRadius.circular(Tx.r2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Verifica tu correo para ver tus invitaciones.', style: t.titleSmall),
                  const SizedBox(height: 4),
                  Text('Así nadie puede entrar a un equipo con un correo que no es suyo.',
                      style: t.bodySmall),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonal(
                        onPressed: busy ? null : () => bloc.add(const SessionVerificationChecked()),
                        child: const Text('Ya verifiqué'),
                      ),
                      TextButton(
                        onPressed: busy ? null : () => bloc.add(const SessionVerificationResent()),
                        child: const Text('Reenviar correo'),
                      ),
                    ],
                  ),
                ],
              ),
            )
          else if (s.invitations.isEmpty)
            Row(
              children: [
                Expanded(
                  child: Text('No tienes invitaciones. Pídele al administrador que te invite con este correo.',
                      style: t.bodySmall),
                ),
                IconButton(
                  tooltip: 'Buscar de nuevo',
                  onPressed: busy ? null : () => bloc.add(const SessionVerificationChecked()),
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            )
          else
            for (final inv in s.invitations)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                decoration: BoxDecoration(
                  border: Border.all(color: Tx.petrol.withValues(alpha: .4)),
                  borderRadius: BorderRadius.circular(Tx.r2),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(inv.workspaceName, style: t.titleSmall),
                          Text(
                            '${inv.role.label}${inv.invitedBy.isEmpty ? '' : ' · invita ${inv.invitedBy}'}',
                            style: t.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: busy ? null : () => bloc.add(SessionInvitationAccepted(inv)),
                      child: const Text('Unirme'),
                    ),
                  ],
                ),
              ),

          const SizedBox(height: 26),
          Text('O CREAR MI PROPIO WORKSPACE', style: t.labelSmall?.copyWith(color: Tx.inkSoft, letterSpacing: 1.2)),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Nombre del workspace', hintText: 'Ej. TaleX Ventas'),
            onSubmitted: (_) => busy ? null : _submit(),
          ),
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: busy ? null : _submit,
            child: busy
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Crear y entrar como propietario'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: busy ? null : () => bloc.add(const SessionSignOutRequested()),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}

class SessionErrorPage extends StatelessWidget {
  const SessionErrorPage({super.key, required this.state});
  final SessionFailure state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SessionBloc>();
    return _AuthFrame(
      title: 'No pudimos cargar tu workspace',
      subtitle: 'Revisa la conexión o que SQL Connect esté desplegado.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ErrorText(state.message),
          FilledButton(
            onPressed: () => bloc.add(const SessionRetryRequested()),
            child: const Text('Reintentar'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => bloc.add(const SessionSignOutRequested()),
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }
}
