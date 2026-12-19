//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of adapters_api;


class TestPlansApi {
  TestPlansApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Get analytics by TestPlan
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///   Internal (UUID) or global (integer) identifier
  Future<Response> adaptersTestPlansIdAnalyticsGetWithHttpInfo(String id,) async {
    // ignore: prefer_const_declarations
    final path = r'/adapters/testPlans/{id}/analytics'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get analytics by TestPlan
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///   Internal (UUID) or global (integer) identifier
  Future<TestPlanAnalyticApiResult?> adaptersTestPlansIdAnalyticsGet(String id,) async {
    final response = await adaptersTestPlansIdAnalyticsGetWithHttpInfo(id,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TestPlanAnalyticApiResult',) as TestPlanAnalyticApiResult;
    
    }
    return null;
  }

  /// Get TestPlan by Id or GlobalId
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///   Internal (UUID) or global (integer) identifier
  Future<Response> adaptersTestPlansIdGetWithHttpInfo(String id,) async {
    // ignore: prefer_const_declarations
    final path = r'/adapters/testPlans/{id}'
      .replaceAll('{id}', id);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get TestPlan by Id or GlobalId
  ///
  /// Parameters:
  ///
  /// * [String] id (required):
  ///   Internal (UUID) or global (integer) identifier
  Future<TestPlanApiResult?> adaptersTestPlansIdGet(String id,) async {
    final response = await adaptersTestPlansIdGetWithHttpInfo(id,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'TestPlanApiResult',) as TestPlanApiResult;
    
    }
    return null;
  }

  /// Update TestPlan
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [UpdateTestPlanApiModel] updateTestPlanApiModel:
  Future<Response> adaptersTestPlansPutWithHttpInfo({ UpdateTestPlanApiModel? updateTestPlanApiModel, }) async {
    // ignore: prefer_const_declarations
    final path = r'/adapters/testPlans';

    // ignore: prefer_final_locals
    Object? postBody = updateTestPlanApiModel;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PUT',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Update TestPlan
  ///
  /// Parameters:
  ///
  /// * [UpdateTestPlanApiModel] updateTestPlanApiModel:
  Future<void> adaptersTestPlansPut({ UpdateTestPlanApiModel? updateTestPlanApiModel, }) async {
    final response = await adaptersTestPlansPutWithHttpInfo( updateTestPlanApiModel: updateTestPlanApiModel, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}
