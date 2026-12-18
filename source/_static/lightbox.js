/* Image lightbox for the documentation.
 *
 * Sphinx wraps every scaled image (e.g. a figure with ":width: 100%") in a
 * link to the full-size file ("a.image-reference"), which by default opens
 * the image in the browser tab. This script opens it instead in an overlay
 * on top of the page, at the largest size that fits the window:
 *
 *   - click the image, press Esc or the close button to close it
 *   - left/right arrows (or the side buttons) move between the images of
 *     the page
 *   - the figure caption is shown below the image
 *   - "Open in a new tab" shows the file at its full resolution
 *
 * No dependencies: loaded through html_js_files in conf.py.
 */
(function () {
  "use strict";

  function init() {
    var links = Array.prototype.slice.call(
      document.querySelectorAll("a.image-reference")
    ).filter(function (a) { return a.querySelector("img"); });
    if (!links.length) return;

    var box = document.createElement("div");
    box.className = "lb-overlay";
    box.setAttribute("role", "dialog");
    box.setAttribute("aria-modal", "true");
    box.hidden = true;
    box.innerHTML =
      '<button class="lb-btn lb-close" type="button" aria-label="Close">&times;</button>' +
      '<button class="lb-btn lb-prev" type="button" aria-label="Previous image">&#8249;</button>' +
      '<button class="lb-btn lb-next" type="button" aria-label="Next image">&#8250;</button>' +
      '<figure class="lb-figure">' +
      '  <img class="lb-img" alt="">' +
      '  <figcaption class="lb-caption">' +
      '    <span class="lb-text"></span>' +
      '    <span class="lb-meta"><span class="lb-count"></span> &middot; ' +
      '      <a class="lb-full" target="_blank" rel="noopener">Open in a new tab</a></span>' +
      '  </figcaption>' +
      '</figure>';
    document.body.appendChild(box);

    var img = box.querySelector(".lb-img");
    var text = box.querySelector(".lb-text");
    var count = box.querySelector(".lb-count");
    var full = box.querySelector(".lb-full");
    var prev = box.querySelector(".lb-prev");
    var next = box.querySelector(".lb-next");
    var current = -1;
    var lastFocus = null;

    function caption(link) {
      var fig = link.closest("figure");
      var cap = fig && fig.querySelector("figcaption");
      if (cap) {
        var clone = cap.cloneNode(true);
        clone.querySelectorAll(".headerlink").forEach(function (h) { h.remove(); });
        return clone.textContent.trim();
      }
      return link.querySelector("img").getAttribute("alt") || "";
    }

    function show(i) {
      current = (i + links.length) % links.length;
      var link = links[current];
      img.src = link.getAttribute("href");
      img.alt = link.querySelector("img").getAttribute("alt") || "";
      text.textContent = caption(link);
      count.textContent = (current + 1) + " / " + links.length;
      full.href = link.getAttribute("href");
      var many = links.length > 1;
      prev.hidden = !many;
      next.hidden = !many;
    }

    function open(i) {
      lastFocus = document.activeElement;
      show(i);
      box.hidden = false;
      document.documentElement.classList.add("lb-open");
      box.querySelector(".lb-close").focus();
    }

    function close() {
      box.hidden = true;
      img.removeAttribute("src");
      document.documentElement.classList.remove("lb-open");
      if (lastFocus) lastFocus.focus();
    }

    links.forEach(function (link, i) {
      link.addEventListener("click", function (e) {
        if (e.ctrlKey || e.metaKey || e.shiftKey || e.button !== 0) return;
        e.preventDefault();
        open(i);
      });
    });

    box.addEventListener("click", function (e) {
      if (e.target.closest(".lb-prev")) { show(current - 1); return; }
      if (e.target.closest(".lb-next")) { show(current + 1); return; }
      if (e.target.closest(".lb-full")) return;
      close();
    });

    document.addEventListener("keydown", function (e) {
      if (box.hidden) return;
      if (e.key === "Escape") { close(); }
      else if (e.key === "ArrowLeft") { show(current - 1); }
      else if (e.key === "ArrowRight") { show(current + 1); }
      else return;
      e.preventDefault();
    });
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
