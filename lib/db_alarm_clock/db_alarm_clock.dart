import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'alarm.dart';
import 'memorial_day.dart';
import 'ringtone.dart';
import 'setting.dart';
import '../utils/date_time_util.dart';

class DatabaseService extends GetxService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'alarm_clock.db');
    return await openDatabase(
      path,
      version: 4,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE alarms (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type INTEGER NOT NULL,
        month INTEGER,
        day INTEGER,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        label TEXT NOT NULL,
        repeat_rule INTEGER,
        start_date TEXT,
        ringtone_id TEXT NOT NULL,
        vibrate INTEGER NOT NULL DEFAULT 1,
        enabled INTEGER NOT NULL DEFAULT 1,
        skip_once INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE memorial_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ringtones (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        asset_path TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ringtone_id INTEGER NOT NULL,
        show_seconds INTEGER NOT NULL DEFAULT 1,
        show_units INTEGER NOT NULL DEFAULT 1,
        is_24_hour INTEGER NOT NULL DEFAULT 0,
        show_date INTEGER NOT NULL DEFAULT 1,
        vibrate INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await _initDefaultData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    final now = DateTimeUtil.formatDateTime(DateTime.now());

    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ringtones (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          asset_path TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          key TEXT NOT NULL UNIQUE,
          value TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      await _initDefaultData(db);
    }

    if (oldVersion < 3) {
      await db.execute('ALTER TABLE settings RENAME TO settings_old');

      await db.execute('''
        CREATE TABLE settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          ringtone_id INTEGER NOT NULL,
          show_seconds INTEGER NOT NULL DEFAULT 1,
          show_units INTEGER NOT NULL DEFAULT 1,
          is_24_hour INTEGER NOT NULL DEFAULT 0,
          show_date INTEGER NOT NULL DEFAULT 1,
          vibrate INTEGER NOT NULL DEFAULT 1,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      final oldSettings = await db.query('settings_old');
      final settingsMap = <String, String>{};
      for (final row in oldSettings) {
        settingsMap[row['key'] as String] = row['value'] as String;
      }

      final ringtoneId =
          int.tryParse(settingsMap['default_ringtone_id'] ?? '1') ?? 1;
      final showSeconds = settingsMap['clock_show_seconds'] != 'false';
      final showUnits = settingsMap['clock_show_units'] != 'false';
      final is24Hour = settingsMap['clock_24_hour_format'] == 'true';
      final showDate = settingsMap['clock_show_date'] != 'false';
      final vibrate = settingsMap['pomodoro_vibrate'] != 'false';

      await db.insert('settings', {
        'ringtone_id': ringtoneId,
        'show_seconds': showSeconds ? 1 : 0,
        'show_units': showUnits ? 1 : 0,
        'is_24_hour': is24Hour ? 1 : 0,
        'show_date': showDate ? 1 : 0,
        'vibrate': vibrate ? 1 : 0,
        'created_at': now,
        'updated_at': now,
      });

      await db.execute('DROP TABLE settings_old');
    }

    if (oldVersion < 4) {
      await db.execute('ALTER TABLE alarms RENAME TO alarms_old');

      await db.execute('''
        CREATE TABLE alarms (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type INTEGER NOT NULL,
          month INTEGER,
          day INTEGER,
          hour INTEGER NOT NULL,
          minute INTEGER NOT NULL,
          label TEXT NOT NULL,
          repeat_rule INTEGER,
          start_date TEXT,
          ringtone_id TEXT NOT NULL,
          vibrate INTEGER NOT NULL DEFAULT 1,
          enabled INTEGER NOT NULL DEFAULT 1,
          skip_once INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      final oldAlarms = await db.query('alarms_old');
      for (final alarm in oldAlarms) {
        await db.insert('alarms', {
          'id': alarm['id'],
          'type': alarm['type'],
          'month': alarm['month'],
          'day': alarm['day'],
          'hour': alarm['hour'],
          'minute': alarm['minute'],
          'label': alarm['label'],
          'repeat_rule': alarm['repeat_rule'],
          'start_date': alarm['start_date'],
          'ringtone_id': alarm['ringtone_id'],
          'vibrate': alarm['vibrate'],
          'enabled': alarm['enabled'],
          'skip_once': 0,
          'created_at': alarm['created_at'],
          'updated_at': alarm['updated_at'],
        });
      }

      await db.execute('DROP TABLE alarms_old');
    }
  }

  Future<void> _initDefaultData(Database db) async {
    final now = DateTimeUtil.formatDateTime(DateTime.now());

    final ringtoneCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ringtones'),
    );
    if (ringtoneCount == 0) {
      final defaultRingtones = [
        {
          'name': 'Alarm',
          'asset_path': 'assets/audio/alarm.mp3',
          'sort_order': 1,
        },
        {
          'name': 'Alarm 2025',
          'asset_path': 'assets/audio/alarm_2025.mp3',
          'sort_order': 2,
        },
        {
          'name': 'Bird Song',
          'asset_path': 'assets/audio/bird_song.mp3',
          'sort_order': 3,
        },
        {
          'name': 'Hello Song',
          'asset_path': 'assets/audio/hello_song.mp3',
          'sort_order': 4,
        },
        {
          'name': 'Little Lamp',
          'asset_path': 'assets/audio/littlelamp.mp3',
          'sort_order': 5,
        },
        {
          'name': 'Love Alarm',
          'asset_path': 'assets/audio/love_alarm.mp3',
          'sort_order': 6,
        },
        {
          'name': 'Spring Song',
          'asset_path': 'assets/audio/spring_song.mp3',
          'sort_order': 7,
        },
      ];

      for (final ringtone in defaultRingtones) {
        await db.insert('ringtones', {
          'name': ringtone['name'],
          'asset_path': ringtone['asset_path'],
          'sort_order': ringtone['sort_order'],
          'created_at': now,
          'updated_at': now,
        });
      }
    }

    final settingCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM settings'),
    );
    if (settingCount == 0) {
      final firstRingtone = await db.query(
        'ringtones',
        orderBy: 'sort_order ASC',
        limit: 1,
      );
      final defaultRingtoneId = firstRingtone.isNotEmpty
          ? firstRingtone.first['id'] as int
          : 1;

      await db.insert('settings', {
        'ringtone_id': defaultRingtoneId,
        'show_seconds': 1,
        'show_units': 1,
        'is_24_hour': 0,
        'show_date': 1,
        'vibrate': 1,
        'created_at': now,
        'updated_at': now,
      });
    }
  }

  Future<List<Alarm>> getAlarms() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'alarms',
        orderBy: 'created_at DESC, id DESC',
      );
      return List.generate(maps.length, (i) => Alarm.fromMap(maps[i]));
    } catch (e) {
      Get.log('获取闹钟列表失败: $e');
      rethrow;
    }
  }

  Future<List<Alarm>> getAlarmsByType(AlarmType type) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'alarms',
        where: 'type = ?',
        whereArgs: [type.index],
        orderBy: 'created_at DESC, id DESC',
      );
      return List.generate(maps.length, (i) => Alarm.fromMap(maps[i]));
    } catch (e) {
      Get.log('根据类型获取闹钟失败: $e');
      rethrow;
    }
  }

  Future<Alarm?> getAlarmById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'alarms',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return Alarm.fromMap(maps.first);
    } catch (e) {
      Get.log('根据ID获取闹钟失败: $e');
      rethrow;
    }
  }

  Future<int> insertAlarm(Alarm alarm) async {
    try {
      final db = await database;
      return await db.insert('alarms', alarm.toMap());
    } catch (e) {
      Get.log('插入闹钟失败: $e');
      rethrow;
    }
  }

  Future<int> updateAlarm(Alarm alarm) async {
    try {
      if (alarm.id == null) {
        throw Exception('闹钟ID不能为空');
      }
      final db = await database;
      return await db.update(
        'alarms',
        alarm.toMap(),
        where: 'id = ?',
        whereArgs: [alarm.id],
      );
    } catch (e) {
      Get.log('更新闹钟失败: $e');
      rethrow;
    }
  }

  Future<int> deleteAlarm(int id) async {
    try {
      final db = await database;
      return await db.delete('alarms', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      Get.log('删除闹钟失败: $e');
      rethrow;
    }
  }

  Future<List<MemorialDay>> getMemorialDays() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'memorial_days',
        orderBy: 'created_at DESC, id DESC',
      );
      return List.generate(maps.length, (i) => MemorialDay.fromMap(maps[i]));
    } catch (e) {
      Get.log('获取纪念日列表失败: $e');
      rethrow;
    }
  }

  Future<MemorialDay?> getMemorialDayById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'memorial_days',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return MemorialDay.fromMap(maps.first);
    } catch (e) {
      Get.log('根据ID获取纪念日失败: $e');
      rethrow;
    }
  }

  Future<int> insertMemorialDay(MemorialDay memorialDay) async {
    try {
      final db = await database;
      return await db.insert('memorial_days', memorialDay.toMap());
    } catch (e) {
      Get.log('插入纪念日失败: $e');
      rethrow;
    }
  }

  Future<int> updateMemorialDay(MemorialDay memorialDay) async {
    try {
      if (memorialDay.id == null) {
        throw Exception('纪念日ID不能为空');
      }
      final db = await database;
      return await db.update(
        'memorial_days',
        memorialDay.toMap(),
        where: 'id = ?',
        whereArgs: [memorialDay.id],
      );
    } catch (e) {
      Get.log('更新纪念日失败: $e');
      rethrow;
    }
  }

  Future<int> deleteMemorialDay(int id) async {
    try {
      final db = await database;
      return await db.delete('memorial_days', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      Get.log('删除纪念日失败: $e');
      rethrow;
    }
  }

  Future<List<Ringtone>> getRingtones() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'ringtones',
        orderBy: 'sort_order ASC, id ASC',
      );
      return List.generate(maps.length, (i) => Ringtone.fromMap(maps[i]));
    } catch (e) {
      Get.log('获取铃声列表失败: $e');
      rethrow;
    }
  }

  Future<Ringtone?> getRingtoneById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'ringtones',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return Ringtone.fromMap(maps.first);
    } catch (e) {
      Get.log('根据ID获取铃声失败: $e');
      rethrow;
    }
  }

  Future<int> insertRingtone(Ringtone ringtone) async {
    try {
      final db = await database;
      return await db.insert('ringtones', ringtone.toMap());
    } catch (e) {
      Get.log('插入铃声失败: $e');
      rethrow;
    }
  }

  Future<int> updateRingtone(Ringtone ringtone) async {
    try {
      if (ringtone.id == null) {
        throw Exception('铃声ID不能为空');
      }
      final db = await database;
      return await db.update(
        'ringtones',
        ringtone.toMap(),
        where: 'id = ?',
        whereArgs: [ringtone.id],
      );
    } catch (e) {
      Get.log('更新铃声失败: $e');
      rethrow;
    }
  }

  Future<int> deleteRingtone(int id) async {
    try {
      final db = await database;
      return await db.delete('ringtones', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      Get.log('删除铃声失败: $e');
      rethrow;
    }
  }

  Future<Setting?> getSetting() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'settings',
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return Setting.fromMap(maps.first);
    } catch (e) {
      Get.log('获取设置失败: $e');
      rethrow;
    }
  }

  Future<int> updateSetting(Setting setting) async {
    try {
      if (setting.id == null) {
        throw Exception('设置ID不能为空');
      }
      final db = await database;
      final now = DateTimeUtil.formatDateTime(DateTime.now());
      final updatedSetting = setting.copyWith(updatedAt: now);
      return await db.update(
        'settings',
        updatedSetting.toMap(),
        where: 'id = ?',
        whereArgs: [setting.id],
      );
    } catch (e) {
      Get.log('更新设置失败: $e');
      rethrow;
    }
  }

  Future<int?> getDefaultRingtoneId() async {
    try {
      final setting = await getSetting();
      return setting?.ringtoneId;
    } catch (e) {
      Get.log('获取默认铃声ID失败: $e');
      rethrow;
    }
  }

  Future<void> setDefaultRingtoneId(int ringtoneId) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(ringtoneId: ringtoneId));
      }
    } catch (e) {
      Get.log('设置默认铃声ID失败: $e');
      rethrow;
    }
  }

  Future<Ringtone?> getDefaultRingtone() async {
    try {
      final ringtoneId = await getDefaultRingtoneId();
      if (ringtoneId == null) return null;
      return await getRingtoneById(ringtoneId);
    } catch (e) {
      Get.log('获取默认铃声失败: $e');
      rethrow;
    }
  }

  Future<void> setShowSeconds(bool value) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(showSeconds: value));
      }
    } catch (e) {
      Get.log('设置显示秒钟失败: $e');
      rethrow;
    }
  }

  Future<void> setShowUnits(bool value) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(showUnits: value));
      }
    } catch (e) {
      Get.log('设置显示单位失败: $e');
      rethrow;
    }
  }

  Future<void> setIs24Hour(bool value) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(is24Hour: value));
      }
    } catch (e) {
      Get.log('设置24小时制失败: $e');
      rethrow;
    }
  }

  Future<void> setShowDate(bool value) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(showDate: value));
      }
    } catch (e) {
      Get.log('设置显示日期失败: $e');
      rethrow;
    }
  }

  Future<void> setVibrate(bool value) async {
    try {
      final setting = await getSetting();
      if (setting != null) {
        await updateSetting(setting.copyWith(vibrate: value));
      }
    } catch (e) {
      Get.log('设置震动失败: $e');
      rethrow;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
