enum Environment {
  dev('dev'),
  preprod('preprod'),
  prod('prod');

  const Environment(this.name);
  final String name;
}

enum ApiStatus {
  none('none'),
  request('request'),
  response('response'),
  requestAndResponse('requestAndResponse'),
  error('error'),
  offline('offline');

  const ApiStatus(this.name);
  final String name;
}

enum ColorLoader { white, blue,red, none }
