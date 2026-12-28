/**
 * Adds mobile-only toggles for margin notes and footnotes so they can expand
 * inline without changing the desktop reading layout.
 */
(() => {
  const mobileQuery = window.matchMedia("(max-width: 760px)");

  function init() {
    const registry = new Map();

    // Keep only one expanded note open at a time on small screens.
    function closeAll(exceptId) {
      registry.forEach((entry, id) => {
        if (id !== exceptId) setExpanded(entry, false);
      });
    }

    function setExpanded({ note, toggles }, expanded) {
      note.classList.toggle("is-expanded", expanded);
      for (const toggle of toggles) {
        toggle.classList.toggle("is-expanded", expanded);
        toggle.setAttribute("aria-expanded", String(expanded));
      }
      if (expanded) {
        note.scrollIntoView({ block: "nearest", behavior: "smooth" });
      }
    }

    function handleToggle(event) {
      if (!mobileQuery.matches) {
        return;
      }

      event.preventDefault();

      const targetId = event.currentTarget.dataset.marginnoteTarget;
      const entry = registry.get(targetId);
      if (!entry) return;

      const willOpen = !entry.note.classList.contains("is-expanded");
      if (willOpen) closeAll(targetId);
      setExpanded(entry, willOpen);
    }

    function registerToggle(toggle, note) {
      if (!toggle || !note) return;

      toggle.dataset.marginnoteTarget = note.id;
      // A labelled note may have several reference links.
      if (!registry.has(note.id)) registry.set(note.id, { note, toggles: [] });
      registry.get(note.id).toggles.push(toggle);
      toggle.addEventListener("click", handleToggle);
    }

    function setupFootnoteToggles() {
      const footnoteLinks = document.querySelectorAll(
        "sup.footnote-ref > a.footnote-ref-link",
      );

      footnoteLinks.forEach((link) => {
        const href = link.getAttribute("href") || "";
        if (!href.startsWith("#")) return;

        const targetId = decodeURIComponent(href.slice(1));
        const note = document.getElementById(targetId);
        if (!note) return;

        link.classList.add("marginnote-toggle");
        link.setAttribute("aria-controls", targetId);
        link.setAttribute("aria-expanded", "false");

        registerToggle(link, note);
      });
    }

    function openFromHash() {
      if (!mobileQuery.matches) return;

      const hash = window.location.hash;
      if (!hash) return;

      const targetId = decodeURIComponent(hash.slice(1));
      const entry = registry.get(targetId);
      if (!entry) return;

      closeAll(targetId);
      setExpanded(entry, true);
    }

    setupFootnoteToggles();
    openFromHash();

    window.addEventListener("hashchange", openFromHash);

    mobileQuery.addEventListener("change", () => {
      if (!mobileQuery.matches) {
        closeAll();
      }
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
