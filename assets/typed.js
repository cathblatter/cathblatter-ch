(function () {
  var el = document.getElementById("typed");
  if (!el) return;

  var phrases = [
    "registered nurse turned data wrangler",
    "making research reproducible",
    "use data to inform clinical practice"
  ];

  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (reduce) { el.textContent = phrases[0]; return; }

  var p = 0, i = 0, deleting = false;
  function tick() {
    var full = phrases[p];
    i += deleting ? -1 : 1;
    el.textContent = full.slice(0, i);
    var delay = deleting ? 25 : 60;
    if (!deleting && i === full.length) { deleting = true; delay = 1800; }
    else if (deleting && i === 0) { deleting = false; p = (p + 1) % phrases.length; delay = 400; }
    setTimeout(tick, delay);
  }
  tick();
})();
