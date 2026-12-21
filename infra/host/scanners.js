// CloudFront Function on every request, before the cache. Paths only scanners ask for get a 403
// at the edge, so they never reach the host. The shop has no PHP, no WordPress and no files to leak.
var PARTS = [".php", ".asp", ".jsp", "/wp-", "/.env", "/.git", "/.aws", "/cgi-bin", "/phpmyadmin"];

function handler(event) {
  var stop = gate(event.request);
  if (stop) return stop;
  var path = event.request.uri.toLowerCase();
  for (var i = 0; i < PARTS.length; i++) {
    if (path.indexOf(PARTS[i]) !== -1) return { statusCode: 403, statusDescription: "Forbidden" };
  }
  return event.request;
}
