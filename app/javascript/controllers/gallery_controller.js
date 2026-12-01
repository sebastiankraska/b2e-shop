import { Controller } from "@hotwired/stimulus"

// The HTML opens and closes the large gallery on its own (popovertarget).
// This starts it at the tapped picture, lets the arrows page through, and lets a
// thumbnail move the stage sideways without scrolling the page.
export default class extends Controller {
  static targets = [ "stage", "zoom", "strip" ]

  connect() {
    this.element.dataset.ready = ""
  }

  show({ params: { index } }) {
    this.stageTarget.scrollTo({ left: index * this.stageTarget.clientWidth })
  }

  open({ params: { index } }) {
    requestAnimationFrame(() => this.stripTarget.scrollTo({ left: index * this.stripTarget.clientWidth, behavior: "instant" }))
  }

  previous() {
    this.step(-1)
  }

  next() {
    this.step(1)
  }

  // Past the last picture the arrows go round to the first, and back.
  step(direction) {
    if (!this.isOpen) return
    const strip = this.stripTarget, count = strip.children.length
    const index = Math.round(strip.scrollLeft / strip.clientWidth)
    strip.scrollTo({ left: ((index + direction + count) % count) * strip.clientWidth })
  }

  // A page Turbo keeps for the back button must not keep the gallery open.
  close() {
    if (this.isOpen) this.zoomTarget.hidePopover()
  }

  get isOpen() {
    return this.hasZoomTarget && this.zoomTarget.matches(":popover-open")
  }
}
