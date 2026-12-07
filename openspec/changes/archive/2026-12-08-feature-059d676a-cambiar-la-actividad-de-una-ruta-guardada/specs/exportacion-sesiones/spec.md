# Spec Delta

## ADDED Requirements

### Requirement: Cambio de actividad de una ruta exportada

Cuando cambia la actividad de una sesión marcada como exportada, la app SHALL
desmarcarla como exportada, porque los archivos exportados contienen la actividad
anterior y su nombre la incluye. La app SHALL NOT borrar ni modificar archivos de la
carpeta de exportación por este motivo. La siguiente exportación SHALL escribir los
archivos con el nombre correspondiente a la actividad nueva.

#### Scenario: Ruta exportada que cambia de actividad

- **WHEN** el usuario cambia la actividad de una ruta marcada como exportada
- **THEN** la ruta deja de mostrar el check, entra en las pendientes de exportación y los
  archivos antiguos permanecen en la carpeta

#### Scenario: Reexportar tras el cambio

- **WHEN** el usuario exporta la ruta tras cambiar su actividad
- **THEN** se escriben un GPX y un JSON con la actividad y el nombre nuevos y la ruta
  queda marcada

#### Scenario: Ruta no exportada

- **WHEN** el usuario cambia la actividad de una ruta que no estaba exportada
- **THEN** sigue sin estar exportada y no aparece ningún aviso sobre archivos
