# TaleX CRM

CRM web en Flutter 3.50: pipelines de venta tipo kanban y reglas automáticas
que actúan cuando una oportunidad cambia de etapa.

```bash
flutter pub get
dart run build_runner build      # genera los .g.dart de los blocs
flutter run -d chrome            # ?s=pipelines o ?s=automatizaciones abre esa sección
flutter test
```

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

"Esperas aceleradas" (activado por defecto) convierte 1 minuto en 1 segundo para probar.

## Para producción

- Cambiar `PipelineLocalDataSource` / `AutomationLocalDataSource` por fuentes remotas
  (Supabase/REST). Solo se toca `app/di/injector.dart`.
- Mover `AutomationEngine` a un worker de backend: las esperas deben sobrevivir al navegador cerrado.
- Cambiar `ConsoleMessagingGateway` por WhatsApp Cloud API y un proveedor de correo.
