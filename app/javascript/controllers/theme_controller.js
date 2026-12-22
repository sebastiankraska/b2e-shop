import { Controller } from "@hotwired/stimulus"

// Auto follows the system. Light and dark stay in this browser until somebody switches back.
// The layout's head sets the saved choice before the page paints, so it does not flash.
// On a phone only the circle shows; the label still names the scheme.
const NAMES = { auto: "Auto", light: "Hell", dark: "Dunkel" }
const NEXT = { auto: "light", light: "dark", dark: "auto" }

export default class extends Controller {
  static targets = [ "name" ]

  connect() {
    this.show()
    this.element.hidden = false
  }

  switch() {
    const theme = NEXT[this.theme]
    if (theme === "auto") delete document.documentElement.dataset.theme
    else document.documentElement.dataset.theme = theme
    try { theme === "auto" ? localStorage.removeItem("theme") : localStorage.setItem("theme", theme) } catch {}
    this.show()
  }

  get theme() {
    return document.documentElement.dataset.theme || "auto"
  }

  show() {
    this.nameTarget.textContent = NAMES[this.theme]
    this.element.dataset.state = this.theme
    this.element.ariaLabel = `Farbschema: ${NAMES[this.theme]}. Klick wechselt zu ${NAMES[NEXT[this.theme]]}.`
  }
}
