// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'TerraSense';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get loginWithGoogle => 'Iniciar sesión con Google';

  @override
  String get signInCancelled => 'Inicio cancelado';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get devices => 'Dispositivos';

  @override
  String get settings => 'Ajustes';

  @override
  String get enter => 'Ingresar';

  @override
  String get read => 'Leer';

  @override
  String get noCycles => 'Sin ciclos';

  @override
  String cycleInfo(int number, String date, int bags) {
    return 'Ciclo $number — $date ($bags bolsas)';
  }

  @override
  String get syncStatus => 'Sincronización';

  @override
  String get syncing => 'Sincronizando…';

  @override
  String get syncedJustNow => 'Sincronizado';

  @override
  String syncedMinAgo(int min) {
    return 'Hace $min min';
  }

  @override
  String get tapToSync => 'Toca para sincronizar';

  @override
  String pendingUploadsCount(int count) {
    return '$count pendientes — toca para sincronizar';
  }

  @override
  String get cycle => 'Ciclo';

  @override
  String get currentCycle => 'Ciclo actual';

  @override
  String get editToSwitch => 'Editar para cambiar';

  @override
  String get enterNewCycle => 'Ingrese nuevo ciclo';

  @override
  String get newCycle => 'Nuevo ciclo';

  @override
  String newCycleTitle(int number) {
    return 'Nuevo Ciclo ($number)';
  }

  @override
  String switchedToCycle(int number) {
    return 'Cambió al ciclo $number.';
  }

  @override
  String get switchCycleTitle => 'Cambiar a ciclo existente';

  @override
  String switchCycleBody(int number, String startDate) {
    return 'El ciclo $number ya existe (inicio $startDate). ¿Cambiar a él?';
  }

  @override
  String get switchAction => 'Cambiar';

  @override
  String cycleCreated(int number, int bags) {
    return 'Ciclo $number creado ($bags bolsas).';
  }

  @override
  String get cycleCreateFailed => 'Error al crear ciclo en la nube.';

  @override
  String get invalidCycleNumber => 'Ingrese un número de ciclo válido.';

  @override
  String get numberOfBags => 'Número de bolsas';

  @override
  String get required => 'Requerido';

  @override
  String get mustBePositive => 'Debe ser > 0';

  @override
  String get next => 'Siguiente';

  @override
  String get startDate => 'Inicio';

  @override
  String get start => 'Inicio';

  @override
  String get bags => 'Bolsas';

  @override
  String get dayLabel => 'Día';

  @override
  String dayValue(int day) {
    return 'Día: $day';
  }

  @override
  String entryDateTime(String dateTime) {
    return 'Entrada: $dateTime';
  }

  @override
  String get temperatures => 'Temperaturas';

  @override
  String get roomTemp => 'Aire (°C)';

  @override
  String get bag1 => 'Bolsa 1 (°C)';

  @override
  String get bag2 => 'Bolsa 2 (°C)';

  @override
  String get bag3 => 'Bolsa 3 (°C)';

  @override
  String get bag4 => 'Bolsa 4 (°C)';

  @override
  String get room => 'Sala';

  @override
  String get humidity => 'Humedad (%)';

  @override
  String get co2 => 'CO₂ (ppm)';

  @override
  String get damper => 'Damper';

  @override
  String get ventilation => 'Ventilación (%)';

  @override
  String get recirculation => 'Recirculación (%)';

  @override
  String get irrigationAndObs => 'Riegos y Observaciones';

  @override
  String get irrigation => 'Riegos (L)';

  @override
  String get observations => 'Observaciones';

  @override
  String get save => 'Guardar';

  @override
  String get saveData => 'Guardar';

  @override
  String get dataSaved => 'Datos guardados.';

  @override
  String get fixErrors => 'Corrija los errores.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get error => 'Error';

  @override
  String get retry => 'Reintentar';

  @override
  String get dismiss => 'Descartar';

  @override
  String get ok => 'Aceptar';

  @override
  String get invalidNumber => 'Número inválido';

  @override
  String get invalidInteger => 'Entero inválido';

  @override
  String get tempRange => '10–40 °C';

  @override
  String get humidityRange => '0–100 %';

  @override
  String get co2Range => '0–5000 ppm';

  @override
  String get percentRange => '0–100 %';

  @override
  String get cannotBeNegative => 'No negativo';

  @override
  String get selectCycle => 'Seleccione un ciclo arriba.';

  @override
  String get noData => 'Sin datos.';

  @override
  String get headersOnly => 'Solo encabezados — sin registros aún.';

  @override
  String get noCyclesForDevice => 'Sin ciclos para este dispositivo.';

  @override
  String noDataForCycle(int number) {
    return 'Sin datos para ciclo $number (local y nube).';
  }

  @override
  String errorReading(String detail) {
    return 'Error al leer: $detail';
  }

  @override
  String readTitle(String device) {
    return '$device — Leer';
  }

  @override
  String cycleChip(int number, String date) {
    return 'Ciclo $number\n$date';
  }

  @override
  String get about => 'Acerca de';

  @override
  String get account => 'Cuenta';

  @override
  String get themeMode => 'Tema';

  @override
  String get systemTheme => 'Sistema';

  @override
  String get lightTheme => 'Claro';

  @override
  String get darkTheme => 'Oscuro';

  @override
  String get loadingCycles => 'Cargando...';

  @override
  String get errorLoadingCycles => 'Error al cargar ciclos';

  @override
  String get colorPalette => 'Paleta de colores';

  @override
  String get unauthorizedAccount => 'Cuenta no autorizada';
}
