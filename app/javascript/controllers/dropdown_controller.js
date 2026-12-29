import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["details"]

  closeOnOutside(event) {
    if (!this.element.contains(event.target)) {
      this.close()
    }
  }

  close() {
    this.detailsTarget.open = false
  }
}
