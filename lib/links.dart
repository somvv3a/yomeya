import 'package:web/web.dart' as web;

void openExternalUrl(String url) {
  try {
    web.window.open(url, '_blank');
  } catch (_) {
    // On a phone without a handler the tap simply does nothing.
  }
}

String normalizePhone(String raw) {
  var digits = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (digits.startsWith('+20')) digits = digits.substring(3);
  if (digits.startsWith('0020')) digits = digits.substring(4);
  if (digits.startsWith('20') && digits.length > 11) digits = digits.substring(2);
  if (digits.startsWith('0')) digits = digits.substring(1);
  return digits;
}

void callNumber(String phone) => openExternalUrl('tel:+20${normalizePhone(phone)}');

void whatsappNumber(String phone, {String? text}) {
  final n = normalizePhone(phone);
  final q = text == null ? '' : '?text=${Uri.encodeComponent(text)}';
  openExternalUrl('https://wa.me/20$n$q');
}
