import "@hotwired/turbo-rails"
import "controllers"
import "preline"

document.addEventListener("turbo:load", () => {
  window.HSStaticMethods?.autoInit()
})
