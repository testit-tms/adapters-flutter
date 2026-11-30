import 'package:flutter_test/flutter_test.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_port_policy.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_release_resolver.dart';
import 'package:testit_adapter_flutter/src/service/sync_storage/sync_storage_version.dart';

void main() {
  group('SyncStorageVersion', () {
    test('parse numeric and channel', () {
      final numeric = SyncStorageVersion.parse('v0.4.3');
      expect(numeric.patch, 3);
      expect(numeric.tmsChannel, '');
      expect(SyncStorageVersion.normalizedTag(numeric), 'v0.4.3');

      final channel = SyncStorageVersion.parse('0.4.3-tms-6.0');
      expect(channel.tmsChannel, '6.0');
      expect(SyncStorageVersion.normalizedTag(channel), 'v0.4.3-tms-6.0');
    });

    test('selectLatest same minor channel', () {
      final floor = SyncStorageVersion.parse('v0.4.0');
      final selected = SyncStorageReleaseResolver.selectLatest(floor, [
        'v0.4.1',
        'v0.4.3',
        'v0.5.0',
        'v0.4.2-tms-6.0',
        'v0.3.9',
      ]);
      expect(selected, 'v0.4.3');
    });

    test('selectLatest respects tms channel', () {
      final floor = SyncStorageVersion.parse('v0.4.0-tms-6.0');
      final selected = SyncStorageReleaseResolver.selectLatest(floor, [
        'v0.4.3',
        'v0.4.1-tms-6.0',
        'v0.4.3-tms-6.0',
        'v0.4.2-tms-5.8',
      ]);
      expect(selected, 'v0.4.3-tms-6.0');
    });
  });

  group('SyncStoragePortPolicy', () {
    test('resolvePortAction', () {
      expect(
        SyncStoragePortPolicy.resolvePortAction(
          healthOk: false,
          runningTestRunId: null,
          myTestRunId: 'a',
        ),
        SyncStoragePortAction.startNew,
      );
      expect(
        SyncStoragePortPolicy.resolvePortAction(
          healthOk: true,
          runningTestRunId: null,
          myTestRunId: 'a',
        ),
        SyncStoragePortAction.attach,
      );
      expect(
        SyncStoragePortPolicy.resolvePortAction(
          healthOk: true,
          runningTestRunId: 'a',
          myTestRunId: 'a',
        ),
        SyncStoragePortAction.attach,
      );
      expect(
        SyncStoragePortPolicy.resolvePortAction(
          healthOk: true,
          runningTestRunId: 'b',
          myTestRunId: 'a',
        ),
        SyncStoragePortAction.tryNext,
      );
      expect(
        SyncStoragePortPolicy.resolvePortAction(
          healthOk: true,
          runningTestRunId: 'b',
          myTestRunId: 'a',
          allowForeignAttach: true,
        ),
        SyncStoragePortAction.attach,
      );
    });
  });
}
