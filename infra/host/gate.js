// Prepended to every CloudFront Function by OpenTofu (edge.tf, demo.tf, intro.tf). While the site is
// not shared yet, only browsers with the preview cookie get through. Opening any page once
// with ?zugang=<secret> sets that cookie. The function removes it again before the cache
// key is built, so cached guest pages stay shared. /mcp has its own token, /up is the
// health check, and .well-known serves MCP clients, so these stay open.
var GATE_ON = ${enabled};
var GATE_SECRET = "${secret}";
var GATE_COOKIE = "nf_preview";
var GATE_OPEN = ["/up", "/mcp", "/.well-known"];

function gate(request) {
  if (!GATE_ON) return null;
  var uri = request.uri;
  for (var i = 0; i < GATE_OPEN.length; i++) {
    if (uri === GATE_OPEN[i] || uri.indexOf(GATE_OPEN[i] + "/") === 0) return null;
  }
  var query = request.querystring || {};
  if (query.zugang && query.zugang.value === GATE_SECRET) {
    return {
      statusCode: 302,
      statusDescription: "Found",
      headers: { location: { value: uri }, "cache-control": { value: "no-store" } },
      cookies: { nf_preview: { value: GATE_SECRET, attributes: "Path=/; Max-Age=31536000; Secure; HttpOnly; SameSite=Lax" } }
    };
  }
  var cookies = request.cookies || {};
  if (cookies[GATE_COOKIE] && cookies[GATE_COOKIE].value === GATE_SECRET) {
    delete request.cookies[GATE_COOKIE];
    return null;
  }
  return {
    statusCode: 403,
    statusDescription: "Forbidden",
    headers: { "content-type": { value: "text/plain; charset=utf-8" }, "cache-control": { value: "no-store" }, "x-robots-tag": { value: "noindex" } },
    body: "Diese Seite ist noch nicht öffentlich."
  };
}
