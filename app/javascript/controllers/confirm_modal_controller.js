import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "modal",
    "url",
    "image",
    "name",
    "price",
    "checkinAt",
    "checkoutAt",
    "guestCount",
    "imageRow",
    "nameRow",
    "priceRow",
    "checkinAtRow",
    "checkoutAtRow",
    "guestCountRow"
  ]

  connect() {
    this.form = null
    this.backdrop = null
    this.submitting = false
  }

  open(event) {
    event.preventDefault()

    this.form = event.currentTarget
    this.submitting = false

    const data = this.getConfirmData()

    this.setRow(this.nameRowTarget, this.nameTarget, data.name)
    this.setRow(this.priceRowTarget, this.priceTarget, data.price)
    this.setRow(this.checkinAtRowTarget, this.checkinAtTarget, data.checkin_at)
    this.setRow(this.checkoutAtRowTarget, this.checkoutAtTarget, data.checkout_at)
    this.setRow(this.guestCountRowTarget, this.guestCountTarget, data.guest_count)

    if (data.image_url) {
      this.imageTarget.src = data.image_url
      this.imageTarget.alt = data.name || ""
      this.imageRowTarget.classList.remove("hidden")
    } else {
      this.imageRowTarget.classList.add("hidden")
    }

    if (this.hasUrlTarget) {
      this.urlTarget.textContent =
        this.form.dataset.confirmUrl || data.url || ""
    }

    this.modalTarget.classList.remove("hidden")
    this.modalTarget.classList.add("flex")
    this.modalTarget.setAttribute("aria-hidden", "false")

    this.backdrop = document.createElement("div")
    this.backdrop.className = "fixed inset-0 z-40 bg-black/50"
    document.body.appendChild(this.backdrop)
    document.body.classList.add("overflow-hidden")
  }

  close() {
    this.hideModal()
    this.form = null
  }

  submit(event) {
    event.preventDefault()

    if (!this.form || this.submitting) return

    this.submitting = true

    const form = this.form
    form.removeAttribute("data-action")

    this.hideModal()
    this.form = null

    const submitter = form.querySelector(
      'button[type="submit"], input[type="submit"]'
    )

    requestAnimationFrame(() => {
      form.requestSubmit(submitter)
    })
  }

  hideModal() {
    this.modalTarget.classList.add("hidden")
    this.modalTarget.classList.remove("flex")
    this.modalTarget.setAttribute("aria-hidden", "true")
    this.modalTarget.removeAttribute("aria-modal")

    this.backdrop?.remove()
    this.backdrop = null
    document.body.classList.remove("overflow-hidden")
  }

  setRow(row, valueTarget, value) {
    const hasValue =
      value !== null &&
      value !== undefined &&
      value !== ""

    row.classList.toggle("hidden", !hasValue)
    valueTarget.textContent = hasValue ? value : ""
  }

  getConfirmData() {
    const json =
      this.form.dataset.confirmData ||
      this.form.dataset.confirmRoom ||
      "{}"

    try {
      return JSON.parse(json)
    } catch {
      return {}
    }
  }
}
