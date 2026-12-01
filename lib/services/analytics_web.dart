import 'dart:js_interop';

@JS('portfolioSetConsent')
external void _setConsent(bool accepted);
@JS('portfolioTrack')
external void _track(String path);
void setConsent(bool accepted) {
  try {
    _setConsent(accepted);
  } catch (_) {}
}

void track(String path) {
  try {
    _track(path);
  } catch (_) {}
}
