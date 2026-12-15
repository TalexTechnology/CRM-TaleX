# TaleX CRM

CRM web en Flutter 3.50: pipelines de venta tipo kanban y reglas automáticas
que actúan cuando una oportunidad cambia de etapa.

```bash
flutter pub get
dart run build_runner build      # genera los .g.dart de los blocs
flutter run -d chrome            # ?s=pipelines o ?s=automatizaciones abre esa sección
flutter test
```

## Publicación en ColombiaHosting

Al abrir o actualizar un PR hacia `main`, GitHub Actions compara la versión de
`pubspec.yaml` y los cambios que se integrarían, y revisa el formato del diff.
El resumen aparece en GitHub Actions y permite mantener la misma versión.

Al hacer push directo a `main` o integrar un PR, GitHub Actions valida la
configuración FTPS, compila una sola vez y sube `build/web` por FTPS explícito
(puerto 21).

En GitHub, crea el entorno `colombiahosting` en **Settings → Environments**
y configura estos valores:

| Tipo | Nombre | Valor |
| --- | --- | --- |
| Variable | `COLOMBIAHOSTING_FTP_HOST` | Nombre del servidor FTPS que muestra cPanel, sin protocolo ni puerto. |
| Variable | `COLOMBIAHOSTING_FTP_DIRECTORY` | Ruta del sitio vista desde la cuenta FTPS. Usa `/` si la cuenta apunta directamente a la raíz web, o `/public_html` si apunta al directorio principal de cPanel y el dominio usa esa carpeta. |
| Secreto | `COLOMBIAHOSTING_FTP_USER` | Usuario de la cuenta FTPS. |
| Secreto | `COLOMBIAHOSTING_FTP_PASSWORD` | Contraseña de la cuenta FTPS. |

El flujo está configurado para servir el CRM desde la raíz de su dominio o subdominio.
Selecciona en cPanel la carpeta pública de ese dominio. La publicación
sobrescribe los archivos del build y conserva los demás archivos del servidor.

## Arquitectura

```
lib/
  app/                 DI (get_it), tema, shell, widgets compartidos
  core/                Result/Failure, UseCase, bus de eventos de dominio, utilidades
  features/
    pipeline/          pipelines, etapas, oportunidades (kanban)
    automation/        reglas, motor, ejecuciones
      domain/          entidades, contratos de repositorio, casos de uso, servicios
      data/            modelos JSON, fuentes de datos, repositorios, gateways
      presentation/    bloc (+ .g.dart), páginas, widgets
packages/
  talex_bloc_annotations   @blocUnion
  talex_bloc_gen           generador del .g.dart del bloc
```

Flujo: Widget → Bloc → UseCase → Repository (contrato) ← RepositoryImpl → DataSource.
El dominio no importa Flutter.

## BLoC sin freezed

Estados y eventos son clases `sealed` + `Equatable`. Cada bloc tiene
`part 'x_bloc.g.dart';` y su estado lleva `@blocUnion`. El generador escribe
`map`, `maybeMap` y `mapOrNull` en ese `.g.dart`:

```dart
state.map(
  loading: (_) => const CircularProgressIndicator(),
  empty:   (_) => const EmptyBoard(),
  failure: (s) => Text(s.message),
  loaded:  (s) => Board(state: s),
);
```

El nombre del parámetro sale de quitar el prefijo de la base:
`BoardLoaded` → `loaded`, `EditorSaved` (base `PipelineEditorState`) → `saved`.

## Reglas automáticas

1. `MoveOpportunity` guarda el cambio y publica `OpportunityStageChanged` en el `DomainEventBus`.
2. `AutomationEngine` escucha el bus y busca reglas activas cuyo disparador coincide.
3. Ejecuta los pasos en orden: Esperar, Continuar solo si sigue en etapa, Enviar WhatsApp,
   Enviar correo, Mover a etapa. Cada ejecución queda en `AutomationRun` (visible en vivo).
4. Una regla puede disparar otra (máximo 4 niveles); nunca se redispara a sí misma.

Las esperas son reales por defecto. Activa **Esperas aceleradas** para que
cada minuto se ejecute como un segundo. Mantén abierta la pestaña del CRM
mientras se ejecuta la regla.

### Probar el correo

```powershell
flutter run -d chrome --dart-define=AUTOMATION_EMAIL_PREVIEW=true
```

En **Automatizaciones → Plantillas de prueba**, elige **Correo inmediato** o
**Correo tras un minuto**. Guarda y activa una regla a la vez. En el tablero,
mueve un contacto con un correo válido a la etapa indicada por el disparador.
En **Ejecuciones → Ver detalle** puedes revisar remitente, destinatario, asunto,
cuerpo y marcas de tiempo. Para comprobar la condición de la segunda regla,
mueve la oportunidad fuera de la etapa antes de que termine la espera.
El correo admite la variable `{{fecha_llamada}}` si quieres incluir la cita
agendada en el mensaje.

### Habilitar el envío real por SMTP

1. En `functions/.env` configura el servidor y puerto SMTP. Para TaleX:

   ```dotenv
   AUTOMATION_SMTP_HOST=mail.talex.com.co
   AUTOMATION_SMTP_PORT=465
   ```

   El servicio admite TLS en los puertos 465 y 587. El archivo está excluido
   de Git y contiene únicamente configuración sin credenciales.
   Para autorizar envíos, configura también `AUTOMATION_CRM_CONNECTOR` con la
   ruta del conector SQL Connect y `AUTOMATION_CRM_APP_ID` con el ID de la app.
2. Verifica el dominio remitente en un proveedor que autorice enviar desde sus
   direcciones con credenciales SMTP de servicio. En Firebase, guarda el secreto
   `AUTOMATION_SERVICE_SMTP` con los datos del proveedor. Carga el valor
   directamente en Secret Manager.

   ```json
   {
     "senderDomain": "talex.com.co",
     "host": "SMTP_DEL_PROVEEDOR",
     "port": 465,
     "user": "USUARIO_SMTP_DE_SERVICIO",
     "password": "CREDENCIAL_SMTP_DE_SERVICIO"
   }
   ```

   El remitente, la firma y la dirección de respuesta corresponden a quien
   creó la oportunidad. El servidor verifica esa cuenta en Firebase
   Authentication. También comprueba que el destinatario coincida con el
   contacto de una oportunidad a la que tenga acceso quien ejecutó la regla.

3. Con Node.js 22, instala las dependencias mediante `npm ci --prefix functions`.
   Publica el conector con `firebase deploy --only dataconnect`. Luego publica
   la función con `firebase deploy --only functions:sendOpportunityCreatorEmail`.
   La cuenta de servicio de la función necesita permiso para consultar
   usuarios en Firebase Authentication.
4. Abre la versión actualizada del CRM sin el parámetro de simulación e inicia
   sesión con una cuenta verificada del equipo. Activa una regla
   de prueba con un contacto cuyo buzón controles y comprueba la recepción.

## Para producción

- Mover `AutomationEngine` a un worker de backend: las esperas deben sobrevivir al navegador cerrado.
- Integrar WhatsApp Cloud API para entregar los mensajes de WhatsApp.
