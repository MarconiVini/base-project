import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["icon", "title", "particles"]
  static values = { enabled: Boolean }

  connect() {
    if (!this.enabledValue) return
    this.createParticles()
    this.animateEntrance()
  }

  disconnect() {
    if (this.animationFrame) cancelAnimationFrame(this.animationFrame)
  }

  createParticles() {
    if (!this.hasParticlesTarget) return
    const particleCount = 20
    for (let i = 0; i < particleCount; i++) {
      const particle = document.createElement("div")
      particle.className = "particle"
      particle.style.setProperty("--x", `${Math.random() * 100}%`)
      particle.style.setProperty("--y", `${Math.random() * 100}%`)
      particle.style.setProperty("--duration", `${3 + Math.random() * 4}s`)
      particle.style.setProperty("--delay", `${Math.random() * 5}s`)
      particle.style.setProperty("--size", `${2 + Math.random() * 4}px`)
      particle.style.setProperty("--opacity", `${0.2 + Math.random() * 0.5}`)
      this.particlesTarget.appendChild(particle)
    }
  }

  animateEntrance() {
    if (this.hasIconTarget) {
      this.iconTarget.classList.add("hero-icon-enter")
    }
    if (this.hasTitleTarget) {
      setTimeout(() => {
        this.titleTarget.classList.add("hero-title-enter")
      }, 300)
    }
  }
}
