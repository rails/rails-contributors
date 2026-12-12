import "@hotwired/turbo-rails"

window.addEventListener("turbo:load", () => {
  if (window.matchMedia("(min-width: 768px)").matches) {
    document.querySelector("#sidebar details:not([open]) summary")?.click();
  }
});
