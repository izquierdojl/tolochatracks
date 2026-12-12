# Spec Delta

## ADDED Requirements

### Requirement: Controles de grabación siempre visibles

Durante una grabación en curso, la app SHALL mantener visibles sin necesidad de desplazamiento las acciones principales sobre la grabación (Pausar/Reanudar y Finalizar, o sus variantes cuando hay un error), tanto en pantalla completa como con avisos de estado visibles. Las acciones destructivas secundarias (descartar) SHALL NOT ocupar la barra principal de acciones.

#### Scenario: Controles visibles al grabar

- **WHEN** la grabación está en curso en una pantalla de altura reducida y hay avisos de estado visibles
- **THEN** Pausar y Finalizar se muestran en pantalla sin desplazar el contenido

#### Scenario: Controles en pausa y en error

- **WHEN** la grabación está en pausa, hay pausa automática o se ha producido un error de guardado
- **THEN** la barra de acciones muestra la acción correspondiente a ese estado (Reanudar, Guardar de nuevo/Reintentar) junto a Finalizar o Descartar según el caso

#### Scenario: Precisión junto a la altitud en vivo

- **WHEN** el controlador dispone de precisión GPS actual durante la grabación
- **THEN** la tarjeta de estadísticas la muestra emparejada con la altitud; si aún no hay precisión, muestra «—»
