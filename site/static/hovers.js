// Hover cards for the label and glossary links annotate.py adds to every page.
// Each link already works without this script: it goes to the declaration or the lesson.
const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
for (const el of document.querySelectorAll("[data-tip]")) {
  const tpl = document.getElementById("tip-" + el.dataset.tip);
  if (!tpl || !window.tippy) continue;
  tippy(el, {
    content: tpl.innerHTML, allowHTML: true, interactive: true, maxWidth: 560,
    theme: "lfz", trigger: "mouseenter focus", touch: ["hold", 400], appendTo: () => document.body,
    duration: still ? 0 : [150, 100],
  });
}
// Escape closes any open card (WCAG 1.4.13: hover content must be dismissible).
addEventListener("keydown", e => { if (e.key === "Escape" && window.tippy) tippy.hideAll({ duration: 0 }); });
