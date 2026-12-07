# Spec Delta

## MODIFIED Requirements

### Requirement: Exportar el historial visible

El historial SHALL ofrecer «Exportar pendientes» para las sesiones visibles según el
filtro activo que no estén marcadas como exportadas, con el mismo comportamiento de
carpeta y el mismo informe. El botón SHALL mostrar el número de rutas pendientes y SHALL
estar desactivado si no hay ninguna. Al terminar, SHALL actualizar el estado de
exportación solo de las sesiones cuyos dos archivos se escribieron correctamente. Las
sesiones ya marcadas SHALL NOT reescribirse.

#### Scenario: Exportar todas las rutas

- **WHEN** el historial muestra todas las rutas, ninguna exportada, y el usuario pulsa
  «Exportar pendientes»
- **THEN** se exportan dos archivos por cada sesión visible y todas quedan marcadas

#### Scenario: Exportar las rutas pendientes

- **WHEN** el historial muestra cinco rutas, dos ya exportadas, y el usuario pulsa
  «Exportar pendientes»
- **THEN** se escriben dos archivos por cada una de las tres pendientes, las dos
  marcadas no se tocan y las tres quedan marcadas

#### Scenario: Contador en el botón

- **WHEN** hay tres rutas pendientes en el filtro activo
- **THEN** el botón indica tres pendientes y el número cambia al cambiar de filtro

#### Scenario: Nada pendiente

- **WHEN** todas las rutas visibles están marcadas como exportadas
- **THEN** el botón está desactivado, la app indica que todo está exportado y no abre el
  selector de carpeta

#### Scenario: Pendientes sin carpeta configurada

- **WHEN** hay rutas pendientes, no hay carpeta configurada y el usuario pulsa el botón
- **THEN** se abre el selector y, si se elige una carpeta, continúa la exportación

#### Scenario: Error parcial en una sesión

- **WHEN** una sesión pendiente falla al exportar y las demás terminan correctamente
- **THEN** las correctas quedan marcadas y la fallida sigue pendiente, y el mensaje
  informa del error

#### Scenario: Reexportar una ruta ya marcada

- **WHEN** el usuario exporta desde el detalle una ruta ya marcada como exportada
- **THEN** se reescriben sus dos archivos y la marca se actualiza según el resultado
