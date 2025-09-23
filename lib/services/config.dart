// Runtime config via --dart-define (do NOT hardcode secrets in code)

const String kAzureTtsKey = String.fromEnvironment('AZURE_TTS_KEY', defaultValue: '');
const String kAzureTtsRegion = String.fromEnvironment('AZURE_TTS_REGION', defaultValue: 'japanwest');

// Prefer Speech endpoint format with /cognitiveservices/v1 suffix
const String kAzureTtsEndpoint = String.fromEnvironment(
  'AZURE_TTS_ENDPOINT',
  defaultValue: 'https://japanwest.tts.speech.microsoft.com/cognitiveservices/v1',
);

// Optional proxy that returns audio directly via HTTPS, e.g. https://api.yourdomain.com/tts
const String kProxyTtsUrl = String.fromEnvironment('PROXY_TTS_URL', defaultValue: '');


