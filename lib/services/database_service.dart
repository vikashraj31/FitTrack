import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'fitness_calculation_service.dart';

part 'database_service.g.dart';

// ============================================================
// WORKOUT SETS TABLE
// ============================================================

class WorkoutSets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  TextColumn get exerciseName => text()();

  IntColumn get exerciseOrder => integer().withDefault(const Constant(0))();

  RealColumn get weight => real()();

  IntColumn get reps => integer()();

  DateTimeColumn get date => dateTime()();

  DateTimeColumn get createdAt => dateTime()();
}

// ============================================================
// EXERCISE LIBRARY TABLE
// ============================================================

class ExerciseLibrary extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  TextColumn get exerciseName => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// WORKOUT ROUTINES TABLE
// ============================================================

class WorkoutRoutines extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  DateTimeColumn get date => dateTime()();

  TextColumn get routineName => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

class RoutineSets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get routineId => integer()();

  TextColumn get exerciseName => text()();

  IntColumn get setNumber => integer()();

  RealColumn get weight => real()();

  IntColumn get reps => integer()();
}

class DailyData extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  DateTimeColumn get date => dateTime()();

  RealColumn get calories => real().withDefault(const Constant(0))();

  RealColumn get calorieTarget => real().withDefault(const Constant(2500))();

  IntColumn get steps => integer().withDefault(const Constant(0))();

  IntColumn get stepTarget => integer().withDefault(const Constant(10000))();

  RealColumn get recoveryScore => real().withDefault(const Constant(0))();

  RealColumn get effortScore => real().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// DIET ENTRIES TABLE
// ============================================================

class DietEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  DateTimeColumn get date => dateTime()();

  TextColumn get meal => text()();

  TextColumn get foodName => text()();

  RealColumn get plannedQuantity => real()();

  TextColumn get quantityUnit => text()();

  RealColumn get plannedCalories => real()();

  RealColumn get actualQuantity => real().withDefault(const Constant(0))();

  RealColumn get actualCalories => real().withDefault(const Constant(0))();

  BoolColumn get eaten => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

class FoodLibrary extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  TextColumn get foodName => text()();

  TextColumn get defaultMeal => text()();

  RealColumn get quantity => real()();

  TextColumn get quantityUnit => text()();

  RealColumn get calories => real()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// WEEKLY DIET PLANS TABLE
// ============================================================

class WeeklyDietPlans extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  // 1 = Monday ... 7 = Sunday
  IntColumn get dayOfWeek => integer()();

  RealColumn get targetCalories => real().withDefault(const Constant(2500))();

  RealColumn get targetProtein => real().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// WEEKLY DIET ITEMS TABLE
// ============================================================

class WeeklyDietItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get planId => integer()();

  TextColumn get meal => text()();

  TextColumn get foodName => text()();

  RealColumn get quantity => real()();

  TextColumn get quantityUnit => text()();

  RealColumn get calories => real()();

  RealColumn get protein => real().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// EXTRA CALORIES TABLE
// ============================================================

class ExtraCaloriesEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  DateTimeColumn get date => dateTime()();

  RealColumn get calories => real()();

  TextColumn get description => text().withDefault(const Constant(''))();

  DateTimeColumn get createdAt => dateTime()();
}

// ============================================================
// DAILY TARGETS TABLE
// ============================================================

class DailyTargets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get userId => text()();

  RealColumn get calorieTarget => real().withDefault(const Constant(2500))();

  IntColumn get stepTarget => integer().withDefault(const Constant(10000))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();
}

// ============================================================
// DATABASE
// ============================================================

@DriftDatabase(
  tables: [
    WorkoutSets,
    ExerciseLibrary,
    WorkoutRoutines,
    RoutineSets,
    DailyData,
    DietEntries,
    ExtraCaloriesEntries,
    DailyTargets,
    FoodLibrary,
    WeeklyDietPlans,
    WeeklyDietItems,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // ==========================================================
  // SCHEMA VERSION
  // ==========================================================

  @override
  int get schemaVersion => 14;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(dailyData);
        await m.createTable(dietEntries);
        await m.createTable(extraCaloriesEntries);
      }

      if (from < 5) {
        await m.createTable(dailyTargets);
      }

      if (from < 7) {
        await m.createTable(foodLibrary);
      }

      if (from < 8) {
        await m.createTable(exerciseLibrary);
      }

      if (from < 10) {
        await m.createTable(workoutRoutines);
        await m.createTable(routineSets);
      }
      if (from < 11) {
        await m.createTable(weeklyDietPlans);
        await m.createTable(weeklyDietItems);
      }
      if (from < 13) {
        await customStatement(
          'ALTER TABLE daily_targets DROP COLUMN sleep_target',
        );
      }

      if (from < 14) {
        await m.addColumn(workoutSets, workoutSets.exerciseOrder);
      }
    },
  );

  Future<List<FoodLibraryData>> getFoodLibrary({required String userId}) async {
    return (select(foodLibrary)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.foodName)]))
        .get();
  }

  Future<int> saveFoodLibraryItem({
    required String userId,
    required String foodName,
    required String defaultMeal,
    required double quantity,
    required String quantityUnit,
    required double calories,
  }) async {
    final now = DateTime.now();

    return into(foodLibrary).insert(
      FoodLibraryCompanion.insert(
        userId: userId,
        foodName: foodName,
        defaultMeal: defaultMeal,
        quantity: quantity,
        quantityUnit: quantityUnit,
        calories: calories,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<bool> updateFoodLibraryItem({
    required int id,
    required String foodName,
    required String defaultMeal,
    required double quantity,
    required String quantityUnit,
    required double calories,
  }) async {
    return (update(foodLibrary)..where((tbl) => tbl.id.equals(id)))
        .write(
          FoodLibraryCompanion(
            foodName: Value(foodName),
            defaultMeal: Value(defaultMeal),
            quantity: Value(quantity),
            quantityUnit: Value(quantityUnit),
            calories: Value(calories),
            updatedAt: Value(DateTime.now()),
          ),
        )
        .then((rows) => rows > 0);
  }

  Future<bool> deleteFoodLibraryItem({required int id}) async {
    return (delete(
      foodLibrary,
    )..where((tbl) => tbl.id.equals(id))).go().then((rows) => rows > 0);
  }
  // ==========================================================
  // EXERCISE LIBRARY
  // ==========================================================

  Future<List<ExerciseLibraryData>> getExerciseLibrary({
    required String userId,
  }) async {
    return (select(exerciseLibrary)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.exerciseName)]))
        .get();
  }

  Future<int> saveExerciseLibraryItem({
    required String userId,
    required String exerciseName,
  }) async {
    final now = DateTime.now();

    return into(exerciseLibrary).insert(
      ExerciseLibraryCompanion.insert(
        userId: userId,
        exerciseName: exerciseName,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<bool> deleteExerciseLibraryItem({required int id}) async {
    if (id <= 0) return false;

    await _ensureExerciseOrderTable();

    return transaction(() async {
      final item = await (select(
        exerciseLibrary,
      )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();

      if (item == null) return false;

      final deleted = await (delete(
        exerciseLibrary,
      )..where((tbl) => tbl.id.equals(id))).go();

      if (deleted == 0) return false;

      await customStatement(
        "DELETE FROM fittrack_exercise_order WHERE user_id = ? AND lower(exercise_name) = lower(?)",
        [item.userId, item.exerciseName.trim()],
      );

      return true;
    });
  }

  // ==========================================================
  // HIDDEN DEFAULT EXERCISES
  // ==========================================================

  Future<void> _ensureHiddenExerciseTable() async {
    await customStatement(
      '''CREATE TABLE IF NOT EXISTS fittrack_hidden_exercises (
      user_id TEXT NOT NULL,
      exercise_name TEXT NOT NULL,
      PRIMARY KEY (user_id, exercise_name)
    )''',
    );
  }

  Future<List<String>> getHiddenExerciseNames({required String userId}) async {
    await _ensureHiddenExerciseTable();

    final rows = await customSelect(
      '''SELECT exercise_name
         FROM fittrack_hidden_exercises
         WHERE user_id = ?
         ORDER BY exercise_name ASC''',
      variables: [Variable.withString(userId)],
    ).get();

    return rows.map((row) => row.read<String>('exercise_name')).toList();
  }

  Future<void> hideExercise({
    required String userId,
    required String exerciseName,
  }) async {
    final name = exerciseName.trim();
    if (name.isEmpty) return;

    await _ensureHiddenExerciseTable();
    await customStatement(
      "INSERT OR IGNORE INTO fittrack_hidden_exercises (user_id, exercise_name) VALUES (?, ?)",
      [userId, name],
    );
  }

  Future<void> unhideExercise({
    required String userId,
    required String exerciseName,
  }) async {
    final name = exerciseName.trim();
    if (name.isEmpty) return;

    await _ensureHiddenExerciseTable();
    await customStatement(
      "DELETE FROM fittrack_hidden_exercises WHERE user_id = ? AND lower(exercise_name) = lower(?)",
      [userId, name],
    );
  }

  // ==========================================================
  // EXERCISE ORDER - PER USER
  // ==========================================================

  Future<void> _ensureExerciseOrderTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS fittrack_exercise_order (
        user_id TEXT NOT NULL,
        exercise_name TEXT NOT NULL,
        order_index INTEGER NOT NULL,
        PRIMARY KEY (user_id, exercise_name)
      )
    ''');
  }

  Future<List<String>> getExercisesInSavedOrder({
    required String userId,
    required List<String> exerciseNames,
  }) async {
    if (exerciseNames.isEmpty) return [];

    await _ensureExerciseOrderTable();

    final rows = await customSelect(
      '''
      SELECT exercise_name, order_index
      FROM fittrack_exercise_order
      WHERE user_id = ?
      ORDER BY order_index ASC
      ''',
      variables: [Variable.withString(userId)],
    ).get();

    final savedOrder = <String, int>{};

    for (final row in rows) {
      final name = row.read<String>('exercise_name');
      final index = row.read<int>('order_index');

      savedOrder[name.toLowerCase()] = index;
    }

    final uniqueNames = <String>[];

    for (final name in exerciseNames) {
      final clean = name.trim();

      if (clean.isEmpty) continue;

      final exists = uniqueNames.any(
        (item) => item.toLowerCase() == clean.toLowerCase(),
      );

      if (!exists) {
        uniqueNames.add(clean);
      }
    }

    var nextIndex = savedOrder.values.isEmpty
        ? 0
        : savedOrder.values.reduce((a, b) => a > b ? a : b) + 1;

    for (final name in uniqueNames) {
      final key = name.toLowerCase();

      if (!savedOrder.containsKey(key)) {
        await customStatement(
          '''
  INSERT OR REPLACE INTO fittrack_exercise_order
  (user_id, exercise_name, order_index)
  VALUES (?, ?, ?)
  ''',
          [userId, name, nextIndex],
        );

        savedOrder[key] = nextIndex;
        nextIndex++;
      }
    }

    uniqueNames.sort((a, b) {
      final orderA = savedOrder[a.toLowerCase()] ?? 999999;
      final orderB = savedOrder[b.toLowerCase()] ?? 999999;

      if (orderA != orderB) {
        return orderA.compareTo(orderB);
      }

      return a.toLowerCase().compareTo(b.toLowerCase());
    });

    return uniqueNames;
  }

  Future<List<String>> getAllExerciseNames({
    required String userId,
    required List<String> defaultExercises,
  }) async {
    final library = await getExerciseLibrary(userId: userId);
    final hidden = await getHiddenExerciseNames(userId: userId);

    final names = <String>[];
    final seen = <String>{};

    void addUnique(String name) {
      final normalized = name.trim();
      if (normalized.isEmpty) return;

      final key = normalized.toLowerCase();

      // Hidden exercises should not appear in the picker.
      if (hidden.contains(key)) return;

      if (seen.add(key)) {
        names.add(normalized);
      }
    }

    for (final exercise in defaultExercises) {
      addUnique(exercise);
    }

    for (final exercise in library) {
      addUnique(exercise.exerciseName);
    }

    return getExercisesInSavedOrder(userId: userId, exerciseNames: names);
  }

  Future<void> saveExerciseOrder({
    required String userId,
    required List<String> orderedExerciseNames,
  }) async {
    await _ensureExerciseOrderTable();

    final seen = <String>{};

    for (var index = 0; index < orderedExerciseNames.length; index++) {
      final name = orderedExerciseNames[index].trim();

      if (name.isEmpty) continue;

      final key = name.toLowerCase();

      if (seen.contains(key)) continue;

      seen.add(key);

      await customStatement(
        "INSERT OR REPLACE INTO fittrack_exercise_order (user_id, exercise_name, order_index) VALUES (?, ?, ?)",
        [userId, name, index],
      );
    }
  }

  // ==========================================================
  // WORKOUT ROUTINES
  // ==========================================================

  Future<List<WorkoutRoutine>> getWorkoutRoutines({
    required String userId,
  }) async {
    return (select(workoutRoutines)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.date),
            (tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
  }

  Future<List<WorkoutRoutine>> getWorkoutRoutinesByDate({
    required String userId,
    required DateTime date,
  }) async {
    final selectedDate = _dateOnly(date);
    final nextDate = _nextDate(date);

    return (select(workoutRoutines)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.date.isBiggerOrEqualValue(selectedDate) &
                tbl.date.isSmallerThanValue(nextDate),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();
  }

  Future<int> saveWorkoutRoutine({
    required String userId,
    required DateTime date,
    required String routineName,
  }) async {
    final now = DateTime.now();

    return into(workoutRoutines).insert(
      WorkoutRoutinesCompanion.insert(
        userId: userId,
        date: _dateOnly(date),
        routineName: routineName,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<int> saveRoutineSet({
    required int routineId,
    required String userId,
    required String exerciseName,
    required int setNumber,
    required double weight,
    required int reps,
  }) async {
    final routine =
        await (select(workoutRoutines)..where(
              (tbl) => tbl.id.equals(routineId) & tbl.userId.equals(userId),
            ))
            .getSingleOrNull();

    if (routine == null) {
      throw Exception('Routine not found for this user');
    }

    return into(routineSets).insert(
      RoutineSetsCompanion.insert(
        routineId: routineId,
        exerciseName: exerciseName,
        setNumber: setNumber,
        weight: weight,
        reps: reps,
      ),
    );
  }

  Future<bool> updateWorkoutRoutine({
    required int id,
    required String userId,
    required DateTime date,
    required String routineName,
    required List<RoutineSet> sets,
  }) async {
    try {
      await transaction(() async {
        final routine =
            await (select(workoutRoutines)..where(
                  (tbl) => tbl.id.equals(id) & tbl.userId.equals(userId),
                ))
                .getSingleOrNull();

        if (routine == null) {
          throw Exception('Routine not found for this user');
        }
        await (update(
          workoutRoutines,
        )..where((tbl) => tbl.id.equals(id))).write(
          WorkoutRoutinesCompanion(
            date: Value(_dateOnly(date)),
            routineName: Value(routineName),
            updatedAt: Value(DateTime.now()),
          ),
        );

        await (delete(
          routineSets,
        )..where((tbl) => tbl.routineId.equals(id))).go();

        for (final set in sets) {
          await into(routineSets).insert(
            RoutineSetsCompanion.insert(
              routineId: id,
              exerciseName: set.exerciseName,
              setNumber: set.setNumber,
              weight: set.weight,
              reps: set.reps,
            ),
          );
        }
      });

      return true;
    } catch (e) {
      // Error updating workout routine.
      return false;
    }
  }

  Future<List<RoutineSet>> getRoutineSets({
    required int routineId,
    required String userId,
  }) async {
    final routine =
        await (select(workoutRoutines)..where(
              (tbl) => tbl.id.equals(routineId) & tbl.userId.equals(userId),
            ))
            .getSingleOrNull();

    if (routine == null) {
      return [];
    }

    // Keep the exact order in which routine exercises/sets were created.
    // Alphabetical sorting could move a later exercise above an earlier one.
    return (select(routineSets)
          ..where((tbl) => tbl.routineId.equals(routineId))
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.id),
          ]))
        .get();
  }
  // ==========================================================
  // WORKOUT ROUTINE - UPDATE PERFORMED SET
  // ==========================================================

  Future<bool> updateRoutineSet({
    required int id,
    required String userId,
    required double weight,
    required int reps,
  }) async {
    return transaction(() async {
      final query =
          select(routineSets).join([
            innerJoin(
              workoutRoutines,
              workoutRoutines.id.equalsExp(routineSets.routineId),
            ),
          ])..where(
            routineSets.id.equals(id) & workoutRoutines.userId.equals(userId),
          );

      final row = await query.getSingleOrNull();

      if (row == null) {
        return false;
      }

      final rows = await (update(routineSets)
      ..where(
        (tbl) => tbl.id.equals(id),
      ))
    .write(
            RoutineSetsCompanion(weight: Value(weight), reps: Value(reps)),
          );

      return rows > 0;
    });
  }

  Future<bool> deleteWorkoutRoutine({
    required int id,
    required String userId,
  }) async {
    return transaction(() async {
      final routine =
          await (select(workoutRoutines)
                ..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId)))
              .getSingleOrNull();

      if (routine == null) {
        return false;
      }

      await (delete(
        routineSets,
      )..where((tbl) => tbl.routineId.equals(id))).go();

      final rows = await (delete(
        workoutRoutines,
      )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).go();

      return rows > 0;
    });
  }

  Future<void> deleteAllWorkoutRoutines({required String userId}) async {
    final routines = await getWorkoutRoutines(userId: userId);

    for (final routine in routines) {
      await deleteWorkoutRoutine(id: routine.id, userId: userId);
    }
  }

  // ==========================================================
  // DATE HELPERS
  // ==========================================================

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DateTime _nextDate(DateTime date) {
    final day = _dateOnly(date);

    return day.add(const Duration(days: 1));
  }

  // ==========================================================
  // WORKOUT - SAVE SET
  // ==========================================================

  Future<int> saveSet({
    required String userId,
    required String exerciseName,
    required double weight,
    required int reps,
    required DateTime date,
    int exerciseOrder = 0,
  }) async {
    return into(workoutSets).insert(
      WorkoutSetsCompanion.insert(
        userId: userId,
        exerciseName: exerciseName,
        exerciseOrder: Value(exerciseOrder),
        weight: weight,
        reps: reps,
        date: _dateOnly(date),
        createdAt: DateTime.now(),
      ),
    );
  }

  // ==========================================================
  // WORKOUT - UPDATE SET
  // ==========================================================

  Future<bool> updateSet({
    required int id,
    required String userId,
    required String exerciseName,
    required double weight,
    required int reps,
  }) async {
    final rows =
        await (update(
          workoutSets,
        )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).write(
          WorkoutSetsCompanion(
            exerciseName: Value(exerciseName),
            weight: Value(weight),
            reps: Value(reps),
          ),
        );

    return rows > 0;
  }

  // ==========================================================
  // WORKOUT - DELETE SET
  // ==========================================================

  Future<bool> deleteSet({required int id, required String userId}) async {
    final rows = await (delete(
      workoutSets,
    )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).go();

    return rows > 0;
  }

  // ==========================================================
  // WORKOUT - DELETE ALL SETS FOR DATE
  // ==========================================================

  Future<void> deleteAllSetsByDate({
    required String userId,
    required DateTime date,
  }) async {
    final sets = await getSetsByDate(userId: userId, date: date);

    for (final set in sets) {
      await deleteSet(id: set.id, userId: userId);
    }
  }

  // ==========================================================
  // WORKOUT - GET SETS FOR DATE
  // ==========================================================

  Future<List<WorkoutSet>> getTodaySets(String userId, DateTime date) async {
    final selectedDate = _dateOnly(date);
    final nextDate = _nextDate(date);

    return (select(workoutSets)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.date.isBiggerOrEqualValue(selectedDate) &
                tbl.date.isSmallerThanValue(nextDate),
          )
          ..orderBy([
            (tbl) => OrderingTerm.asc(tbl.exerciseOrder),
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();
  }

  // ==========================================================
  // WORKOUT - EXERCISE HISTORY
  // ==========================================================

  Future<List<WorkoutSet>> getExerciseHistory({
    required String userId,
    required String exerciseName,
  }) async {
    return (select(workoutSets)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.exerciseName.equals(exerciseName),
          )
          ..orderBy([
            (tbl) => OrderingTerm.desc(tbl.date),
            (tbl) => OrderingTerm.asc(tbl.createdAt),
          ]))
        .get();
  }

  // ==========================================================
  // WORKOUT - GET ALL WORKOUT DATES
  // ==========================================================

  Future<List<DateTime>> getWorkoutDates(String userId) async {
    final rows =
        await (select(workoutSets)
              ..where((tbl) => tbl.userId.equals(userId))
              ..orderBy([(tbl) => OrderingTerm.desc(tbl.date)]))
            .get();

    final uniqueDates = <String, DateTime>{};

    for (final row in rows) {
      final date = _dateOnly(row.date);

      final key = '${date.year}-${date.month}-${date.day}';

      uniqueDates[key] = date;
    }

    return uniqueDates.values.toList();
  }

  // ==========================================================
  // WORKOUT - GET SETS BY DATE
  // ==========================================================

  Future<void> updateExerciseOrder({
    required String userId,
    required DateTime date,
    required Map<String, int> exerciseOrders,
  }) async {
    final sets = await getSetsByDate(userId: userId, date: date);

    for (final set in sets) {
      final order = exerciseOrders[set.exerciseName];

      if (order == null) continue;

      await (update(workoutSets)
            ..where((tbl) => tbl.id.equals(set.id) & tbl.userId.equals(userId)))
          .write(WorkoutSetsCompanion(exerciseOrder: Value(order)));
    }
  }

  Future<List<WorkoutSet>> getSetsByDate({
    required String userId,
    required DateTime date,
  }) async {
    return getTodaySets(userId, date);
  }

  // ============================================================
  // DAILY TARGETS - GET
  // ============================================================

  Future<DailyTarget?> getDailyTargets({required String userId}) async {
    return (select(dailyTargets)
          ..where((tbl) => tbl.userId.equals(userId))
          ..limit(1))
        .getSingleOrNull();
  }

  // ============================================================
  // DAILY TARGETS - SAVE / UPDATE
  // ============================================================

  Future<void> saveDailyTargets({
    required String userId,
    required double calorieTarget,
    required int stepTarget,
  }) async {
    final existing = await getDailyTargets(userId: userId);

    final now = DateTime.now();

    if (existing == null) {
      await into(dailyTargets).insert(
        DailyTargetsCompanion.insert(
          userId: userId,
          calorieTarget: Value(calorieTarget),
          stepTarget: Value(stepTarget),
          createdAt: now,
          updatedAt: now,
        ),
      );
    } else {
      await (update(dailyTargets)..where(
            (tbl) => tbl.id.equals(existing.id) & tbl.userId.equals(userId),
          ))
          .write(
            DailyTargetsCompanion(
              calorieTarget: Value(calorieTarget),
              stepTarget: Value(stepTarget),
              updatedAt: Value(now),
            ),
          );
    }
  }
  // ============================================================
  // FITNESS SCORE INPUTS
  // ============================================================

  Future<double> getTrainingLoadForDate({
    required String userId,
    required DateTime date,
  }) async {
    final sets = await getTodaySets(userId, date);
    final maps = sets
        .map((set) => <String, dynamic>{'weight': set.weight, 'reps': set.reps})
        .toList();

    return FitnessCalculationService.calculateTrainingLoad(maps);
  }

  Future<double> getTrainingReference({
    required String userId,
    required DateTime date,
    int days = 30,
  }) async {
    final selectedDate = _dateOnly(date);
    double total = 0;
    int workoutDays = 0;

    for (int i = 1; i <= days; i++) {
      final day = selectedDate.subtract(Duration(days: i));
      final load = await getTrainingLoadForDate(userId: userId, date: day);

      if (load > 0) {
        total += load;
        workoutDays++;
      }
    }

    // Personal 30-day average; 10,000 is only the cold-start fallback.
    if (workoutDays == 0) return 10000;
    return total / workoutDays;
  }

  Future<List<double>> getRecentTrainingLoads({
    required String userId,
    required DateTime date,
    int days = 3,
  }) async {
    final selectedDate = _dateOnly(date);
    final loads = <double>[];

    for (int i = 0; i < days; i++) {
      final day = selectedDate.subtract(Duration(days: i));
      loads.add(await getTrainingLoadForDate(userId: userId, date: day));
    }

    return loads;
  }

  Future<int> getRecentWorkoutDayCount({
    required String userId,
    required DateTime date,
    int days = 3,
  }) async {
    final loads = await getRecentTrainingLoads(
      userId: userId,
      date: date,
      days: days,
    );
    return loads.where((load) => load > 0).length;
  }

  Future<double> getDietFollowScore({
    required String userId,
    required DateTime date,
  }) async {
    final entries = await getDietEntries(userId: userId, date: date);

    if (entries.isEmpty) return 0;

    final eaten = entries.where((entry) => entry.eaten).length;
    return ((eaten / entries.length) * 100).clamp(0, 100).toDouble();
  }

  // ============================================================
  // DAILY DATA - GET
  // ============================================================

  Future<DailyDataData?> getDailyData({
    required String userId,
    required DateTime date,
  }) async {
    final selectedDate = _dateOnly(date);
    final nextDate = _nextDate(date);

    final query = select(dailyData)
      ..where(
        (tbl) =>
            tbl.userId.equals(userId) &
            tbl.date.isBiggerOrEqualValue(selectedDate) &
            tbl.date.isSmallerThanValue(nextDate),
      )
      ..limit(1);

    final data = await query.getSingleOrNull();

    if (data == null) {
      return null;
    }

    final trainingLoad = await getTrainingLoadForDate(
      userId: userId,
      date: selectedDate,
    );

    final trainingReference = await getTrainingReference(
      userId: userId,
      date: selectedDate,
    );

    final dietScore = await getDietFollowScore(
      userId: userId,
      date: selectedDate,
    );

    final recentTrainingLoads = await getRecentTrainingLoads(
      userId: userId,
      date: selectedDate,
    );

    final recentWorkoutDays = await getRecentWorkoutDayCount(
      userId: userId,
      date: selectedDate,
    );

    final calculatedEffort = FitnessCalculationService.calculateEffort(
      steps: data.steps.toDouble(),
      stepTarget: data.stepTarget.toDouble(),
      dietScore: dietScore,
      trainingLoad: trainingLoad,
      trainingReference: trainingReference,
    );

    final calculatedRecovery = FitnessCalculationService.calculateRecovery(
      steps: data.steps.toDouble(),
      stepTarget: data.stepTarget.toDouble(),
      recentTrainingLoads: recentTrainingLoads,
      trainingReference: trainingReference,
      recentWorkoutDays: recentWorkoutDays,
    );

    if ((data.effortScore - calculatedEffort).abs() > 0.01 ||
        (data.recoveryScore - calculatedRecovery).abs() > 0.01) {
      await (update(
            dailyData,
          )..where((tbl) => tbl.id.equals(data.id) & tbl.userId.equals(userId)))
          .write(
            DailyDataCompanion(
              effortScore: Value(calculatedEffort),
              recoveryScore: Value(calculatedRecovery),
              updatedAt: Value(DateTime.now()),
            ),
          );

      return data.copyWith(
        effortScore: calculatedEffort,
        recoveryScore: calculatedRecovery,
        updatedAt: DateTime.now(),
      );
    }

    return data;
  }
  // ============================================================
  // DAILY DATA - SAVE / UPDATE
  // ============================================================

  Future<void> saveDailyData({
    required String userId,
    required DateTime date,
    required double calories,
    required double calorieTarget,
    required int steps,
    required int stepTarget,
    required double recoveryScore,
    required double effortScore,
  }) async {
    final selectedDate = _dateOnly(date);

    final existing = await getDailyData(userId: userId, date: selectedDate);

    final trainingLoad = await getTrainingLoadForDate(
      userId: userId,
      date: selectedDate,
    );

    final trainingReference = await getTrainingReference(
      userId: userId,
      date: selectedDate,
    );

    final dietScore = await getDietFollowScore(
      userId: userId,
      date: selectedDate,
    );

    final recentTrainingLoads = await getRecentTrainingLoads(
      userId: userId,
      date: selectedDate,
    );

    final recentWorkoutDays = await getRecentWorkoutDayCount(
      userId: userId,
      date: selectedDate,
    );

    final calculatedEffort = FitnessCalculationService.calculateEffort(
      steps: steps.toDouble(),
      stepTarget: stepTarget.toDouble(),
      dietScore: dietScore,
      trainingLoad: trainingLoad,
      trainingReference: trainingReference,
    );

    final calculatedRecovery = FitnessCalculationService.calculateRecovery(
      steps: steps.toDouble(),
      stepTarget: stepTarget.toDouble(),
      recentTrainingLoads: recentTrainingLoads,
      trainingReference: trainingReference,
      recentWorkoutDays: recentWorkoutDays,
    );

    if (existing == null) {
      await into(dailyData).insert(
        DailyDataCompanion.insert(
          userId: userId,
          date: selectedDate,
          calories: Value(calories),
          calorieTarget: Value(calorieTarget),
          steps: Value(steps),
          stepTarget: Value(stepTarget),
          recoveryScore: Value(calculatedRecovery),
          effortScore: Value(calculatedEffort),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    } else {
      final safeSteps = (steps == 0 && existing.steps > 0)
          ? existing.steps
          : steps;

      await (update(dailyData)..where(
            (tbl) => tbl.id.equals(existing.id) & tbl.userId.equals(userId),
          ))
          .write(
            DailyDataCompanion(
              calories: Value(calories),
              calorieTarget: Value(calorieTarget),
              steps: Value(safeSteps),
              stepTarget: Value(stepTarget),
              recoveryScore: Value(calculatedRecovery),
              effortScore: Value(calculatedEffort),
              updatedAt: Value(DateTime.now()),
            ),
          );
    }
  }
  // ============================================================
  // DAILY DATA - HISTORY
  // ============================================================

  Future<List<DailyDataData>> getDailyDataHistory({
    required String userId,
    int days = 7,
  }) async {
    final today = _dateOnly(DateTime.now());

    final startDate = today.subtract(Duration(days: days - 1));

    final endDate = today.add(const Duration(days: 1));

    return (select(dailyData)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.date.isBiggerOrEqualValue(startDate) &
                tbl.date.isSmallerThanValue(endDate),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.date)]))
        .get();
  }

  // ============================================================
  // DIET - GET ENTRIES
  // ============================================================

  Future<List<DietEntry>> getDietEntries({
    required String userId,
    required DateTime date,
  }) async {
    final selectedDate = _dateOnly(date);
    final nextDate = _nextDate(date);

    return (select(dietEntries)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.date.isBiggerOrEqualValue(selectedDate) &
                tbl.date.isSmallerThanValue(nextDate),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();
  }

  // ============================================================
  // DIET - SAVE ENTRY
  // ============================================================

  Future<int> saveDietEntry({
    required String userId,
    required DateTime date,
    required String meal,
    required String foodName,
    required double plannedQuantity,
    required String quantityUnit,
    required double plannedCalories,
    required double actualQuantity,
    required double actualCalories,
    required bool eaten,
  }) async {
    final now = DateTime.now();

    return into(dietEntries).insert(
      DietEntriesCompanion.insert(
        userId: userId,
        date: _dateOnly(date),
        meal: meal,
        foodName: foodName,
        plannedQuantity: plannedQuantity,
        quantityUnit: quantityUnit,
        plannedCalories: plannedCalories,
        actualQuantity: Value(actualQuantity),
        actualCalories: Value(actualCalories),
        eaten: Value(eaten),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  // ============================================================
  // DIET - UPDATE ENTRY
  // ============================================================

  Future<bool> updateDietEntry({
    required int id,
    required String userId,
    required double actualQuantity,
    required double actualCalories,
    required bool eaten,
    double? plannedCalories,
  }) async {
    final rows =
        await (update(
          dietEntries,
        )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).write(
          DietEntriesCompanion(
            plannedCalories: plannedCalories == null
                ? const Value.absent()
                : Value(plannedCalories),
            actualQuantity: Value(actualQuantity),
            actualCalories: Value(actualCalories),
            eaten: Value(eaten),
            updatedAt: Value(DateTime.now()),
          ),
        );

    return rows > 0;
  }
  // ============================================================
  // DIET - DELETE ENTRY
  // ============================================================

  Future<bool> deleteDietEntry({
    required int id,
    required String userId,
  }) async {
    final rows = await (delete(
      dietEntries,
    )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).go();

    return rows > 0;
  }

  // ============================================================
  // DIET - UPDATE ONLY TODAY'S ACTUAL DATA
  // ============================================================

  Future<bool> updateDietActual({
    required int entryId,
    required String userId,
    required double actualQuantity,
    required double actualCalories,
    required bool eaten,
  }) async {
    final rows =
        await (update(dietEntries)..where(
              (tbl) => tbl.id.equals(entryId) & tbl.userId.equals(userId),
            ))
            .write(
              DietEntriesCompanion(
                actualQuantity: Value(actualQuantity),
                actualCalories: Value(actualCalories),
                eaten: Value(eaten),
                updatedAt: Value(DateTime.now()),
              ),
            );

    return rows > 0;
  }
  // ============================================================
  // DIET - UPDATE PLANNED FOOD FOR ALL SAVED DAYS
  // ============================================================

  Future<void> updateDietPlanForFood({
    required String userId,
    required String meal,
    required String foodName,
    required double plannedQuantity,
    required String quantityUnit,
    required double plannedCalories,
  }) async {
    await (update(dietEntries)..where(
          (tbl) =>
              tbl.userId.equals(userId) &
              tbl.meal.equals(meal) &
              tbl.foodName.equals(foodName),
        ))
        .write(
          DietEntriesCompanion(
            plannedQuantity: Value(plannedQuantity),
            quantityUnit: Value(quantityUnit),
            plannedCalories: Value(plannedCalories),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  // Update the weekly template item for one weekday without touching
  // any already-recorded actual/eaten values in DietEntries.
  Future<bool> updateWeeklyDietItemForDay({
    required String userId,
    required int dayOfWeek,
    required String meal,
    required String foodName,
    required double quantity,
    required String quantityUnit,
    required double calories,
  }) async {
    final plan = await getWeeklyDietPlan(userId: userId, dayOfWeek: dayOfWeek);

    if (plan == null) return false;

    final item =
        await (select(weeklyDietItems)
              ..where(
                (tbl) =>
                    tbl.planId.equals(plan.id) &
                    tbl.meal.equals(meal) &
                    tbl.foodName.equals(foodName),
              )
              ..limit(1))
            .getSingleOrNull();

    if (item == null) return false;

    return updateWeeklyDietItem(
      id: item.id,
      userId: userId,
      meal: meal,
      foodName: foodName,
      quantity: quantity,
      quantityUnit: quantityUnit,
      calories: calories,
      protein: item.protein,
    );
  }

  // ============================================================
  // EXTRA CALORIES - GET
  // ============================================================

  Future<List<ExtraCaloriesEntry>> getExtraCalories({
    required String userId,
    required DateTime date,
  }) async {
    final selectedDate = _dateOnly(date);
    final nextDate = _nextDate(date);

    return (select(extraCaloriesEntries)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) &
                tbl.date.isBiggerOrEqualValue(selectedDate) &
                tbl.date.isSmallerThanValue(nextDate),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();
  }

  // ============================================================
  // EXTRA CALORIES - SAVE
  // ============================================================

  Future<int> saveExtraCalories({
    required String userId,
    required DateTime date,
    required double calories,
    required String description,
  }) async {
    return into(extraCaloriesEntries).insert(
      ExtraCaloriesEntriesCompanion.insert(
        userId: userId,
        date: _dateOnly(date),
        calories: calories,
        description: Value(description),
        createdAt: DateTime.now(),
      ),
    );
  }

  // ============================================================
  // EXTRA CALORIES - DELETE
  // ============================================================

  Future<bool> deleteExtraCalories({
    required int id,
    required String userId,
  }) async {
    final rows = await (delete(
      extraCaloriesEntries,
    )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).go();

    return rows > 0;
  }

  // ============================================================
  // DIET - ACTUAL CALORIES TOTAL
  // ============================================================

  Future<double> getActualCalories({
    required String userId,
    required DateTime date,
  }) async {
    final dietRows = await getDietEntries(userId: userId, date: date);

    final extraRows = await getExtraCalories(userId: userId, date: date);

    double total = 0;

    for (final entry in dietRows) {
      if (entry.eaten) {
        total += entry.actualCalories;
      }
    }

    for (final entry in extraRows) {
      total += entry.calories;
    }

    return total;
  }

  // ============================================================
  // DIET - PLANNED CALORIES TOTAL
  // ============================================================

  Future<double> getPlannedCalories({
    required String userId,
    required DateTime date,
  }) async {
    final dietRows = await getDietEntries(userId: userId, date: date);

    double total = 0;

    for (final entry in dietRows) {
      total += entry.plannedCalories;
    }

    return total;
  }
  // ============================================================
  // WEEKLY DIET PLANS - GET
  // ============================================================

  Future<List<WeeklyDietPlan>> getWeeklyDietPlans({
    required String userId,
  }) async {
    return (select(weeklyDietPlans)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.dayOfWeek)]))
        .get();
  }

  Future<WeeklyDietPlan?> getWeeklyDietPlan({
    required String userId,
    required int dayOfWeek,
  }) async {
    return (select(weeklyDietPlans)
          ..where(
            (tbl) =>
                tbl.userId.equals(userId) & tbl.dayOfWeek.equals(dayOfWeek),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  // ============================================================
  // WEEKLY DIET PLAN - SAVE / UPDATE
  // ============================================================

  Future<int> saveWeeklyDietPlan({
    required String userId,
    required int dayOfWeek,
    required double targetCalories,
    required double targetProtein,
  }) async {
    final existing = await getWeeklyDietPlan(
      userId: userId,
      dayOfWeek: dayOfWeek,
    );

    final now = DateTime.now();

    if (existing == null) {
      return into(weeklyDietPlans).insert(
        WeeklyDietPlansCompanion.insert(
          userId: userId,
          dayOfWeek: dayOfWeek,
          targetCalories: Value(targetCalories),
          targetProtein: Value(targetProtein),
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    await (update(weeklyDietPlans)..where(
          (tbl) => tbl.id.equals(existing.id) & tbl.userId.equals(userId),
        ))
        .write(
          WeeklyDietPlansCompanion(
            targetCalories: Value(targetCalories),
            targetProtein: Value(targetProtein),
            updatedAt: Value(now),
          ),
        );

    return existing.id;
  }

  // ============================================================
  // WEEKLY DIET PLAN - DELETE
  // ============================================================

  Future<bool> deleteWeeklyDietPlan({
    required int id,
    required String userId,
  }) async {
    final plan =
        await (select(weeklyDietPlans)
              ..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))
              ..limit(1))
            .getSingleOrNull();

    if (plan == null) return false;

    await (delete(weeklyDietItems)..where((tbl) => tbl.planId.equals(id))).go();

    final rows = await (delete(
      weeklyDietPlans,
    )..where((tbl) => tbl.id.equals(id) & tbl.userId.equals(userId))).go();

    return rows > 0;
  }

  // ============================================================
  // WEEKLY DIET ITEMS - GET
  // ============================================================

  Future<List<WeeklyDietItem>> getWeeklyDietItems({
    required int planId,
    required String userId,
  }) async {
    final plan =
        await (select(weeklyDietPlans)
              ..where(
                (tbl) => tbl.id.equals(planId) & tbl.userId.equals(userId),
              )
              ..limit(1))
            .getSingleOrNull();

    if (plan == null) return [];

    return (select(weeklyDietItems)
          ..where((tbl) => tbl.planId.equals(planId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.id)]))
        .get();
  }

  // ============================================================
  // WEEKLY DIET ITEM - ADD
  // ============================================================

  Future<int?> saveWeeklyDietItem({
    required int planId,
    required String userId,
    required String meal,
    required String foodName,
    required double quantity,
    required String quantityUnit,
    required double calories,
    required double protein,
  }) async {
    final plan =
        await (select(weeklyDietPlans)
              ..where(
                (tbl) => tbl.id.equals(planId) & tbl.userId.equals(userId),
              )
              ..limit(1))
            .getSingleOrNull();

    if (plan == null) return null;

    final now = DateTime.now();

    return into(weeklyDietItems).insert(
      WeeklyDietItemsCompanion.insert(
        planId: planId,
        meal: meal,
        foodName: foodName,
        quantity: quantity,
        quantityUnit: quantityUnit,
        calories: calories,
        protein: Value(protein),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  // ============================================================
  // WEEKLY DIET ITEM - UPDATE
  // ============================================================

  Future<bool> updateWeeklyDietItem({
    required int id,
    required String userId,
    required String meal,
    required String foodName,
    required double quantity,
    required String quantityUnit,
    required double calories,
    required double protein,
  }) async {
    final query =
        select(weeklyDietItems).join([
          innerJoin(
            weeklyDietPlans,
            weeklyDietPlans.id.equalsExp(weeklyDietItems.planId),
          ),
        ])..where(
          weeklyDietItems.id.equals(id) & weeklyDietPlans.userId.equals(userId),
        );

    final row = await query.getSingleOrNull();

    if (row == null) return false;

    final rows =
        await (update(
          weeklyDietItems,
        )..where((tbl) => tbl.id.equals(id))).write(
          WeeklyDietItemsCompanion(
            meal: Value(meal),
            foodName: Value(foodName),
            quantity: Value(quantity),
            quantityUnit: Value(quantityUnit),
            calories: Value(calories),
            protein: Value(protein),
            updatedAt: Value(DateTime.now()),
          ),
        );

    return rows > 0;
  }

  // ============================================================
  // WEEKLY DIET ITEM - DELETE
  // ============================================================

  Future<bool> deleteWeeklyDietItem({
    required int id,
    required String userId,
  }) async {
    final query =
        select(weeklyDietItems).join([
          innerJoin(
            weeklyDietPlans,
            weeklyDietPlans.id.equalsExp(weeklyDietItems.planId),
          ),
        ])..where(
          weeklyDietItems.id.equals(id) & weeklyDietPlans.userId.equals(userId),
        );

    final row = await query.getSingleOrNull();

    if (row == null) return false;

    final rows = await (delete(
      weeklyDietItems,
    )..where((tbl) => tbl.id.equals(id))).go();

    return rows > 0;
  }

  // ============================================================
  // WEEKLY DIET - DELETE ENTIRE WEEK
  // ============================================================

  Future<void> deleteAllWeeklyDietPlans({required String userId}) async {
    final plans = await getWeeklyDietPlans(userId: userId);

    for (final plan in plans) {
      await deleteWeeklyDietPlan(id: plan.id, userId: userId);
    }
  }
}

// ============================================================
// DATABASE CONNECTION
// ============================================================

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();

    final file = File(p.join(directory.path, 'fittrack.sqlite'));

    return NativeDatabase.createInBackground(file);
  });
}
