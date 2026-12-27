import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'sincronizacion_controller.dart';

class SeccionServidor extends StatefulWidget {
  const SeccionServidor({super.key});

  @override
  State<SeccionServidor> createState() => _SeccionServidorState();
}

class _SeccionServidorState extends State<SeccionServidor>
    with AutomaticKeepAliveClientMixin {
  final _url = TextEditingController();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _probando = false;
  bool _guardando = false;
  ResultadoPrueba? _resultado;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final configuracion = context
        .read<SincronizacionController?>()
        ?.configuracion;
    _url.text = configuracion?.url ?? '';
    _correo.text = configuracion?.correo ?? '';
  }

  @override
  void dispose() {
    _url.dispose();
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _probar(SincronizacionController controlador) async {
    setState(() {
      _probando = true;
      _resultado = null;
    });
    final resultado = await controlador.probar(
      _url.text,
      _correo.text,
      _contrasena.text,
    );
    if (!mounted) return;
    setState(() {
      _probando = false;
      _resultado = resultado;
    });
  }

  Future<void> _guardar(SincronizacionController controlador) async {
    setState(() {
      _guardando = true;
      _resultado = null;
    });
    final error = await controlador.guardar(
      _url.text,
      _correo.text,
      _contrasena.text,
    );
    if (!mounted) return;
    setState(() {
      _guardando = false;
      if (error != null) {
        _resultado = ResultadoPrueba(correcto: false, mensaje: error);
        return;
      }
      _url.text = controlador.configuracion!.url;
      _correo.text = controlador.configuracion!.correo;
      _contrasena.clear();
      _resultado = const ResultadoPrueba(
        correcto: true,
        mensaje: 'Servidor guardado.',
      );
    });
  }

  Future<void> _quitar(SincronizacionController controlador) async {
    final quitar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitar servidor'),
        content: const Text(
          'Se borrarán la dirección y la contraseña del móvil. Tus rutas no se '
          'borran, ni aquí ni en el servidor.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (quitar != true) return;
    await controlador.quitar();
    if (!mounted) return;
    setState(() {
      _url.clear();
      _correo.clear();
      _contrasena.clear();
      _resultado = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controlador = context.watch<SincronizacionController?>();
    if (controlador == null) return const SizedBox.shrink();
    final tema = Theme.of(context);
    final suave = tema.textTheme.bodySmall?.copyWith(
      color: tema.colorScheme.onSurfaceVariant,
    );
    final ocupado = _probando || _guardando;
    final aviso = controlador.aviso;
    final resultado = _resultado;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TolochaTracks-web', style: tema.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
              'Opcional. Si guardas tu propio servidor, cada ruta nueva se '
              'enviará sola a él al guardarla.',
              style: suave,
            ),
            if (aviso != null) ...[
              const SizedBox(height: 8),
              Text(aviso, style: TextStyle(color: tema.colorScheme.error)),
            ],
            const SizedBox(height: 12),
            TextField(
              key: const Key('servidor-url'),
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'URL del servidor',
                hintText: 'https://rutas.ejemplo.es',
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('servidor-correo'),
              controller: _correo,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Correo'),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('servidor-contrasena'),
              controller: _contrasena,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: 'Contraseña',
                helperText: controlador.configurado
                    ? 'Déjala vacía para conservar la guardada.'
                    : null,
              ),
            ),
            if (resultado != null) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    resultado.correcto
                        ? Icons.check_circle_outline
                        : Icons.error_outline,
                    size: 18,
                    color: resultado.correcto
                        ? tema.colorScheme.primary
                        : tema.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(resultado.mensaje)),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: ocupado ? null : () => _probar(controlador),
                  icon: _probando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wifi_tethering),
                  label: const Text('Probar servicio…'),
                ),
                FilledButton(
                  onPressed: ocupado ? null : () => _guardar(controlador),
                  child: const Text('Guardar'),
                ),
                if (controlador.configurado)
                  TextButton(
                    onPressed: ocupado ? null : () => _quitar(controlador),
                    child: const Text('Quitar servidor'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
