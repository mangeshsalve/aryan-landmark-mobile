import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/utils/date_time_format.dart';
import '../../customers/data/models/customer.dart';
import '../../follow_ups/data/models/follow_up.dart';
import '../../properties/data/models/property.dart';
import '../data/models/inquiry.dart';
import 'inquiry_pdf_image_fetcher.dart';

/// Caps how many photos are downloaded/embedded per section — keeps the
/// PDF a reasonable size and bounds how many network requests one export
/// makes (CLAUDE.md Phase 17A Part 4: "do not download an unlimited
/// number of images").
const _maxPhotosPerSection = 4;

/// Builds a professional Inquiry Report PDF entirely from data already
/// available on [inquiry]/[followUps] (loaded by the Inquiry Detail
/// screen), plus the optional [enrichedCustomer] fetched separately for
/// address fields the embedded customer summary doesn't carry (CLAUDE.md
/// Phase 17A Part 1). Every section degrades gracefully when its backing
/// data is absent — a lightweight inquiry (no customer, no property) must
/// still produce a complete PDF (Part 9).
Future<Uint8List> buildInquiryPdf({
  required Inquiry inquiry,
  required List<FollowUp> followUps,
  required InquiryPdfImageFetcher imageFetcher,
  Customer? enrichedCustomer,
}) async {
  final inquiryPhotoCandidates = inquiry.photos
      .take(_maxPhotosPerSection)
      .map((a) => (url: a.fileUrl, caption: a.fileName))
      .toList();
  final inquiryPhotos = await _downloadPhotos(imageFetcher, inquiryPhotoCandidates);

  final propertyPhotoCandidates = inquiry.property != null
      ? inquiry.property!.photoUrls
          .take(_maxPhotosPerSection)
          .map((url) => (url: url, caption: 'Property Photo'))
          .toList()
      : const <({String? url, String caption})>[];
  final propertyPhotos = await _downloadPhotos(imageFetcher, propertyPhotoCandidates);

  final generatedAt = DateTime.now();
  final doc = pw.Document();

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (context) => context.pageNumber == 1 ? _buildHeader(inquiry, generatedAt) : pw.SizedBox(),
      build: (context) => [
        _sectionTitle('Inquiry Details'),
        _keyValueTable([
          ('Inquiry Number', inquiry.inquiryNumber),
          ('Status', inquiry.status?.label ?? '—'),
          ('Type', inquiry.type?.label ?? '—'),
          ('Priority', inquiry.priority?.label ?? '—'),
          ('External Reference', inquiry.externalReference ?? '—'),
          ('Remarks', inquiry.remarks ?? '—'),
          ('Created At', inquiry.createdAt != null ? formatFriendlyDateTime(inquiry.createdAt!) : '—'),
          ('Updated At', inquiry.updatedAt != null ? formatFriendlyDateTime(inquiry.updatedAt!) : '—'),
        ]),
        pw.SizedBox(height: 16),
        _sectionTitle('Customer Details'),
        _buildCustomerSection(inquiry, enrichedCustomer),
        pw.SizedBox(height: 16),
        _sectionTitle('Property Details'),
        _buildPropertySection(inquiry),
        pw.SizedBox(height: 16),
        _sectionTitle('Assignment Details'),
        _keyValueTable([
          ('Assigned To', inquiry.assignedTo?.name ?? 'Not assigned'),
          ('Handled By', inquiry.handledBy?.name ?? 'Not assigned'),
        ]),
        pw.SizedBox(height: 16),
        _sectionTitle('Follow-up History'),
        _buildFollowUpsSection(followUps),
        pw.SizedBox(height: 16),
        _sectionTitle('Attachments'),
        _buildAttachmentsSection(inquiry, inquiryPhotos, propertyPhotos),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _buildHeader(Inquiry inquiry, DateTime generatedAt) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text('ARYAN LANDMARK', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
      pw.Text('INQUIRY REPORT', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
      pw.SizedBox(height: 8),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('Inquiry Number: ${inquiry.inquiryNumber}', style: const pw.TextStyle(fontSize: 10)),
          pw.Text('Generated: ${formatFriendlyDateTime(generatedAt)}', style: const pw.TextStyle(fontSize: 10)),
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Divider(color: PdfColors.grey400),
    ],
  );
}

pw.Widget _sectionTitle(String title) {
  return pw.Container(
    margin: const pw.EdgeInsets.only(bottom: 6),
    padding: const pw.EdgeInsets.only(bottom: 4),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey400, width: 0.5)),
    ),
    child: pw.Text(
      title,
      style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey900),
    ),
  );
}

pw.Widget _keyValueTable(List<(String, String)> rows) {
  return pw.Table(
    columnWidths: const {0: pw.FixedColumnWidth(150), 1: pw.FlexColumnWidth()},
    children: [
      for (final (label, value) in rows)
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Text(
                label,
                style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(vertical: 3),
              child: pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
            ),
          ],
        ),
    ],
  );
}

pw.Widget _italicNote(String text) {
  return pw.Text(text, style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic, color: PdfColors.grey700));
}

/// `inquiry.customer` (an `InquiryCustomerSummary`) never carries address —
/// only [enrichedCustomer], fetched via the existing `GET /customers/{id}`
/// when available, does. If that fetch failed, the report still shows
/// name/mobile/email from the summary rather than omitting the section.
pw.Widget _buildCustomerSection(Inquiry inquiry, Customer? enrichedCustomer) {
  final summary = inquiry.customer;
  if (summary == null) {
    return _italicNote('No customer linked yet');
  }

  final rows = <(String, String)>[
    ('Name', summary.name),
    ('Mobile', summary.mobile ?? enrichedCustomer?.mobile ?? '—'),
    ('Email', summary.email ?? enrichedCustomer?.email ?? '—'),
  ];

  if (enrichedCustomer != null) {
    final addressParts = [
      enrichedCustomer.address,
      enrichedCustomer.city,
      enrichedCustomer.state,
      enrichedCustomer.pincode,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();
    if (addressParts.isNotEmpty) rows.add(('Address', addressParts.join(', ')));
  }

  return _keyValueTable(rows);
}

pw.Widget _buildPropertySection(Inquiry inquiry) {
  final property = inquiry.property;
  if (property == null) {
    return _italicNote('No property linked yet');
  }

  final addressParts = [
    property.address,
    property.locality,
    property.city,
    property.state,
    property.pincode,
  ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();

  final table = _keyValueTable([
    ('Property Code', property.propertyCode),
    ('Type', property.propertyType),
    ('Category', property.category?.label ?? '—'),
    ('Status', property.status?.label ?? '—'),
    ('Area', property.area != null ? '${property.area}${property.areaUnit != null ? ' ${property.areaUnit}' : ''}' : '—'),
    // India-only application — price is always INR, so no unit suffix
    // (client requirement); `priceUnit` may still exist on older records
    // but is no longer shown.
    ('Price', property.price != null ? '₹${property.price}' : '—'),
    if (addressParts.isNotEmpty) ('Address', addressParts.join(', ')),
  ]);

  final mapsUrl = _mapsUrlFor(property);
  if (mapsUrl == null) return table;

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      table,
      pw.SizedBox(height: 4),
      pw.Row(
        children: [
          pw.Text(
            'Location:  ',
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700),
          ),
          pw.UrlLink(
            destination: mapsUrl,
            child: pw.Text(
              'View Location on Google Maps',
              style: pw.TextStyle(fontSize: 10, color: PdfColors.blue700, decoration: pw.TextDecoration.underline),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Prefers the property's own saved `mapUrl` — the exact location the
/// user picked (CLAUDE.md: "do not rebuild a different approximate
/// Google Maps URL when mapUrl already exists"). Only falls back to
/// reconstructing an address-based search link when no `mapUrl` was ever
/// saved, so a property with neither still degrades safely instead of
/// producing an invalid link.
String? _mapsUrlFor(Property property) {
  final savedUrl = property.mapUrl?.trim();
  if (savedUrl != null && savedUrl.isNotEmpty) return savedUrl;
  return _googleMapsUrlFor(property);
}

/// Builds a Google Maps search-query link from whichever of
/// `address`/`city`/`state`/`pincode` are actually present — no API key,
/// no geocoding, just the standard `google.com/maps/search` deep-link
/// format. Returns `null` when none of those fields have usable text, so
/// a property with no location data (or no property at all — the caller
/// never reaches this for a lightweight inquiry) never produces an
/// invalid link. Used only as a fallback when no `mapUrl` was saved — see
/// [_mapsUrlFor].
String? _googleMapsUrlFor(Property property) {
  final locationParts = [
    property.address,
    property.city,
    property.state,
    property.pincode,
  ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();
  if (locationParts.isEmpty) return null;

  final query = Uri.encodeComponent(locationParts.join(', '));
  return 'https://www.google.com/maps/search/?api=1&query=$query';
}

/// Follow-ups are rendered in the order already returned by
/// `GET /inquiries/{id}/follow-ups` (backend-sorted `scheduledAt`
/// ascending) — never re-sorted here (CLAUDE.md Phase 17A Part 3: "do not
/// recalculate any backend business logic").
pw.Widget _buildFollowUpsSection(List<FollowUp> followUps) {
  if (followUps.isEmpty) {
    return _italicNote('No follow-ups recorded.');
  }

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      for (final followUp in followUps)
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 4),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  pw.Text(
                    formatFriendlyDateTime(followUp.scheduledAt),
                    style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.SizedBox(width: 8),
                  pw.Text(
                    '(${followUp.status?.label ?? 'Unknown'})',
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                  if (followUp.reminderEnabled) ...[
                    pw.SizedBox(width: 8),
                    pw.Text('Reminder set', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                  ],
                ],
              ),
              if (followUp.notes != null && followUp.notes!.trim().isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(followUp.notes!, style: const pw.TextStyle(fontSize: 9)),
                ),
            ],
          ),
        ),
    ],
  );
}

pw.Widget _buildAttachmentsSection(
  Inquiry inquiry,
  List<_DownloadedPhoto> inquiryPhotos,
  List<_DownloadedPhoto> propertyPhotos,
) {
  final totalPhotoCount = inquiry.photos.length + (inquiry.property?.photoUrls.length ?? 0);
  final embeddedPhotos = [...inquiryPhotos, ...propertyPhotos];

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Text('Photos: $totalPhotoCount', style: const pw.TextStyle(fontSize: 10)),
      if (embeddedPhotos.isNotEmpty) ...[
        pw.SizedBox(height: 6),
        pw.Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final photo in embeddedPhotos)
              pw.Column(
                children: [
                  pw.Container(
                    width: 110,
                    height: 110,
                    decoration: const pw.BoxDecoration(border: pw.Border.fromBorderSide(pw.BorderSide(color: PdfColors.grey400))),
                    child: pw.Image(photo.image, fit: pw.BoxFit.cover),
                  ),
                  pw.SizedBox(height: 2),
                  pw.SizedBox(
                    width: 110,
                    child: pw.Text(
                      photo.caption,
                      style: const pw.TextStyle(fontSize: 7),
                      textAlign: pw.TextAlign.center,
                      maxLines: 1,
                      overflow: pw.TextOverflow.clip,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ] else if (totalPhotoCount > 0)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 4),
          child: _italicNote('(Photos could not be included in this report.)'),
        ),
    ],
  );
}

class _DownloadedPhoto {
  const _DownloadedPhoto({required this.image, required this.caption});

  final pw.MemoryImage image;
  final String caption;
}

/// Downloads and decodes each candidate in order (deliberately sequential,
/// not parallel — this list is already small per [_maxPhotosPerSection]).
/// Any single failure (network, timeout, undecodable bytes) just skips
/// that photo — never throws, so one bad photo can never fail the whole
/// PDF export (CLAUDE.md Phase 17A Part 4).
Future<List<_DownloadedPhoto>> _downloadPhotos(
  InquiryPdfImageFetcher fetcher,
  List<({String? url, String caption})> candidates,
) async {
  final results = <_DownloadedPhoto>[];
  for (final candidate in candidates) {
    final url = candidate.url;
    if (url == null || url.isEmpty) continue;
    final bytes = await fetcher.fetch(url);
    if (bytes == null) continue;
    try {
      results.add(_DownloadedPhoto(image: pw.MemoryImage(bytes), caption: candidate.caption));
    } catch (_) {
      continue;
    }
  }
  return results;
}
