import { Application } from "@hotwired/stimulus"

const application = Application.start()

application.debug = false
window.Stimulus   = application

export { application }

document.addEventListener('turbo:load', () => {
  window.dispatchEvent(new Event('load'));
});