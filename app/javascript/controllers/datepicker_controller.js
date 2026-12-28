import { Controller } from "@hotwired/stimulus"
import flatpickr from "flatpickr"

export default class extends Controller {
  static targets = ["input"]

  connect() {
    this.pickers = this.inputTargets.map((input) =>
      flatpickr(input, {
        dateFormat: "Y-m-d",
        altInput: true,
        altFormat: "Y/m/d",
        allowInput: true,
        disableMobile: true,
        minDate: "today",

          onReady: (_selectedDates, _dateStr, instance) => {
            instance.altInput.placeholder = "YYYY/MM/DD"
          }
      })
    )
  }

  disconnect() {
    this.pickers?.forEach((picker) => picker.destroy())
  }
}
