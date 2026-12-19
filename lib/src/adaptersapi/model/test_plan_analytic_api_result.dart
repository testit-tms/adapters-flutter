//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of adapters_api;

class TestPlanAnalyticApiResult {
  /// Returns a new [TestPlanAnalyticApiResult] instance.
  TestPlanAnalyticApiResult({
    this.countGroupByStatus = const [],
    this.countGroupByStatusCode = const [],
    this.countGroupByStatusType = const [],
  });

  /// Number of test points grouped by test point status
  List<TestPlanGroupByStatus> countGroupByStatus;

  /// Number of test points grouped by status code
  List<TestPlanGroupByStatusCode> countGroupByStatusCode;

  /// Number of test points grouped by status type
  List<TestPlanGroupByStatusType> countGroupByStatusType;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TestPlanAnalyticApiResult &&
    _deepEquality.equals(other.countGroupByStatus, countGroupByStatus) &&
    _deepEquality.equals(other.countGroupByStatusCode, countGroupByStatusCode) &&
    _deepEquality.equals(other.countGroupByStatusType, countGroupByStatusType);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (countGroupByStatus.hashCode) +
    (countGroupByStatusCode.hashCode) +
    (countGroupByStatusType.hashCode);

  @override
  String toString() => 'TestPlanAnalyticApiResult[countGroupByStatus=$countGroupByStatus, countGroupByStatusCode=$countGroupByStatusCode, countGroupByStatusType=$countGroupByStatusType]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'countGroupByStatus'] = this.countGroupByStatus;
      json[r'countGroupByStatusCode'] = this.countGroupByStatusCode;
      json[r'countGroupByStatusType'] = this.countGroupByStatusType;
    return json;
  }

  /// Returns a new [TestPlanAnalyticApiResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TestPlanAnalyticApiResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TestPlanAnalyticApiResult[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "TestPlanAnalyticApiResult[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return TestPlanAnalyticApiResult(
        countGroupByStatus: TestPlanGroupByStatus.listFromJson(json[r'countGroupByStatus']),
        countGroupByStatusCode: TestPlanGroupByStatusCode.listFromJson(json[r'countGroupByStatusCode']),
        countGroupByStatusType: TestPlanGroupByStatusType.listFromJson(json[r'countGroupByStatusType']),
      );
    }
    return null;
  }

  static List<TestPlanAnalyticApiResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TestPlanAnalyticApiResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TestPlanAnalyticApiResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TestPlanAnalyticApiResult> mapFromJson(dynamic json) {
    final map = <String, TestPlanAnalyticApiResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TestPlanAnalyticApiResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TestPlanAnalyticApiResult-objects as value to a dart map
  static Map<String, List<TestPlanAnalyticApiResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TestPlanAnalyticApiResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TestPlanAnalyticApiResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'countGroupByStatus',
    'countGroupByStatusCode',
    'countGroupByStatusType',
  };
}

