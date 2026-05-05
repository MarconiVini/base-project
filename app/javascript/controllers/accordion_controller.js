/**
 * ACCORDION
 *
 * Onde e usado:
 *   - app/views/shared/admin/_sidebar_navigation.html.erb (multiplos accordions na sidebar admin)
 *   - app/views/admin/posts/_post_section_fields.html.erb (combinado com section-conditional-field)
 * O que faz: Accordian expansivel/colapsavel com persistencia via localStorage.
 *   Auto-detecta a URL atual e abre o accordion que contem o link ativo.
 *   Gira o icone de seta ao abrir/fechar. Suporta accordionId para rastrear
 *   qual accordion esta aberto entre navegacoes.
 *
 * Targets:
 *   - content: container do conteudo expansivel
 *   - icon: icone de seta que gira ao abrir/fechar
 *
 * Values:
 *   - open (Boolean, default: false): estado aberto/fechado
 *   - accordionId (String, default: '')): identificador unico para localStorage
 *
 * Como usar:
 *   <div data-controller="accordion"
 *        data-accordion-open-value="false"
 *        data-accordion-accordion-id-value="menu-categorias">
 *     <button data-action="click->accordion#toggle">
 *       <i data-accordion-target="icon" class="-rotate-90">v</i> Categorias
 *     </button>
 *     <div data-accordion-target="content" class="hidden">
 *       Conteudo do accordion
 *     </div>
 *   </div>
 */
import { Controller } from '@hotwired/stimulus';

export default class extends Controller {
  static targets = ['content', 'icon'];
  static values = {
    open: { type: Boolean, default: false },
    accordionId: { type: String, default: '' }
  };

  connect() {
    const activeAccordion = localStorage.getItem('owner_active_accordion');

    // Check localStorage first - this takes priority over HTML attribute
    if (this.hasAccordionIdValue && this.accordionIdValue.length > 0) {
      if (activeAccordion === this.accordionIdValue) {
        this.openValue = true;
      } else if (activeAccordion !== null) {
        // Another accordion is active, so this one should be closed
        // (unless URL detection below opens it)
        this.openValue = false;
      }
    }

    // Auto-detect current URL and open accordion if it contains a matching link
    if (!this.openValue && this.hasContentTarget) {
      const currentPath = window.location.pathname;
      const links = this.contentTarget.querySelectorAll('a[href]');

      links.forEach((link) => {
        const href = link.getAttribute('href');
        if (href === currentPath) {
          this.openValue = true;
          // Save to localStorage so it persists
          if (this.hasAccordionIdValue && this.accordionIdValue.length > 0) {
            localStorage.setItem('owner_active_accordion', this.accordionIdValue);
          }
        }
      });
    }

    this.updateVisibility();
  }

  // Called when a link inside this accordion is clicked
  activate() {
    if (this.hasAccordionIdValue && this.accordionIdValue.length > 0) {
      localStorage.setItem('owner_active_accordion', this.accordionIdValue);
    }
  }

  toggle() {
    this.openValue = !this.openValue;
  }

  openValueChanged() {
    this.updateVisibility();
  }

  updateVisibility() {
    if (this.hasContentTarget) {
      if (this.openValue) {
        this.contentTarget.classList.remove('hidden');
        this.contentTarget.classList.add('block');
      } else {
        this.contentTarget.classList.add('hidden');
        this.contentTarget.classList.remove('block');
      }
    }

    if (this.hasIconTarget) {
      if (this.openValue) {
        this.iconTarget.classList.add('rotate-0');
        this.iconTarget.classList.remove('-rotate-90');
      } else {
        this.iconTarget.classList.add('-rotate-90');
        this.iconTarget.classList.remove('rotate-0');
      }
    }
  }
}
