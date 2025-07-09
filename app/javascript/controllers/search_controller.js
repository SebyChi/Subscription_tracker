// app/javascript/controllers/search_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  submit() {
    this.formTarget.requestSubmit()
  }

  clear() {
    this.formTarget.reset()
    this.formTarget.requestSubmit()
  }
}