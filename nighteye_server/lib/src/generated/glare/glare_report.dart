/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// One oncoming high beam, placed on a grid of about 110 metres.
abstract class GlareReport implements _is.TableRow<int?>, _is.ProtocolSerialization {
  GlareReport._({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.seconds,
    required this.seenAt,
    required this.replay,
  });

  factory GlareReport({
    int? id,
    required double latitude,
    required double longitude,
    required double seconds,
    required DateTime seenAt,
    required bool replay,
  }) = _GlareReportImpl;

  factory GlareReport.fromJson(Map<String, dynamic> jsonSerialization) {
    return GlareReport(
      id: jsonSerialization['id'] as int?,
      latitude: (jsonSerialization['latitude'] as num).toDouble(),
      longitude: (jsonSerialization['longitude'] as num).toDouble(),
      seconds: (jsonSerialization['seconds'] as num).toDouble(),
      seenAt: _is.DateTimeJsonExtension.fromJson(jsonSerialization['seenAt']),
      replay: _is.BoolJsonExtension.fromJson(jsonSerialization['replay']),
    );
  }

  static final t = GlareReportTable();

  static const db = GlareReportRepository._();

  @override
  int? id;

  double latitude;

  double longitude;

  /// How long the glare lasted.
  double seconds;

  /// Set by the server.
  DateTime seenAt;

  /// True when it came from a recorded clip rather than a drive.
  bool replay;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [GlareReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  GlareReport copyWith({
    int? id,
    double? latitude,
    double? longitude,
    double? seconds,
    DateTime? seenAt,
    bool? replay,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'GlareReport',
      if (id != null) 'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'seconds': seconds,
      'seenAt': seenAt.toJson(),
      'replay': replay,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'GlareReport',
      if (id != null) 'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'seconds': seconds,
      'seenAt': seenAt.toJson(),
      'replay': replay,
    };
  }

  static GlareReportInclude include() {
    return GlareReportInclude._();
  }

  static GlareReportIncludeList includeList({
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    GlareReportInclude? include,
  }) {
    return GlareReportIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _GlareReportImpl extends GlareReport {
  _GlareReportImpl({
    int? id,
    required double latitude,
    required double longitude,
    required double seconds,
    required DateTime seenAt,
    required bool replay,
  }) : super._(
         id: id,
         latitude: latitude,
         longitude: longitude,
         seconds: seconds,
         seenAt: seenAt,
         replay: replay,
       );

  /// Returns a shallow copy of this [GlareReport]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  GlareReport copyWith({
    Object? id = _Undefined,
    double? latitude,
    double? longitude,
    double? seconds,
    DateTime? seenAt,
    bool? replay,
  }) {
    return GlareReport(
      id: id is int? ? id : this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      seconds: seconds ?? this.seconds,
      seenAt: seenAt ?? this.seenAt,
      replay: replay ?? this.replay,
    );
  }
}

class GlareReportUpdateTable extends _is.UpdateTable<GlareReportTable> {
  GlareReportUpdateTable(super.table);

  _is.ColumnValue<double, double> latitude(double value) => _is.ColumnValue(
    table.latitude,
    value,
  );

  _is.ColumnValue<double, double> longitude(double value) => _is.ColumnValue(
    table.longitude,
    value,
  );

  _is.ColumnValue<double, double> seconds(double value) => _is.ColumnValue(
    table.seconds,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> seenAt(DateTime value) => _is.ColumnValue(
    table.seenAt,
    value,
  );

  _is.ColumnValue<bool, bool> replay(bool value) => _is.ColumnValue(
    table.replay,
    value,
  );
}

class GlareReportTable extends _is.Table<int?> {
  GlareReportTable({super.tableRelation}) : super(tableName: 'glare_report') {
    updateTable = GlareReportUpdateTable(this);
    latitude = _is.ColumnDouble(
      'latitude',
      this,
    );
    longitude = _is.ColumnDouble(
      'longitude',
      this,
    );
    seconds = _is.ColumnDouble(
      'seconds',
      this,
    );
    seenAt = _is.ColumnDateTime(
      'seenAt',
      this,
    );
    replay = _is.ColumnBool(
      'replay',
      this,
    );
  }

  late final GlareReportUpdateTable updateTable;

  late final _is.ColumnDouble latitude;

  late final _is.ColumnDouble longitude;

  /// How long the glare lasted.
  late final _is.ColumnDouble seconds;

  /// Set by the server.
  late final _is.ColumnDateTime seenAt;

  /// True when it came from a recorded clip rather than a drive.
  late final _is.ColumnBool replay;

  @override
  List<_is.Column> get columns => [
    id,
    latitude,
    longitude,
    seconds,
    seenAt,
    replay,
  ];
}

class GlareReportInclude extends _is.IncludeObject {
  GlareReportInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => GlareReport.t;
}

class GlareReportIncludeList extends _is.IncludeList {
  GlareReportIncludeList._({
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(GlareReport.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => GlareReport.t;
}

class GlareReportRepository {
  const GlareReportRepository._();

  /// Returns a list of [GlareReport]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<GlareReport>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<GlareReport>(
      where: where?.call(GlareReport.t),
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [GlareReport]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `GlareReport.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<GlareReport>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<GlareReport>(
      where: where?.call(GlareReport.t),
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [GlareReport] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<GlareReport?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    int? offset,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<GlareReport>(
      where: where?.call(GlareReport.t),
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [GlareReport] by its [id] or null if no such row exists.
  Future<GlareReport?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<GlareReport>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [GlareReport]s in the list and returns the inserted rows.
  ///
  /// The returned [GlareReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> insert(
    _is.DatabaseSession session,
    List<GlareReport> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<GlareReport>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [GlareReport] and returns the inserted row.
  ///
  /// The returned [GlareReport] will have its `id` field set.
  Future<GlareReport> insertRow(
    _is.DatabaseSession session,
    GlareReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<GlareReport>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [GlareReport]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [GlareReport]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> upsert(
    _is.DatabaseSession session,
    List<GlareReport> rows, {
    required _is.ColumnSelections<GlareReportTable> conflictColumns,
    _is.ColumnSelections<GlareReportTable>? updateColumns,
    _is.WhereExpressionBuilder<GlareReportTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<GlareReport>(
      rows,
      conflictColumns: conflictColumns(GlareReport.t),
      updateColumns: updateColumns?.call(GlareReport.t),
      updateWhere: updateWhere?.call(GlareReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [GlareReport] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [GlareReport] will have its `id` field set.
  Future<GlareReport?> upsertRow(
    _is.DatabaseSession session,
    GlareReport row, {
    required _is.ColumnSelections<GlareReportTable> conflictColumns,
    _is.ColumnSelections<GlareReportTable>? updateColumns,
    _is.WhereExpressionBuilder<GlareReportTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<GlareReport>(
      row,
      conflictColumns: conflictColumns(GlareReport.t),
      updateColumns: updateColumns?.call(GlareReport.t),
      updateWhere: updateWhere?.call(GlareReport.t),
      transaction: transaction,
    );
  }

  /// Updates all [GlareReport]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> update(
    _is.DatabaseSession session,
    List<GlareReport> rows, {
    _is.ColumnSelections<GlareReportTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<GlareReport>(
      rows,
      columns: columns?.call(GlareReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [GlareReport]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<GlareReport> updateRow(
    _is.DatabaseSession session,
    GlareReport row, {
    _is.ColumnSelections<GlareReportTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<GlareReport>(
      row,
      columns: columns?.call(GlareReport.t),
      transaction: transaction,
    );
  }

  /// Updates a single [GlareReport] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<GlareReport?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<GlareReportUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<GlareReport>(
      id,
      columnValues: columnValues(GlareReport.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [GlareReport]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<GlareReportUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<GlareReportTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<GlareReport>(
      columnValues: columnValues(GlareReport.t.updateTable),
      where: where(GlareReport.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [GlareReport]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> delete(
    _is.DatabaseSession session,
    List<GlareReport> rows, {
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<GlareReport>(
      rows,
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [GlareReport].
  Future<GlareReport> deleteRow(
    _is.DatabaseSession session,
    GlareReport row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<GlareReport>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<GlareReport>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GlareReportTable> where,
    _is.OrderByBuilder<GlareReportTable>? orderBy,
    _is.OrderByListBuilder<GlareReportTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<GlareReport>(
      where: where(GlareReport.t),
      orderBy: orderBy?.call(GlareReport.t),
      orderByList: orderByList?.call(GlareReport.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<GlareReportTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<GlareReport>(
      where: where?.call(GlareReport.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [GlareReport] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<GlareReportTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<GlareReport>(
      where: where(GlareReport.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
