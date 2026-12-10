// Hover cards for the label and glossary links annotate.py adds to every page.
// Each link already works without this script: it goes to the declaration or the lesson.
// Cards nest: a term inside a card opens its own card on top, which keeps the cards under it open.
// Pinning a card (and the cards under it) keeps it open until closed; Escape closes the top card.
const still = matchMedia("(prefers-reduced-motion: reduce)").matches;
const svg = d => `<svg viewBox="0 0 256 256" fill="currentColor" aria-hidden="true" focusable="false"><path d="${d}"/></svg>`;
// Phosphor icons, as the Deliverator uses: push-pin, push-pin fill, x.
const PIN = svg("M235.32,81.37,174.63,20.69a16,16,0,0,0-22.63,0L98.37,74.49c-10.66-3.34-35-7.37-60.4,13.14a16,16,0,0,0-1.29,23.78L85,159.71,42.34,202.34a8,8,0,0,0,11.32,11.32L96.29,171l48.29,48.29A16,16,0,0,0,155.9,224c.38,0,.75,0,1.13,0a15.93,15.93,0,0,0,11.64-6.33c19.64-26.1,17.75-47.32,13.19-60L235.33,104A16,16,0,0,0,235.32,81.37ZM224,92.69h0l-57.27,57.46a8,8,0,0,0-1.49,9.22c9.46,18.93-1.8,38.59-9.34,48.62L48,100.08c12.08-9.74,23.64-12.31,32.48-12.31A40.13,40.13,0,0,1,96.81,91a8,8,0,0,0,9.25-1.51L163.32,32,224,92.68Z");
const PINNED = svg("M235.33,104l-53.47,53.65c4.56,12.67,6.45,33.89-13.19,60A15.93,15.93,0,0,1,157,224c-.38,0-.75,0-1.13,0a16,16,0,0,1-11.32-4.69L96.29,171,53.66,213.66a8,8,0,0,1-11.32-11.32L85,159.71l-48.3-48.3A16,16,0,0,1,38,87.63c25.42-20.51,49.75-16.48,60.4-13.14L152,20.7a16,16,0,0,1,22.63,0l60.69,60.68A16,16,0,0,1,235.33,104Z");
const CLOSE = svg("M205.66,194.34a8,8,0,0,1-11.32,11.32L128,139.31,61.66,205.66a8,8,0,0,1-11.32-11.32L116.69,128,50.34,61.66A8,8,0,0,1,61.66,50.34L128,116.69l66.34-66.35a8,8,0,0,1,11.32,11.32L139.31,128Z");
const stack = []; // open cards, oldest first
const close = t => { t.closing = true; t.hide(); };

function pin(t, on) {
  t.pinned = on;
  t.popper.firstElementChild.toggleAttribute("data-pinned", on);
  const b = t.popper.querySelector(".tip-pin");
  if (b) { b.setAttribute("aria-pressed", on); b.innerHTML = on ? PINNED : PIN; }
  // A nested card lives inside its parent, so pinning it pins the parent too.
  const parent = on && t.reference.closest("[data-tippy-root]")?._tippy;
  if (parent && !parent.pinned) pin(parent, true);
}

// A nested card opens beside its parent card, level with the term, so both stay readable,
// like a game's stacked tooltips; on a narrow screen it drops below the term instead.
function beside(el) {
  const box = el.closest(".tippy-box");
  return {
    placement: "right-start",
    getReferenceClientRect: () => {
      const b = box.getBoundingClientRect(), r = el.getBoundingClientRect();
      return { left: b.left, right: b.right, width: b.width, top: r.top, bottom: r.bottom, height: r.height, x: b.left, y: r.top };
    },
    popperOptions: { modifiers: [{ name: "flip", options: { fallbackPlacements: ["left-start", "bottom", "top"] } }] },
  };
}

function card(el) {
  const tpl = document.getElementById("tip-" + el.dataset.tip);
  if (!tpl || el._tippy) return;
  tippy(el, {
    trigger: "mouseenter focus", content: tpl.innerHTML, allowHTML: true, interactive: true, maxWidth: 400,
    theme: "lfz", touch: ["hold", 400], duration: still ? 0 : [150, 100],
    ...(el.closest("[data-tippy-root]") && beside(el)),
    appendTo: ref => ref.closest("[data-tippy-root]") || document.body,
    onCreate(t) {
      const head = t.popper.querySelector(".tip-head");
      head.insertAdjacentHTML("beforeend",
        `<button type="button" class="tip-pin" aria-pressed="false" aria-label="Pin card">${PIN}</button>` +
        `<button type="button" class="tip-close" aria-label="Close card">${CLOSE}</button>`);
      head.querySelector(".tip-pin").onclick = () => pin(t, !t.pinned);
      head.querySelector(".tip-close").onclick = () => close(t);
    },
    onShow(t) {
      if (!stack.includes(t)) stack.push(t);
      // Terms inside a card get their cards on first open: two terms can mention each other.
      t.popper.querySelectorAll("[data-tip]").forEach(card);
    },
    // Cards on top of this one live inside it, so they close with it.
    onHide(t) {
      if (t.pinned && !t.closing) return false;
      stack.filter(c => c !== t && t.popper.contains(c.reference)).forEach(close);
    },
    onHidden(t) { t.closing = false; if (stack.includes(t)) stack.splice(stack.indexOf(t), 1); if (t.pinned) pin(t, false); },
  });
}
if (window.tippy) document.querySelectorAll("[data-tip]").forEach(card);

// Escape closes the top card, then the one under it (WCAG 1.4.13: hover content must be dismissible).
addEventListener("keydown", e => {
  if (e.key !== "Escape" || !window.tippy) return;
  const top = stack.at(-1);
  top ? close(top) : tippy.hideAll({ duration: 0 });
});
