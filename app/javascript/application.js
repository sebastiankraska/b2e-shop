// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

import "trix"
import "@rails/actiontext"

// Load the big product picture before Turbo swaps the page, so the zoom never
// lands on an empty frame. Waits at most 400 ms, then shows the page anyway.
addEventListener("turbo:before-render", async (event) => {
  const picture = event.detail.newBody.querySelector(".gallery .stage img")
  if (!picture) return

  event.preventDefault()
  const loading = new Image()
  loading.src = picture.getAttribute("src")
  await Promise.race([ loading.decode().catch(() => {}), new Promise(done => setTimeout(done, 400)) ])
  event.detail.resume()
})
