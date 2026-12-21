import { Controller } from "@hotwired/stimulus"

// Sends the form shortly after a field changes, so it needs no submit button.
export default class extends Controller {
  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.element.requestSubmit(), 250)
  }
}
