abstract final class AppStrings {
  // ── Onboarding ─────────────────────────────────────────────────────────
  static const String onboardingWelcomeTitle = 'Bienvenido a Grove';
  static const String onboardingWelcomeSubtitle =
      'Tu espacio tranquilo para\nentender tu dinero.';
  static const String onboardingNameTitle = '¿Cómo te llamas?';
  static const String onboardingNameHint = 'Tu nombre';
  static const String onboardingNameSubtitle = 'Te llamaremos así cada día.';
  static const String onboardingIncomeTitle = '¿Cuánto ganas al mes?';
  static const String onboardingIncomeHint = '0.00';
  static const String onboardingIncomeSubtitle =
      'Para ayudarte a entender tu progreso.\nPuedes cambiarlo después.';
  static const String onboardingCategoriesTitle = '¿En qué sueles gastar?';
  static const String onboardingCategoriesSubtitle =
      'Elige las categorías que más uses.\nLas detectaremos automáticamente.';
  static const String onboardingSavingsTitle = '¿Qué porcentaje quieres ahorrar?';
  static const String onboardingSavingsSubtitle =
      'La regla 50/30/20 sugiere ahorrar el 20%.\nTú decides qué funciona para ti.';
  static const String onboardingContinue = 'Continuar';
  static const String onboardingFinish = 'Empezar Grove';
  static const String onboardingSkip = 'Saltar';

  // ── Home ───────────────────────────────────────────────────────────────
  static const String homeInputHint = '¿En qué te fuiste hoy?';
  static const String homeInputHintAlt = 'ej. café 45 o super 320';
  static const String homeEmptyTitle = 'Día sin gastos';
  static const String homeEmptySubtitle = 'Empieza escribiendo lo que gastaste';
  static const String homeSectionToday = 'Hoy';
  static const String homeTodayTotal = 'Total de hoy';
  static const String homeSwipeHint = 'Desliza para borrar';
  static const String homeDeletedSnack = 'Gasto eliminado';
  static const String homeUndoLabel = 'Deshacer';
  static const String homeGreetingMorning = 'Buenos días';
  static const String homeGreetingAfternoon = 'Buenas tardes';
  static const String homeGreetingEvening = 'Buenas noches';

  // ── Dashboard ──────────────────────────────────────────────────────────
  static const String dashboardTitle = 'Resumen';
  static const String dashboardBalance = 'Balance del mes';
  static const String dashboardSpent = 'Gastado';
  static const String dashboardSaved = 'Guardado';
  static const String dashboardBudget = 'Presupuesto';
  static const String dashboardCategories = 'Por categoría';
  static const String dashboardTrend = 'Tendencia';
  static const String dashboardGoals = 'Tus metas';
  static const String dashboardSeeAll = 'Ver todo';
  static const String dashboardNoData = 'Sin datos este mes';
  static const String dashboardPositive = '¡Vas muy bien!';
  static const String dashboardWarning = 'Revisa tus gastos';

  // ── Transactions ───────────────────────────────────────────────────────
  static const String transactionsTitle = 'Movimientos';
  static const String transactionsSearch = 'Buscar gasto...';
  static const String transactionsEmpty = 'Sin movimientos';
  static const String transactionsEmptySearch = 'Sin resultados';
  static const String transactionsAll = 'Todos';
  static const String transactionsDeleteConfirm = '¿Eliminar este gasto?';
  static const String transactionsDelete = 'Eliminar';
  static const String transactionsCancel = 'Cancelar';

  // ── Goals ──────────────────────────────────────────────────────────────
  static const String goalsTitle = 'Metas';
  static const String goalsEmpty = 'Sin metas aún';
  static const String goalsEmptySubtitle = 'Crea una meta para empezar a ahorrar';
  static const String goalsAdd = 'Nueva meta';
  static const String goalsNameHint = 'Nombre de la meta';
  static const String goalsAmountHint = 'Monto objetivo';
  static const String goalsDateHint = 'Fecha objetivo';
  static const String goalsSave = 'Guardar meta';
  static const String goalsCompleted = '¡Meta alcanzada!';
  static const String goalsProgress = 'de avance';
  static const String goalsRemaining = 'restante';

  // ── Analytics ─────────────────────────────────────────────────────────
  static const String analyticsTitle = 'Análisis';
  static const String analyticsInsights = 'Tendencias';
  static const String analyticsTopCategory = 'Tu mayor gasto';
  static const String analyticsAvgDay = 'Promedio diario';
  static const String analyticsVsLastMonth = 'vs mes pasado';
  static const String analyticsPositiveNote =
      'Cada peso que rastreas es un paso hacia tus metas.';

  // ── Settings ──────────────────────────────────────────────────────────
  static const String settingsTitle = 'Ajustes';
  static const String settingsProfile = 'Perfil';
  static const String settingsName = 'Nombre';
  static const String settingsCurrency = 'Moneda';
  static const String settingsIncome = 'Ingreso mensual';
  static const String settingsSavingsGoal = 'Meta de ahorro';
  static const String settingsData = 'Datos';
  static const String settingsExport = 'Exportar datos';
  static const String settingsClear = 'Borrar todo';
  static const String settingsClearConfirm =
      '¿Borrar todos los datos? Esta acción no se puede deshacer.';
  static const String settingsVersion = 'Grove';
  static const String settingsSave = 'Guardar cambios';

  // ── General ────────────────────────────────────────────────────────────
  static const String currencySymbol = '\$';
  static const String errorInvalidInput = 'Escribe descripción y monto. Ej: café 45';
  static const String errorAmountTooLarge = 'El monto es demasiado grande';
  static const String close = 'Cerrar';
  static const String done = 'Listo';
  static const String edit = 'Editar';
  static const String delete = 'Eliminar';
  static const String cancel = 'Cancelar';
  static const String save = 'Guardar';
  static const String confirm = 'Confirmar';
}
