//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of adapters_api;

class TestPlanApiResult {
  /// Returns a new [TestPlanApiResult] instance.
  TestPlanApiResult({
    required this.id,
    required this.name,
    this.attributes = const {},
    required this.status,
    required this.createdById,
    required this.globalId,
    required this.isDeleted,
    this.lockedById,
    this.tags = const [],
    this.url,
    this.bindDefectsToExternalIssueEnabled,
    this.startDate,
    this.endDate,
    this.description,
    this.build,
    this.projectId,
    this.productName,
    this.hasAutomaticDurationTimer,
    this.startedOn,
    this.completedOn,
    this.createdDate,
    this.modifiedDate,
    this.modifiedById,
    this.lockedDate,
  });

  /// Test plan unique internal identifier
  String id;

  /// Test plan name
  String name;

  /// Key value pair of test plan custom attributes
  Map<String, Object> attributes;

  /// Test plan status
  TestPlanStatusModel status;

  /// Unique identifier of user who created test plan
  String createdById;

  /// Test plan unique global identifier; used for search
  int globalId;

  /// Boolean flag defines if test plan is archived
  bool isDeleted;

  /// User who locked test plan modification internal identifier
  String? lockedById;

  /// Test plan tag names collection
  List<TagModel>? tags;

  /// Url of the issue-tracker issue linked to the test plan
  String? url;

  /// Indicates whether created defects are linked to the test plan external issue
  bool? bindDefectsToExternalIssueEnabled;

  /// Date and time of test plan start
  DateTime? startDate;

  /// Date and time of test plan end
  DateTime? endDate;

  /// Test plan description
  String? description;

  /// Build of the application on which test plan is executed
  String? build;

  /// Project unique identifier
  String? projectId;

  /// Name of the testing product
  String? productName;

  /// Boolean flag defines if test plan has automatic duration timer
  bool? hasAutomaticDurationTimer;

  /// Date and time of test plan start; set when test plan is started (status changed to In Progress)
  DateTime? startedOn;

  /// Date and time of test plan end; set when test plan is completed (status changed to Completed)
  DateTime? completedOn;

  /// Date and time of test plan creation
  DateTime? createdDate;

  /// Date and time of last test plan modification
  DateTime? modifiedDate;

  /// Unique identifier of user who applied last test plan modification
  String? modifiedById;

  /// Test plan lock date and time
  DateTime? lockedDate;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TestPlanApiResult &&
    other.id == id &&
    other.name == name &&
    _deepEquality.equals(other.attributes, attributes) &&
    other.status == status &&
    other.createdById == createdById &&
    other.globalId == globalId &&
    other.isDeleted == isDeleted &&
    other.lockedById == lockedById &&
    _deepEquality.equals(other.tags, tags) &&
    other.url == url &&
    other.bindDefectsToExternalIssueEnabled == bindDefectsToExternalIssueEnabled &&
    other.startDate == startDate &&
    other.endDate == endDate &&
    other.description == description &&
    other.build == build &&
    other.projectId == projectId &&
    other.productName == productName &&
    other.hasAutomaticDurationTimer == hasAutomaticDurationTimer &&
    other.startedOn == startedOn &&
    other.completedOn == completedOn &&
    other.createdDate == createdDate &&
    other.modifiedDate == modifiedDate &&
    other.modifiedById == modifiedById &&
    other.lockedDate == lockedDate;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id.hashCode) +
    (name.hashCode) +
    (attributes.hashCode) +
    (status.hashCode) +
    (createdById.hashCode) +
    (globalId.hashCode) +
    (isDeleted.hashCode) +
    (lockedById == null ? 0 : lockedById!.hashCode) +
    (tags == null ? 0 : tags!.hashCode) +
    (url == null ? 0 : url!.hashCode) +
    (bindDefectsToExternalIssueEnabled == null ? 0 : bindDefectsToExternalIssueEnabled!.hashCode) +
    (startDate == null ? 0 : startDate!.hashCode) +
    (endDate == null ? 0 : endDate!.hashCode) +
    (description == null ? 0 : description!.hashCode) +
    (build == null ? 0 : build!.hashCode) +
    (projectId == null ? 0 : projectId!.hashCode) +
    (productName == null ? 0 : productName!.hashCode) +
    (hasAutomaticDurationTimer == null ? 0 : hasAutomaticDurationTimer!.hashCode) +
    (startedOn == null ? 0 : startedOn!.hashCode) +
    (completedOn == null ? 0 : completedOn!.hashCode) +
    (createdDate == null ? 0 : createdDate!.hashCode) +
    (modifiedDate == null ? 0 : modifiedDate!.hashCode) +
    (modifiedById == null ? 0 : modifiedById!.hashCode) +
    (lockedDate == null ? 0 : lockedDate!.hashCode);

  @override
  String toString() => 'TestPlanApiResult[id=$id, name=$name, attributes=$attributes, status=$status, createdById=$createdById, globalId=$globalId, isDeleted=$isDeleted, lockedById=$lockedById, tags=$tags, url=$url, bindDefectsToExternalIssueEnabled=$bindDefectsToExternalIssueEnabled, startDate=$startDate, endDate=$endDate, description=$description, build=$build, projectId=$projectId, productName=$productName, hasAutomaticDurationTimer=$hasAutomaticDurationTimer, startedOn=$startedOn, completedOn=$completedOn, createdDate=$createdDate, modifiedDate=$modifiedDate, modifiedById=$modifiedById, lockedDate=$lockedDate]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'name'] = this.name;
      json[r'attributes'] = this.attributes;
      json[r'status'] = this.status;
      json[r'createdById'] = this.createdById;
      json[r'globalId'] = this.globalId;
      json[r'isDeleted'] = this.isDeleted;
    if (this.lockedById != null) {
      json[r'lockedById'] = this.lockedById;
    } else {
      json[r'lockedById'] = null;
    }
    if (this.tags != null) {
      json[r'tags'] = this.tags;
    } else {
      json[r'tags'] = null;
    }
    if (this.url != null) {
      json[r'url'] = this.url;
    } else {
      json[r'url'] = null;
    }
    if (this.bindDefectsToExternalIssueEnabled != null) {
      json[r'bindDefectsToExternalIssueEnabled'] = this.bindDefectsToExternalIssueEnabled;
    } else {
      json[r'bindDefectsToExternalIssueEnabled'] = null;
    }
    if (this.startDate != null) {
      json[r'startDate'] = this.startDate!.toUtc().toIso8601String();
    } else {
      json[r'startDate'] = null;
    }
    if (this.endDate != null) {
      json[r'endDate'] = this.endDate!.toUtc().toIso8601String();
    } else {
      json[r'endDate'] = null;
    }
    if (this.description != null) {
      json[r'description'] = this.description;
    } else {
      json[r'description'] = null;
    }
    if (this.build != null) {
      json[r'build'] = this.build;
    } else {
      json[r'build'] = null;
    }
    if (this.projectId != null) {
      json[r'projectId'] = this.projectId;
    } else {
      json[r'projectId'] = null;
    }
    if (this.productName != null) {
      json[r'productName'] = this.productName;
    } else {
      json[r'productName'] = null;
    }
    if (this.hasAutomaticDurationTimer != null) {
      json[r'hasAutomaticDurationTimer'] = this.hasAutomaticDurationTimer;
    } else {
      json[r'hasAutomaticDurationTimer'] = null;
    }
    if (this.startedOn != null) {
      json[r'startedOn'] = this.startedOn!.toUtc().toIso8601String();
    } else {
      json[r'startedOn'] = null;
    }
    if (this.completedOn != null) {
      json[r'completedOn'] = this.completedOn!.toUtc().toIso8601String();
    } else {
      json[r'completedOn'] = null;
    }
    if (this.createdDate != null) {
      json[r'createdDate'] = this.createdDate!.toUtc().toIso8601String();
    } else {
      json[r'createdDate'] = null;
    }
    if (this.modifiedDate != null) {
      json[r'modifiedDate'] = this.modifiedDate!.toUtc().toIso8601String();
    } else {
      json[r'modifiedDate'] = null;
    }
    if (this.modifiedById != null) {
      json[r'modifiedById'] = this.modifiedById;
    } else {
      json[r'modifiedById'] = null;
    }
    if (this.lockedDate != null) {
      json[r'lockedDate'] = this.lockedDate!.toUtc().toIso8601String();
    } else {
      json[r'lockedDate'] = null;
    }
    return json;
  }

  /// Returns a new [TestPlanApiResult] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static TestPlanApiResult? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        requiredKeys.forEach((key) {
          assert(json.containsKey(key), 'Required key "TestPlanApiResult[$key]" is missing from JSON.');
          assert(json[key] != null, 'Required key "TestPlanApiResult[$key]" has a null value in JSON.');
        });
        return true;
      }());

      return TestPlanApiResult(
        id: mapValueOfType<String>(json, r'id')!,
        name: mapValueOfType<String>(json, r'name')!,
        attributes: mapCastOfType<String, Object>(json, r'attributes')!,
        status: TestPlanStatusModel.fromJson(json[r'status'])!,
        createdById: mapValueOfType<String>(json, r'createdById')!,
        globalId: mapValueOfType<int>(json, r'globalId')!,
        isDeleted: mapValueOfType<bool>(json, r'isDeleted')!,
        lockedById: mapValueOfType<String>(json, r'lockedById'),
        tags: TagModel.listFromJson(json[r'tags']),
        url: mapValueOfType<String>(json, r'url'),
        bindDefectsToExternalIssueEnabled: mapValueOfType<bool>(json, r'bindDefectsToExternalIssueEnabled'),
        startDate: mapDateTime(json, r'startDate', r''),
        endDate: mapDateTime(json, r'endDate', r''),
        description: mapValueOfType<String>(json, r'description'),
        build: mapValueOfType<String>(json, r'build'),
        projectId: mapValueOfType<String>(json, r'projectId'),
        productName: mapValueOfType<String>(json, r'productName'),
        hasAutomaticDurationTimer: mapValueOfType<bool>(json, r'hasAutomaticDurationTimer'),
        startedOn: mapDateTime(json, r'startedOn', r''),
        completedOn: mapDateTime(json, r'completedOn', r''),
        createdDate: mapDateTime(json, r'createdDate', r''),
        modifiedDate: mapDateTime(json, r'modifiedDate', r''),
        modifiedById: mapValueOfType<String>(json, r'modifiedById'),
        lockedDate: mapDateTime(json, r'lockedDate', r''),
      );
    }
    return null;
  }

  static List<TestPlanApiResult> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TestPlanApiResult>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TestPlanApiResult.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TestPlanApiResult> mapFromJson(dynamic json) {
    final map = <String, TestPlanApiResult>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = TestPlanApiResult.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TestPlanApiResult-objects as value to a dart map
  static Map<String, List<TestPlanApiResult>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TestPlanApiResult>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TestPlanApiResult.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'name',
    'attributes',
    'status',
    'createdById',
    'globalId',
    'isDeleted',
  };
}

