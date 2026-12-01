// CloudFront Function for the intro page. S3 has no index documents, so a folder path gets
// index.html: /shorts/ and /shorts both open /shorts/index.html.
function handler(event) {
  var request = event.request;
  var stop = gate(request);
  if (stop) return stop;
  var uri = request.uri;
  if (uri.endsWith("/")) {
    request.uri = uri + "index.html";
  } else if (uri.lastIndexOf(".") < uri.lastIndexOf("/")) {
    request.uri = uri + "/index.html";
  }
  return request;
}
