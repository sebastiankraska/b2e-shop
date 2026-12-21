// The intro page stays out of search engines. AWS's managed header policy has no
// noindex, so this one header comes from a function.
function handler(event) {
  event.response.headers["x-robots-tag"] = { value: "noindex" };
  return event.response;
}
