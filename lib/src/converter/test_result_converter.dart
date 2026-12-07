#!/usr/bin/env dart

import 'package:testit_adapter_flutter/src/model/test_result_model.dart';
import 'package:testit_adapter_flutter/src/enum/link_type_enum.dart' as local;
import 'package:testit_adapter_flutter/src/adaptersapi/api.dart' as api;

/// Converts local LinkType enum to API LinkType enum.
/// Defaults to [local.LinkType.related] when type is not provided.
api.LinkType _convertLinkType(local.LinkType? localType) {
  final value = localType ?? local.LinkType.related;

  switch (value) {
    case local.LinkType.related:
      return api.LinkType.related;
    case local.LinkType.blockedBy:
      return api.LinkType.blockedBy;
    case local.LinkType.defect:
      return api.LinkType.defect;
    case local.LinkType.issue:
      return api.LinkType.issue;
    case local.LinkType.requirement:
      return api.LinkType.requirement;
    case local.LinkType.repository:
      return api.LinkType.repository;
  }
}

// Passed Failed Skipped InProgress Blocked
api.TestStatusType mapToStatusType(String status) {
  if (status == "Passed") return api.TestStatusType.succeeded;
  if (status == "Failed") return api.TestStatusType.failed;
  if (status == "Skipped") return api.TestStatusType.incomplete;
  if (status == "InProgress") return api.TestStatusType.inProgress;
  if (status == "Blocked") return api.TestStatusType.incomplete;
  return api.TestStatusType.incomplete;
}

api.LayerApiModel? _toLayerApiModel(final String? layer) {
  final name = layer?.trim();
  if (name == null || name.isEmpty) {
    return null;
  }

  return api.LayerApiModel(name: name, source_: api.LayerSource.run);
}

api.AutoTestResultsForTestRunModel toAutoTestResultsForTestRunModel(
    final String? configurationId, final TestResultModel testResult) {
  var autoTestResultForTestRunModel = api.AutoTestResultsForTestRunModel(
    configurationId: configurationId!,
    autoTestExternalId: testResult.externalId!,
    statusType: mapToStatusType(testResult.outcome?.value ?? ""),
    links: testResult.links
        .map((final link) => api.LinkPostModel(
              url: link.url!,
              hasInfo: link.hasInfo ?? false,
              title: link.title,
              description: link.description,
              type: _convertLinkType(link.type),
            ))
        .toList(),
    failureReasonNames: testResult.failureReasonNames,
    message: testResult.message,
    parameters: testResult.parameters,
    properties: testResult.properties,
    setupResults: testResult.setup,
    stepResults: testResult.steps,
    teardownResults: testResult.teardown,
    traces: testResult.traces,
    duration: testResult.duration,
    startedOn: testResult.startedOn,
    completedOn: testResult.completedOn,
    attachments: testResult.attachments,
  );

  return autoTestResultForTestRunModel;
}

api.AutoTestCreateApiModel toAutoTestCreateApiModel(
    final String? projectId, final TestResultModel testResult) {
  final model = api.AutoTestCreateApiModel(
      classname: testResult.classname,
      description: testResult.description,
      externalId: testResult.externalId!,
      externalKey: testResult.methodName,
      isFlaky: null,
      layer: _toLayerApiModel(testResult.layer),
      labels: testResult.labels
          .map((final name) => api.LabelApiModel(name: name))
          .toList(),
      tags: testResult.tags.toList(),
      links: testResult.links
          .map((final link) => api.LinkCreateApiModel(
              description: link.description,
              title: link.title,
              type: _convertLinkType(link.type),
              url: link.url!))
          .toList(),
      name: testResult.name!,
      namespace: testResult.namespace,
      projectId: projectId!,
      setup: testResult.setup
          .map((final setup) => toAutoTestStepApiModel(setup))
          .toList(),
      shouldCreateWorkItem: null,
      steps: testResult.steps
          .map((final steps) => toAutoTestStepApiModel(steps))
          .toList(),
      teardown: testResult.teardown
          .map((final teardown) => toAutoTestStepApiModel(teardown))
          .toList(),
      title: testResult.title);

  return model;
}

api.AutoTestStepApiModel toAutoTestStepApiModel(
    api.AttachmentPutModelAutoTestStepResultsModel model) {
  var autoTestStepApiModel = api.AutoTestStepApiModel(
      title: model.title!,
      description: model.description,
      steps: model.stepResults
          ?.map((final step) => toAutoTestStepApiModel(step))
          .toList());

  return autoTestStepApiModel;
}

api.AutoTestUpdateApiModel toAutoTestUpdateApiModel(
    final String? projectId, final TestResultModel testResult) {
  final model = api.AutoTestUpdateApiModel(
      classname: testResult.classname,
      description: testResult.description,
      externalId: testResult.externalId!,
      externalKey: testResult.methodName,
      isFlaky: null,
      resetLayer: false,
      layer: _toLayerApiModel(testResult.layer),
      labels: testResult.labels
          .map((final name) => api.LabelApiModel(name: name))
          .toList(),
      tags: testResult.tags.toList(),
      links: testResult.links
          .map((final link) => api.LinkUpdateApiModel(
              description: link.description,
              title: link.title,
              type: _convertLinkType(link.type),
              url: link.url!))
          .toList(),
      name: testResult.name!,
      namespace: testResult.namespace,
      projectId: projectId!,
      setup: testResult.setup
          .map((final setup) => toAutoTestStepApiModel(setup))
          .toList(),
      steps: testResult.steps
          .map((final steps) => toAutoTestStepApiModel(steps))
          .toList(),
      teardown: testResult.teardown
          .map((final teardown) => toAutoTestStepApiModel(teardown))
          .toList(),
      title: testResult.title);

  return model;
}
