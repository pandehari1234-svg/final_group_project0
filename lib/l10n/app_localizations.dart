import 'package:flutter/widgets.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
    Locale('zh'),
    Locale('ar'),
    Locale('es'),
  ];

  static const Map<String, String> languageNames = <String, String>{
    'en': 'English',
    'ne': 'नेपाली (Nepali)',
    'zh': '中文 (Chinese)',
    'ar': 'العربية (Arabic)',
    'es': 'Español (Spanish)',
  };

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final AppLocalizations? localizations =
        Localizations.of<AppLocalizations>(context, AppLocalizations);
    return localizations ?? AppLocalizations(const Locale('en'));
  }

  static const Map<String, Map<String, String>> _localizedValues =
      <String, Map<String, String>>{
    'en': <String, String>{
      'appTitle': 'Smart Meeting Assistant',
      'home': 'Home',
      'schedules': 'Schedules',
      'calendar': 'Monthly Calendar',
      'worldClock': 'World Clock',
      'profiles': 'Profiles',
      'settings': 'Settings',
      'privacy': 'Privacy & Security',
      'addSchedule': 'Add Schedule',
      'noSchedules': 'No schedules yet',
      'save': 'Save',
      'delete': 'Delete',
      'language': 'Language',
      'english': 'English',
      'spanish': 'Spanish',
      'addCity': 'Add City',
      'cityName': 'City Name',
      'country': 'Country',
      'utcOffset': 'UTC Offset',
      'timezone': 'Timezone',
      'edit': 'Edit',
      'cancel': 'Cancel',
      'noWorldCities': 'No world cities added',
      'defaultReminder': 'Default Reminder Minutes',
      'privacyMode': 'Privacy Mode',
      'privacyModeDesc': 'Hide sensitive details in shared screens',
      'appLock': 'App Lock',
      'biometric': 'Biometric Lock',
      'pinCode': 'PIN Code',
    },
    'ne': <String, String>{
      'appTitle': 'स्मार्ट मिटिङ सहायक',
      'home': 'गृह',
      'schedules': 'तालिका',
      'calendar': 'मासिक क्यालेन्डर',
      'worldClock': 'विश्व घडी',
      'profiles': 'प्रोफाइल',
      'settings': 'सेटिङ',
      'privacy': 'गोपनीयता र सुरक्षा',
      'addSchedule': 'तालिका थप्नुहोस्',
      'noSchedules': 'अहिलेसम्म तालिका छैन',
      'save': 'सेभ',
      'delete': 'हटाउनुहोस्',
      'language': 'भाषा',
      'english': 'अंग्रेजी',
      'nepali': 'नेपाली',
      'addCity': 'शहर थप्नुहोस्',
      'cityName': 'शहरको नाम',
      'country': 'देश',
      'utcOffset': 'UTC अफसेट',
      'timezone': 'समय क्षेत्र',
      'edit': 'सम्पादन गर्नुहोस्',
      'cancel': 'रद्द गर्नुहोस्',
      'noWorldCities': 'कुनै विश्व शहर थपिएको छैन',
      'defaultReminder': 'पूर्वनिर्धारित स्मरण मिनेट',
      'privacyMode': 'गोपनीयता मोड',
      'privacyModeDesc': 'संवेदनशील विवरणहरू लुकाउनुहोस्',
      'appLock': 'ऐप लक',
      'biometric': 'बायोमेट्रिक लक',
      'pinCode': 'PIN कोड',
    },
    'zh': <String, String>{
      'appTitle': '智能会议助手',
      'home': '主页',
      'schedules': '日程表',
      'calendar': '月历',
      'worldClock': '世界时钟',
      'profiles': '个人资料',
      'settings': '设置',
      'privacy': '隐私和安全',
      'addSchedule': '添加日程',
      'noSchedules': '还没有日程',
      'save': '保存',
      'delete': '删除',
      'language': '语言',
      'english': '英文',
      'spanish': '西班牙语',
      'addCity': '添加城市',
      'cityName': '城市名称',
      'country': '国家',
      'utcOffset': 'UTC偏移',
      'timezone': '时区',
      'edit': '编辑',
      'cancel': '取消',
      'noWorldCities': '未添加世界城市',
      'defaultReminder': '默认提醒分钟',
      'privacyMode': '隐私模式',
      'privacyModeDesc': '隐藏共享屏幕中的敏感详情',
      'appLock': '应用锁',
      'biometric': '生物识别锁',
      'pinCode': 'PIN码',
    },
    'ar': <String, String>{
      'appTitle': 'مساعد الاجتماع الذكي',
      'home': 'الرئيسية',
      'schedules': 'الجداول الزمنية',
      'calendar': 'التقويم الشهري',
      'worldClock': 'الساعة العالمية',
      'profiles': 'الملفات الشخصية',
      'settings': 'الإعدادات',
      'privacy': 'الخصوصية والأمان',
      'addSchedule': 'إضافة جدول زمني',
      'noSchedules': 'لا توجد جداول زمنية حتى الآن',
      'save': 'حفظ',
      'delete': 'حذف',
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'spanish': 'الإسبانية',
      'addCity': 'إضافة مدينة',
      'cityName': 'اسم المدينة',
      'country': 'الدولة',
      'utcOffset': 'إزاحة التوقيت العالمي',
      'timezone': 'المنطقة الزمنية',
      'edit': 'تحرير',
      'cancel': 'إلغاء',
      'noWorldCities': 'لم تتم إضافة مدن عالمية',
      'defaultReminder': 'دقائق التذكير الافتراضية',
      'privacyMode': 'وضع الخصوصية',
      'privacyModeDesc': 'إخفاء التفاصيل الحساسة في الشاشات المشتركة',
      'appLock': 'قفل التطبيق',
      'biometric': 'القفل البيومتري',
      'pinCode': 'رمز PIN',
    },
    'es': <String, String>{
      'appTitle': 'Asistente Inteligente de Reuniones',
      'home': 'Inicio',
      'schedules': 'Horarios',
      'calendar': 'Calendario Mensual',
      'worldClock': 'Reloj Mundial',
      'profiles': 'Perfiles',
      'settings': 'Configuración',
      'privacy': 'Privacidad y Seguridad',
      'addSchedule': 'Agregar Horario',
      'noSchedules': 'Sin horarios aún',
      'save': 'Guardar',
      'delete': 'Eliminar',
      'language': 'Idioma',
      'english': 'Inglés',
      'spanish': 'Español',
      'addCity': 'Agregar Ciudad',
      'cityName': 'Nombre de la Ciudad',
      'country': 'País',
      'utcOffset': 'Desplazamiento UTC',
      'timezone': 'Zona Horaria',
      'edit': 'Editar',
      'cancel': 'Cancelar',
      'noWorldCities': 'Sin ciudades mundiales agregadas',
      'defaultReminder': 'Minutos de Recordatorio Predeterminados',
      'privacyMode': 'Modo de Privacidad',
      'privacyModeDesc': 'Ocultar detalles sensibles en pantallas compartidas',
      'appLock': 'Bloqueo de Aplicación',
      'biometric': 'Bloqueo Biométrico',
      'pinCode': 'Código PIN',
    },
  };

  String text(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales
        .map((Locale item) => item.languageCode)
        .contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) {
    return false;
  }
}
