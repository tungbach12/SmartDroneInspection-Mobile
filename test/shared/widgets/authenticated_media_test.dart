import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/core/network/providers.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/shared/widgets/authenticated_media.dart';

// Valid 1x1 transparent PNG.
final _tinyPngBytes = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
);

class _FakeMediaAdapter implements HttpClientAdapter {
  int requests = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests += 1;
    if (options.path.contains('missing')) {
      return ResponseBody.fromString('Not Found', 404);
    }
    return ResponseBody.fromBytes(
      _tinyPngBytes,
      200,
      headers: {
        Headers.contentTypeHeader: ['image/png'],
      },
    );
  }
}

void main() {
  test('AssetPhotoThumbnail.selectPrimaryImage prefers ASSET_PHOTO image', () {
    const pdfDoc = AssetDocument(
      id: 'd-pdf',
      documentType: 'OWNERSHIP',
      fileName: 'deed.pdf',
      contentType: 'application/pdf',
      sizeBytes: 1200,
      createdAt: '',
    );
    const drawing = AssetDocument(
      id: 'd-draw',
      documentType: 'DRAWING',
      fileName: 'plan.png',
      contentType: 'image/png',
      sizeBytes: 2400,
      createdAt: '',
    );
    const photo = AssetDocument(
      id: 'd-photo',
      documentType: 'ASSET_PHOTO',
      fileName: 'exterior.jpg',
      contentType: 'image/jpeg',
      sizeBytes: 3600,
      createdAt: '',
    );

    expect(AssetPhotoThumbnail.selectPrimaryImage(const [pdfDoc]), isNull);
    expect(
      AssetPhotoThumbnail.selectPrimaryImage(const [pdfDoc, drawing])?.id,
      'd-draw',
    );
    expect(
      AssetPhotoThumbnail.selectPrimaryImage(const [pdfDoc, drawing, photo])
          ?.id,
      'd-photo',
    );
  });

  testWidgets('UserAvatar renders base64 data URI and falls back to initial', (
    tester,
  ) async {
    final dataUri = 'data:image/png;base64,${base64Encode(_tinyPngBytes)}';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              UserAvatar(fullName: 'Saigon Infra', avatarUrl: dataUri),
              const UserAvatar(fullName: 'Saigon Infra', avatarUrl: null),
              const UserAvatar(fullName: 'Saigon Infra', avatarUrl: 'bad-data'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('S'), findsNWidgets(2));
  });

  testWidgets(
    'AuthenticatedBytesImage loads once via Dio cache and falls back on 404',
    (tester) async {
      final adapter = _FakeMediaAdapter();
      final fakeDio = Dio()..httpClientAdapter = adapter;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [dioProvider.overrideWithValue(fakeDio)],
          child: const MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  AuthenticatedBytesImage(
                    path: '/assets/a1/documents/d1/content',
                    width: 48,
                    height: 48,
                    fallback: Text('fallback-ok'),
                  ),
                  AuthenticatedBytesImage(
                    path: '/assets/a1/documents/missing/content',
                    width: 48,
                    height: 48,
                    fallback: Text('fallback-404'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('fallback-ok'), findsNothing);
      expect(find.text('fallback-404'), findsOneWidget);
      expect(adapter.requests, 2);
    },
  );
}
