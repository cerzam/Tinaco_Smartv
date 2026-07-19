import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/setting_row.dart';
import '../widgets/surface_card.dart';

/// Pantalla "Configuración": parámetros del tinaco/sensor y alertas/conexión.
///
/// Estado local de ejemplo (dummy). Los valores se escriben a Firebase
/// en feature/tv-firebase-control.
class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  int _alturaCm = 120;
  int _intervaloSeg = 30;
  bool _notificaciones = true;
  bool _baseDatosSync = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: ScreenHeader(
                  kicker: 'Parámetros del sistema',
                  title: 'Configuración',
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  Text(
                    'Firmware',
                    style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'v1.4.2',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TINACO Y SENSOR',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const Divider(color: AppColors.borderSubtle, height: 18),
                        SettingRow(
                          title: 'Capacidad del tinaco',
                          description: 'Volumen total en litros',
                          trailing: const SettingValue('1,100 L'),
                        ),
                        SettingRow(
                          title: 'Altura del tinaco',
                          description: 'Distancia sensor-fondo',
                          trailing: SettingStepper(
                            value: '$_alturaCm cm',
                            onDecrement: () => setState(
                              () => _alturaCm = (_alturaCm - 5).clamp(10, 500),
                            ),
                            onIncrement: () => setState(
                              () => _alturaCm = (_alturaCm + 5).clamp(10, 500),
                            ),
                          ),
                        ),
                        SettingRow(
                          title: 'Distancia mínima',
                          description: 'Calibración a tinaco lleno',
                          trailing: const SettingValue('3 cm'),
                        ),
                        SettingRow(
                          title: 'Intervalo de lectura',
                          description: 'Frecuencia del sensor HC-SR04',
                          trailing: SettingStepper(
                            value: '$_intervaloSeg s',
                            onDecrement: () => setState(
                              () => _intervaloSeg = (_intervaloSeg - 5).clamp(5, 300),
                            ),
                            onIncrement: () => setState(
                              () => _intervaloSeg = (_intervaloSeg + 5).clamp(5, 300),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: SurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'ALERTAS Y CONEXIÓN',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        const Divider(color: AppColors.borderSubtle, height: 18),
                        SettingRow(
                          title: 'Nivel bajo',
                          description: 'Notificar por debajo de este %',
                          trailing: const SettingValue('30%'),
                        ),
                        SettingRow(
                          title: 'Nivel crítico',
                          description: 'Alerta urgente',
                          trailing: const SettingValue('15%'),
                        ),
                        SettingRow(
                          title: 'Notificaciones',
                          description: 'Avisos en pantalla',
                          trailing: SettingSwitch(
                            value: _notificaciones,
                            onChanged: (v) => setState(() => _notificaciones = v),
                          ),
                        ),
                        const SettingRow(
                          title: 'Red Wi-Fi',
                          description: 'ESP8266 — MODEM_CASA',
                          trailing: SettingStatusPill(label: 'Conectado', connected: true),
                        ),
                        SettingRow(
                          title: 'Base de datos',
                          description: 'Sincronización Firebase RTDB',
                          trailing: SettingSwitch(
                            value: _baseDatosSync,
                            onChanged: (v) => setState(() => _baseDatosSync = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
