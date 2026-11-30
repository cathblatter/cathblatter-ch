(function () {
  document.querySelectorAll(".tl").forEach(function (root) {
    var pills = root.querySelectorAll(".tl-pill");
    var items = root.querySelectorAll(".tl-lane, .tl-commit");
    var status = root.querySelector(".tl-status");
    var hint = status.textContent;
    var active = null;

    function select(branch) {
      active = branch === active ? null : branch;
      root.classList.toggle("tl-filtered", active !== null);
      items.forEach(function (el) {
        el.classList.toggle("tl-dim", active !== null && el.dataset.b !== active);
      });
      pills.forEach(function (p) {
        var on = p.dataset.b === active;
        p.classList.toggle("on", on);
        p.setAttribute("aria-pressed", on ? "true" : "false");
      });
      if (active) {
        var n = root.querySelectorAll('.tl-commit[data-b="' + active + '"]').length;
        status.textContent = active + ": " + n + (n === 1 ? " commit" : " commits") + ". Click it again to show everything.";
      } else {
        status.textContent = hint;
      }
    }

    pills.forEach(function (p) { p.addEventListener("click", function () { select(p.dataset.b); }); });
    root.querySelectorAll(".tl-lane").forEach(function (l) {
      l.addEventListener("click", function () { select(l.dataset.b); });
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape" && active) select(active);
    });
  });
})();
