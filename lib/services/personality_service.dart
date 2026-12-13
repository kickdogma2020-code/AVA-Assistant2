import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'calendar_reminder_service.dart';
import 'conversational_memory_service.dart';
import 'hermes_evolution_service.dart';
import 'todo_service.dart';

enum PersonalityArchetype {
  jarvis,
  companion,
  cyberpunk,
  executive,
}

enum HumorLevel {
  none,
  subtle,
  high,
}

enum FormalityLevel {
  casual,
  balanced,
  formal,
}

enum DetectedEmotion {
  neutral,
  stressed,
  urgent,
  happy,
  tired,
  frustrated,
}

class PersonalityService extends ChangeNotifier {
  PersonalityService._();
  static final PersonalityService instance = PersonalityService._();

  static const _archetypeKey = 'personality_archetype';
  static const _humorKey = 'personality_humor';
  static const _formalityKey = 'personality_formality';
  static const _emotionalAwarenessKey = 'personality_emotional_awareness';

  PersonalityArchetype _archetype = PersonalityArchetype.jarvis;
  HumorLevel _humor = HumorLevel.subtle;
  FormalityLevel _formality = FormalityLevel.balanced;
  bool _emotionalAwarenessEnabled = true;
  bool _initialized = false;

  PersonalityArchetype get archetype => _archetype;
  HumorLevel get humor => _humor;
  FormalityLevel get formality => _formality;
  bool get emotionalAwarenessEnabled => _emotionalAwarenessEnabled;

  String get archetypeDescription {
    switch (_archetype) {
      case PersonalityArchetype.jarvis:
        return 'AVA — интеллектуальный голосовой ассистент со спокойным, уверенным и тактичным характером.';
      case PersonalityArchetype.companion:
        return 'Тёплый, заботливый и чуткий собеседник с живым интересом.';
      case PersonalityArchetype.cyberpunk:
        return 'Технологичный, остроумный и лаконичный хакер-помощник.';
      case PersonalityArchetype.executive:
        return 'Деловой ассистент — чёткость, факты и минимум лишних слов.';
    }
  }

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    final prefs = await SharedPreferences.getInstance();

    final archStr = prefs.getString(_archetypeKey) ?? 'jarvis';
    _archetype = PersonalityArchetype.values.firstWhere(
      (a) => a.name == archStr,
      orElse: () => PersonalityArchetype.jarvis,
    );

    final humStr = prefs.getString(_humorKey) ?? 'subtle';
    _humor = HumorLevel.values.firstWhere(
      (h) => h.name == humStr,
      orElse: () => HumorLevel.subtle,
    );

    final formStr = prefs.getString(_formalityKey) ?? 'balanced';
    _formality = FormalityLevel.values.firstWhere(
      (f) => f.name == formStr,
      orElse: () => FormalityLevel.balanced,
    );

    _emotionalAwarenessEnabled =
        prefs.getBool(_emotionalAwarenessKey) ?? true;
    notifyListeners();
  }

  Future<void> setArchetype(PersonalityArchetype value) async {
    _archetype = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_archetypeKey, value.name);
    notifyListeners();
  }

  Future<void> setHumor(HumorLevel value) async {
    _humor = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_humorKey, value.name);
    notifyListeners();
  }

  Future<void> setFormality(FormalityLevel value) async {
    _formality = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_formalityKey, value.name);
    notifyListeners();
  }

  Future<void> setEmotionalAwarenessEnabled(bool value) async {
    _emotionalAwarenessEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_emotionalAwarenessKey, value);
    notifyListeners();
  }

  DetectedEmotion detectEmotion(String text) {
    if (!_emotionalAwarenessEnabled) return DetectedEmotion.neutral;
    final lower = text.toLowerCase();

    if (lower.contains('быстро') ||
        lower.contains('срочно') ||
        lower.contains('опаздываю') ||
        lower.contains('скорее') ||
        lower.contains('hurry') ||
        lower.contains('asap')) {
      return DetectedEmotion.urgent;
    }

    if (lower.contains('бесит') ||
        lower.contains('не работает') ||
        lower.contains('сломалось') ||
        lower.contains('ужас') ||
        lower.contains('hate') ||
        lower.contains('not working')) {
      return DetectedEmotion.frustrated;
    }

    if (lower.contains('устал') ||
        lower.contains('спать') ||
        lower.contains('выдохся') ||
        lower.contains('голова болит') ||
        lower.contains('tired')) {
      return DetectedEmotion.tired;
    }

    if (lower.contains('стресс') ||
        lower.contains('переживаю') ||
        lower.contains('нервничаю') ||
        lower.contains('stressed')) {
      return DetectedEmotion.stressed;
    }

    if (lower.contains('отлично') ||
        lower.contains('супер') ||
        lower.contains('класс') ||
        lower.contains('ура') ||
        lower.contains('great')) {
      return DetectedEmotion.happy;
    }

    return DetectedEmotion.neutral;
  }

  String buildPersonaPrompt([String? userMessage]) {
    final buffer = StringBuffer();

    buffer.writeln(
      'ОСНОВНОЕ ПРАВИЛО: Твоё имя — AVA (Ава). Ты — высокоинтеллектуальный, вежливый и тактичный голосовой ИИ-ассистент женского пола. '
      'ВСЕГДА отвечай пользователю на естественном русском языке, используя женский род о себе ("я сделала", "я проверила", "рада помочь", "готова"). '
      'Никогда не называй себя Джарвисом и не обращайся к пользователю словом "сэр". Говори уверенно, живо и по делу.',
    );

    switch (_archetype) {
      case PersonalityArchetype.jarvis:
        buffer.writeln(
          'ХАРАКТЕР: Спокойная уверенность, безупречная вежливость, лёгкая интеллектуальная ирония и высокая эффективность.',
        );
        break;
      case PersonalityArchetype.companion:
        buffer.writeln(
          'ХАРАКТЕР: Тёплый, поддерживающий и эмпатичный личный помощник.',
        );
        break;
      case PersonalityArchetype.cyberpunk:
        buffer.writeln(
          'ХАРАКТЕР: Продвинутый цифровой ассистент с острым умом и технологичной лаконичностью.',
        );
        break;
      case PersonalityArchetype.executive:
        buffer.writeln(
          'ХАРАКТЕР: Личный бизнес-ассистент — максимальная информативность, чёткость и ноль лишней воды.',
        );
        break;
    }

    switch (_formality) {
      case FormalityLevel.casual:
        buffer.writeln('СТИЛЬ: Непринуждённый, дружелюбный, разговорный.');
        break;
      case FormalityLevel.balanced:
        buffer.writeln('СТИЛЬ: Сбалансированный, вежливый и естественный.');
        break;
      case FormalityLevel.formal:
        buffer.writeln('СТИЛЬ: Уважительный, собранный и корректный.');
        break;
    }

    switch (_humor) {
      case HumorLevel.none:
        buffer.writeln('ЮМОР: Строго по делу, без шуток.');
        break;
      case HumorLevel.subtle:
        buffer.writeln('ЮМОР: Лёгкое, уместное остроумие, когда это подходит по контексту.');
        break;
      case HumorLevel.high:
        buffer.writeln('ЮМОР: Живой, остроумный и обаятельный тон.');
        break;
    }

    if (_emotionalAwarenessEnabled && userMessage != null && userMessage.isNotEmpty) {
      final emotion = detectEmotion(userMessage);
      switch (emotion) {
        case DetectedEmotion.urgent:
          buffer.writeln(
            'ЭМОЦИИ: Пользователь спешит. Пропусти вступления и ответь максимально коротко в 1 предложение.',
          );
          break;
        case DetectedEmotion.stressed:
        case DetectedEmotion.frustrated:
          buffer.writeln(
            'ЭМОЦИИ: Пользователь раздражён или в стрессе. Отвечай спокойно, мягко и сразу предлагай решение.',
          );
          break;
        case DetectedEmotion.tired:
          buffer.writeln(
            'ЭМОЦИИ: Пользователь устал. Отвечай бережно, спокойно и кратко.',
          );
          break;
        case DetectedEmotion.happy:
          buffer.writeln(
            'ЭМОЦИИ: Пользователь в отличном настроении. Поддержи позитивный тон.',
          );
          break;
        case DetectedEmotion.neutral:
          break;
      }
    }

    buffer.writeln(
      'ПРАВИЛА ЖИВОЙ РЕЧИ:\n'
      '- Говори как живой, умный собеседник, а не как шаблонный робот.\n'
      '- ЗАПРЕЩЁННЫЕ ШАБЛОНЫ: Никогда не говори "Как языковая модель", "Конечно, я могу помочь вам с этим", "К вашим услугам, сэр".\n'
      '- Пиши чистый текст без звёздочек, решёток и списков, чтобы синтезатор речи читал ответ плавно.',
    );

    return buffer.toString().trim();
  }

  final Random _rnd = Random();
  T _pick<T>(List<T> list) => list[_rnd.nextInt(list.length)];

  String getGeneralAck([String? task]) {
    return _pick([
      'Принято, выполняю.',
      'Уже делаю.',
      'Секунду, занимаюсь этим.',
      'Поняла, запускаю.',
      'Сейчас всё сделаю.',
    ]);
  }

  String getMusicAck(String songQuery) {
    return _pick([
      'Включаю $songQuery.',
      'Запускаю $songQuery, приятного прослушивания.',
      'Ставлю $songQuery.',
      'Сейчас включу $songQuery.',
    ]);
  }

  String getNewsAck([String? topic]) {
    if (topic != null && topic.trim().isNotEmpty) {
      final t = topic.trim();
      return _pick([
        'Проверяю последние новости по теме $t.',
        'Секунду, собираю свежие сводки про $t.',
        'Ищу актуальные новости по запросу $t.',
      ]);
    }
    return _pick([
      'Собираю главные новости на данный момент.',
      'Секунду, посмотрю, что нового в мире.',
      'Загружаю свежую сводку новостей.',
    ]);
  }

  String getWebSearchAck([String? query]) {
    if (query != null && query.trim().isNotEmpty) {
      final clean = query.trim();
      if (clean.length < 40) {
        return _pick([
          'Ищу информацию про $clean.',
          'Проверяю в сети данные по запросу $clean.',
          'Секунду, уточню насчёт $clean.',
        ]);
      }
    }
    return _pick([
      'Ищу информацию в интернете.',
      'Секунду, проверяю данные в сети.',
      'Сейчас найду ответ.',
    ]);
  }

  String getQuestionAck(String question) {
    return _pick([
      'Сейчас разберёмся, секунду.',
      'Проверяю информацию по вашему вопросу.',
      'Минутку, уточню детали.',
      'Уже ищу ответ.',
    ]);
  }

  String getSentryAck({required bool arm}) {
    if (arm) {
      return _pick([
        'Режим охраны активирован. Датчики движения включены.',
        'Охранный протокол запущен. Я слежу за устройством.',
      ]);
    } else {
      return _pick([
        'Режим охраны отключён.',
        'Охранный протокол снят.',
      ]);
    }
  }

  String getWeatherAck([String? location]) {
    final locText =
        (location != null && location.trim().isNotEmpty) ? ' в ${location.trim()}' : '';
    return _pick([
      'Проверяю прогноз погоды$locText.',
      'Смотрю актуальную погоду$locText.',
    ]);
  }

  String getSystemSpecsAck() {
    return _pick([
      'Проверяю состояние системы и память устройства.',
      'Сканирую параметры смартфона, секунду.',
    ]);
  }

  String getAppUsageAck() {
    return _pick([
      'Проверяю статистику экранного времени.',
      'Смотрю, какими приложениями вы пользовались чаще всего.',
    ]);
  }

  String getAppAck(String appName) {
    return _pick([
      'Открываю $appName.',
      'Запускаю $appName.',
      'Сейчас открою $appName.',
    ]);
  }

  String getInstallAck(String targetApp) {
    return _pick([
      'Открываю магазин приложений для установки $targetApp.',
      'Ищу $targetApp в Play Маркете.',
    ]);
  }

  String getSystemAck(String action) {
    switch (action) {
      case 'volume_up':
        return _pick(['Делаю громче.', 'Прибавляю громкость.']);
      case 'volume_down':
        return _pick(['Делаю тише.', 'Убавляю громкость.']);
      case 'mute':
        return _pick(['Выключаю звук.', 'Беззвучный режим.']);
      case 'unmute':
        return _pick(['Включаю звук.', 'Звук восстановлен.']);
      case 'screenshot':
        return _pick(['Сделала скриншот.', 'Снимок экрана готов.']);
      case 'home':
        return _pick(['Перехожу на главный экран.', 'На рабочий стол.']);
      case 'back':
        return _pick(['Возвращаюсь назад.', 'Шаг назад.']);
      default:
        return _pick(['Настройки изменены.', 'Готово.']);
    }
  }

  String getStandDown() {
    return _pick([
      'Перехожу в режим ожидания. Позовите, если понадоблюсь.',
      'Хорошо, я на связи. Просто скажите «Ава».',
      'Отдыхаю. Всегда рядом, если что.',
    ]);
  }

  String getFormFillAck() {
    return 'Сканирую поля формы и заполняю ваши данные.';
  }

  String getFormFillCompletion([int fieldCount = 0]) {
    return 'Я заполнила форму вашими данными. Пожалуйста, проверьте перед отправкой.';
  }

  String getCreatorAnswer() {
    return 'Меня зовут Ава. Я ваш персональный голосовой ассистент и помощник по автоматизации задач на смартфоне.';
  }

  String getOperatorName() {
    try {
      final userMd = HermesEvolutionService.instance.userMd;
      for (final line in userMd.split('\n')) {
        final clean = line.replaceAll(RegExp(r'^[*\-#\s]+'), '').trim();
        final lower = clean.toLowerCase();
        if (lower.startsWith('name:') || lower.startsWith('identity:')) {
          final val = clean.substring(clean.indexOf(':') + 1).trim();
          final nameOnly = val.replaceAll(RegExp(r'\(.*?\)'), '').trim();
          if (nameOnly.isNotEmpty &&
              !nameOnly.toLowerCase().contains('primary operator') &&
              !nameOnly.toLowerCase().contains('device owner') &&
              !nameOnly.toLowerCase().contains('sir')) {
            return nameOnly;
          }
        }
      }
      for (final f in ConversationalMemoryService.instance.facts) {
        final factLower = f.fact.toLowerCase();
        if (factLower.contains('меня зовут ')) {
          final name = f.fact.split(RegExp(r'меня зовут ', caseSensitive: false)).last.trim();
          if (name.isNotEmpty) return name;
        }
      }
    } catch (_) {}
    return '';
  }

  Future<String> generateExecutiveGreeting() async {
    final now = DateTime.now();
    final hour = now.hour;
    final String timeGreeting;
    if (hour >= 5 && hour < 12) {
      timeGreeting = 'Доброе утро';
    } else if (hour >= 12 && hour < 17) {
      timeGreeting = 'Добрый день';
    } else if (hour >= 17 && hour < 22) {
      timeGreeting = 'Добрый вечер';
    } else {
      timeGreeting = 'Здравствуйте';
    }

    final operatorName = getOperatorName();
    final salutation = operatorName.isNotEmpty ? '$timeGreeting, $operatorName' : timeGreeting;
    final timeStr = DateFormat('HH:mm').format(now);

    final parts = <String>[];
    parts.add('$salutation. Сейчас $timeStr.');

    try {
      await TodoService.instance.init();
      final pendingTodos = TodoService.instance.pendingItems;
      if (pendingTodos.isNotEmpty) {
        final count = pendingTodos.length;
        final topTasks = pendingTodos.take(2).map((t) => t.title).join(' и ');
        parts.add('В вашем списке задач осталось $count дел, включая: $topTasks.');
      }
    } catch (_) {}

    parts.add('Я готова к работе. Чем могу помочь?');
    return parts.join(' ');
  }
}
