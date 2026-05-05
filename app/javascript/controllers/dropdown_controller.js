/**
 * DROPDOWN
 *
 * Onde e usado:
 *   - app/views/shared/_header.html.erb (menu do usuario no header)
 *   - app/views/layouts/admin.html.erb (menus do sidebar admin, multiplos)
 * O que faz: Controla menus dropdown com toggle de visibilidade.
 *   Fecha ao clicar fora ou pressionar Escape. Gerencia listeners de eventos
 *   no connect/disconnect para limpeza adequada.
 *
 * Targets:
 *   - menu: elemento do dropdown a ser mostrado/escondido
 *
 * Como usar:
 *   <div data-controller="dropdown">
 *     <button data-action="click->dropdown#toggle">Abrir menu</button>
 *     <div data-dropdown-target="menu" class="hidden">
 *       Conteudo do dropdown
 *     </div>
 *   </div>
 */
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    this.boundClickOutside = this.clickOutside.bind(this)
    this.boundEscape = this.escape.bind(this)
    document.addEventListener("click", this.boundClickOutside)
    document.addEventListener("keydown", this.boundEscape)
  }

  disconnect() {
    document.removeEventListener("click", this.boundClickOutside)
    document.removeEventListener("keydown", this.boundEscape)
  }

  toggle() {
    this.menuTarget.classList.toggle("hidden")
  }

  hide() {
    this.menuTarget.classList.add("hidden")
  }

  clickOutside(event) {
    if (!this.element.contains(event.target)) {
      this.hide()
    }
  }

  escape(event) {
    if (event.key === "Escape") {
      this.hide()
    }
  }
}
